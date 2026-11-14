import Photos
import PhotosUI
import UIKit

final class TrackEditorViewController: UIViewController, PHPickerViewControllerDelegate, UITextFieldDelegate {
    @IBOutlet private weak var artworkView: UIImageView!
    @IBOutlet private weak var chooseArtworkButton: UIButton!
    @IBOutlet private weak var removeArtworkButton: UIButton!
    @IBOutlet private weak var titleField: UITextField!
    @IBOutlet private weak var artistField: UITextField!
    @IBOutlet private weak var albumField: UITextField!

    var track: Track?
    var onSave: ((Track) -> Void)?

    private var selectedArtworkData: Data?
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

        guard let track else { return }
        selectedArtworkData = track.artworkData
        configureField(titleField, value: track.title, returnKey: .next)
        configureField(artistField, value: track.artist, returnKey: .next)
        configureField(albumField, value: track.album, returnKey: .done)
        updateArtwork()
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
        updatedTrack.artworkData = selectedArtworkData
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
        } else {
            textField.resignFirstResponder()
        }
        return true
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
