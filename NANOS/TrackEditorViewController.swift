import Photos
import PhotosUI
import UIKit

final class TrackEditorViewController: UIViewController,
    PHPickerViewControllerDelegate,
    UITextFieldDelegate,
    UIGestureRecognizerDelegate {
    @IBOutlet private weak var artworkView: UIImageView!
    @IBOutlet private weak var chooseArtworkButton: UIButton!
    @IBOutlet private weak var removeArtworkButton: UIButton!
    @IBOutlet private weak var titleField: UITextField!
    @IBOutlet private weak var artistField: UITextField!
    @IBOutlet private weak var albumField: UITextField!
    @IBOutlet private weak var genreField: UITextField!
    @IBOutlet private weak var lookupButton: UIButton!

    var track: Track?
    var onSave: ((Track) -> Void)?

    private var selectedArtworkData: Data?
    private weak var activeField: UITextField?
    private var keyboardFrame: CGRect?
    private var accentColor: UIColor { NanosTheme.saved.highlightColor }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Edit Song"
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .cancel,
            target: self,
            action: #selector(cancel)
        )
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .save,
            target: self,
            action: #selector(save)
        )
        navigationController?.navigationBar.tintColor = accentColor

        artworkView.layer.cornerRadius = 12
        artworkView.clipsToBounds = true
        chooseArtworkButton.addTarget(self, action: #selector(chooseArtworkPressed), for: .touchUpInside)
        removeArtworkButton.addTarget(self, action: #selector(removeArtworkPressed), for: .touchUpInside)
        lookupButton.addTarget(self, action: #selector(lookupSongInformation), for: .touchUpInside)
        lookupButton.layer.cornerRadius = 10
        lookupButton.layer.borderWidth = 1
        lookupButton.layer.borderColor = accentColor.cgColor

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardWillChangeFrame(_:)),
            name: UIResponder.keyboardWillChangeFrameNotification,
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardWillHide(_:)),
            name: UIResponder.keyboardWillHideNotification,
            object: nil
        )

        let dismissKeyboardTap = UITapGestureRecognizer(
            target: self,
            action: #selector(dismissKeyboard)
        )
        dismissKeyboardTap.cancelsTouchesInView = false
        dismissKeyboardTap.delegate = self
        view.addGestureRecognizer(dismissKeyboardTap)

        guard let track else { return }
        selectedArtworkData = track.artworkData
        configureField(titleField, value: track.title, returnKey: .next)
        configureField(artistField, value: track.artist, returnKey: .next)
        configureField(albumField, value: track.album, returnKey: .next)
        configureField(genreField, value: track.genre ?? "", returnKey: .done)
        lookupButton.setTitle(
            track.isCatalogLinked ? "Change Linked Song" : "Look Up Song Information",
            for: .normal
        )
        updateArtwork()
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        view.transform = .identity
    }

    private func configureField(_ field: UITextField, value: String, returnKey: UIReturnKeyType) {
        field.text = value
        field.returnKeyType = returnKey
        field.delegate = self
        field.autocorrectionType = .no
    }

    private func updateArtwork() {
        if let selectedArtworkData, let image = UIImage(data: selectedArtworkData) {
            artworkView.image = image
            artworkView.contentMode = .scaleAspectFill
            artworkView.backgroundColor = .clear
        } else {
            artworkView.image = UIImage(systemName: "music.note")
            artworkView.tintColor = .white
            artworkView.contentMode = .center
            artworkView.backgroundColor = NanosTheme.saved.bodyColor
        }
    }

    @objc private func chooseArtworkPressed() {
        var configuration = PHPickerConfiguration(photoLibrary: .shared())
        configuration.filter = .images
        configuration.selectionLimit = 1
        let picker = PHPickerViewController(configuration: configuration)
        picker.delegate = self
        present(picker, animated: true)
    }

    @objc private func removeArtworkPressed() {
        selectedArtworkData = nil
        updateArtwork()
    }

    @objc private func cancel() {
        dismiss(animated: true)
    }

    @objc private func save() {
        guard var updatedTrack = track else { return }
        updatedTrack.title = cleaned(titleField.text, fallback: "Untitled")
        updatedTrack.artist = cleaned(artistField.text, fallback: "Unknown Artist")
        updatedTrack.album = cleaned(albumField.text, fallback: "Unknown Album")
        updatedTrack.genre = cleaned(genreField.text, fallback: "Unknown Genre")
        updatedTrack.artworkData = selectedArtworkData
        if updatedTrack.kind == nil {
            updatedTrack.kind = .original
        }
        onSave?(updatedTrack)
        dismiss(animated: true)
    }

    private func cleaned(_ value: String?, fallback: String) -> String {
        let trimmed = value?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        return trimmed.isEmpty ? fallback : trimmed
    }

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if textField === titleField {
            artistField.becomeFirstResponder()
        } else if textField === artistField {
            albumField.becomeFirstResponder()
        } else if textField === albumField {
            genreField.becomeFirstResponder()
        } else {
            textField.resignFirstResponder()
        }
        return true
    }

    func textFieldDidBeginEditing(_ textField: UITextField) {
        activeField = textField
        DispatchQueue.main.async { [weak self] in
            self?.moveEditorAboveKeyboard()
        }
    }

    func textFieldDidEndEditing(_ textField: UITextField) {
        if activeField === textField {
            activeField = nil
        }
    }

    @objc private func keyboardWillChangeFrame(_ notification: Notification) {
        guard let frame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey]
            as? CGRect else { return }
        keyboardFrame = frame
        moveEditorAboveKeyboard(using: notification)
    }

    @objc private func keyboardWillHide(_ notification: Notification) {
        keyboardFrame = nil
        animateEditorTransform(.identity, using: notification)
    }

    @objc private func dismissKeyboard() {
        view.endEditing(true)
    }

    func gestureRecognizer(
        _ gestureRecognizer: UIGestureRecognizer,
        shouldReceive touch: UITouch
    ) -> Bool {
        !(touch.view is UIControl)
    }

    private func moveEditorAboveKeyboard(using notification: Notification? = nil) {
        // Shift only enough to keep the active field above the keyboard.
        guard let activeField, let keyboardFrame, let window = view.window else { return }

        let keyboardFrameInWindow = window.convert(keyboardFrame, from: nil)
        let fieldFrameInWindow = activeField.convert(activeField.bounds, to: window)
        let unshiftedFieldBottom = fieldFrameInWindow.maxY - view.transform.ty
        let safeSpacing: CGFloat = 20
        let overlap = unshiftedFieldBottom + safeSpacing - keyboardFrameInWindow.minY
        let upwardOffset = max(overlap, 0)
        let transform = CGAffineTransform(translationX: 0, y: -upwardOffset)
        animateEditorTransform(transform, using: notification)
    }

    private func animateEditorTransform(
        _ transform: CGAffineTransform,
        using notification: Notification?
    ) {
        let duration = notification?.userInfo?[UIResponder.keyboardAnimationDurationUserInfoKey]
            as? Double ?? 0.25
        let curveValue = notification?.userInfo?[UIResponder.keyboardAnimationCurveUserInfoKey]
            as? UInt ?? UInt(UIView.AnimationCurve.easeInOut.rawValue)
        let options = UIView.AnimationOptions(rawValue: curveValue << 16)
        UIView.animate(
            withDuration: duration,
            delay: 0,
            options: [options, .beginFromCurrentState]
        ) {
            self.view.transform = transform
        }
    }

    @objc private func lookupSongInformation() {
        guard var workingTrack = track else { return }
        view.endEditing(true)
        workingTrack.title = cleaned(titleField.text, fallback: "Untitled")
        workingTrack.artist = cleaned(artistField.text, fallback: "Unknown Artist")
        workingTrack.album = cleaned(albumField.text, fallback: "Unknown Album")
        workingTrack.genre = cleaned(genreField.text, fallback: "Unknown Genre")
        workingTrack.artworkData = selectedArtworkData

        TrackSetupCoordinator.presentCatalogMatch(
            for: workingTrack,
            from: self
        ) { [weak self] linkedTrack in
            guard let self else { return }
            self.track = linkedTrack
            self.selectedArtworkData = linkedTrack.artworkData
            self.titleField.text = linkedTrack.title
            self.artistField.text = linkedTrack.artist
            self.albumField.text = linkedTrack.album
            self.genreField.text = linkedTrack.genre
            self.lookupButton.setTitle("Change Linked Song", for: .normal)
            self.updateArtwork()
        }
    }

    func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
        picker.dismiss(animated: true)
        guard let provider = results.first?.itemProvider,
              provider.canLoadObject(ofClass: UIImage.self) else { return }

        provider.loadObject(ofClass: UIImage.self) { [weak self] object, _ in
            guard let self, let image = object as? UIImage else { return }
            let resized = image.resizedToFit(maxDimension: 1200)
            let data = resized.jpegData(compressionQuality: 0.82)
            DispatchQueue.main.async {
                self.selectedArtworkData = data
                self.updateArtwork()
            }
        }
    }
}

private extension UIImage {
    func resizedToFit(maxDimension: CGFloat) -> UIImage {
        let largest = max(size.width, size.height)
        guard largest > maxDimension else { return self }
        let scale = maxDimension / largest
        let newSize = CGSize(width: size.width * scale, height: size.height * scale)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: newSize, format: format).image { _ in
            draw(in: CGRect(origin: .zero, size: newSize))
        }
    }
}
