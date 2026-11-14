import UniformTypeIdentifiers
import UIKit

final class LocalTracksViewController: UIViewController {
    @IBOutlet private weak var tableView: UITableView!
    @IBOutlet private weak var emptyLabel: UILabel!

    private let environment = AppEnvironment.shared

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Songs"
        tableView.dataSource = self
        tableView.delegate = self
        tableView.rowHeight = 62
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .add,
            target: self,
            action: #selector(addSong)
        )
        reloadLibrary()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        environment.library.onChange = { [weak self] in
            DispatchQueue.main.async {
                self?.reloadLibrary()
            }
        }
        reloadLibrary()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        environment.library.onChange = nil
    }

    @objc private func addSong() {
        let picker = UIDocumentPickerViewController(forOpeningContentTypes: [.audio], asCopy: true)
        picker.delegate = self
        picker.allowsMultipleSelection = false
        present(picker, animated: true)
    }

    private func reloadLibrary() {
        tableView.reloadData()
        emptyLabel.isHidden = !environment.library.tracks.isEmpty
    }

    private func edit(_ track: Track) {
        let controller = storyboard?.instantiateViewController(withIdentifier: "TrackEditorViewController")
        guard let editor = controller as? TrackEditorViewController else { return }
        editor.track = track
        editor.onSave = { [weak self] updatedTrack in
            self?.environment.library.update(updatedTrack)
            self?.environment.player.refreshTrack(
                updatedTrack,
                queue: self?.environment.library.tracks ?? []
            )
        }
        present(UINavigationController(rootViewController: editor), animated: true)
    }

    private func toggleFavorite(_ track: Track) {
        var updatedTrack = track
        updatedTrack.isFavorite.toggle()
        environment.library.update(updatedTrack)
    }

    private func confirmDelete(_ track: Track) {
        let alert = UIAlertController(
            title: "Delete \(track.title)?",
            message: "This removes the copy stored inside NANOS.",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Delete", style: .destructive) { [weak self] _ in
            guard let self else { return }
            self.environment.player.stopIfPlaying(track)
            if case .failure(let error) = self.environment.library.delete(track) {
                self.showAlert(title: "Could Not Delete", message: error.localizedDescription)
            }
        })
        present(alert, animated: true)
    }

    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

extension LocalTracksViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        environment.library.tracks.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let identifier = "LocalTrackCell"
        let cell = tableView.dequeueReusableCell(withIdentifier: identifier)
            ?? UITableViewCell(style: .subtitle, reuseIdentifier: identifier)
        let track = environment.library.tracks[indexPath.row]
        var configuration = cell.defaultContentConfiguration()
        configuration.text = track.title
        configuration.secondaryText = "\(track.artist) • \(track.album)"
        configuration.image = track.artworkData.flatMap { UIImage(data: $0) }
            ?? UIImage(systemName: "music.note")
        configuration.imageProperties.maximumSize = CGSize(width: 42, height: 42)
        configuration.imageProperties.cornerRadius = 6
        configuration.imageProperties.tintColor = NanosTheme.saved.highlightColor
        cell.contentConfiguration = configuration
        cell.accessoryType = .disclosureIndicator
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let selectedTrack = environment.library.tracks[indexPath.row]
        guard let navigationController,
              let mainMenu = navigationController.viewControllers.first as? MainMenuViewController else {
            return
        }
        mainMenu.showNowPlaying(track: selectedTrack)
        navigationController.popToViewController(mainMenu, animated: true)
    }

    func tableView(
        _ tableView: UITableView,
        trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath
    ) -> UISwipeActionsConfiguration? {
        let track = environment.library.tracks[indexPath.row]
        let deleteAction = UIContextualAction(style: .destructive, title: "Delete") { [weak self] _, _, done in
            self?.confirmDelete(track)
            done(true)
        }
        let editAction = UIContextualAction(style: .normal, title: "Edit") { [weak self] _, _, done in
            self?.edit(track)
            done(true)
        }
        editAction.backgroundColor = NanosTheme.saved.highlightColor
        let favoriteTitle = track.isFavorite ? "Unfavorite" : "Favorite"
        let favoriteAction = UIContextualAction(style: .normal, title: favoriteTitle) { [weak self] _, _, done in
            self?.toggleFavorite(track)
            done(true)
        }
        favoriteAction.backgroundColor = .systemOrange
        return UISwipeActionsConfiguration(actions: [deleteAction, editAction, favoriteAction])
    }
}

extension LocalTracksViewController: UIDocumentPickerDelegate {
    func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
        guard let url = urls.first else { return }
        switch environment.library.importAudio(from: url) {
        case .success(let track):
            showAlert(title: "Song Imported", message: "\(track.title) is now in your library.")
        case .failure(let error):
            showAlert(title: "Could Not Import", message: error.localizedDescription)
        }
    }
}
