import UniformTypeIdentifiers
import UIKit

// The Library tab handles editing and file-level actions.
final class LocalTracksViewController: UIViewController {
    @IBOutlet private weak var tableView: UITableView!
    @IBOutlet private weak var emptyLabel: UILabel!

    private let nanosApp = AppEnvironment.shared

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Library"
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
        nanosApp.library.onChange = { [weak self] in
            DispatchQueue.main.async {
                self?.reloadLibrary()
            }
        }
        reloadLibrary()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        nanosApp.library.onChange = nil
    }

    @objc private func addSong() {
        let picker = UIDocumentPickerViewController(forOpeningContentTypes: [.audio], asCopy: true)
        picker.delegate = self
        picker.allowsMultipleSelection = false
        present(picker, animated: true)
    }

    private func reloadLibrary() {
        tableView.reloadData()
        emptyLabel.isHidden = !nanosApp.library.tracks.isEmpty
    }

    private func edit(_ track: Track) {
        TrackSetupCoordinator.presentEditor(for: track, from: self)
    }

    private func toggleFavorite(_ track: Track) {
        var updatedTrack = track
        updatedTrack.isFavorite.toggle()
        nanosApp.library.update(updatedTrack)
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
            self.nanosApp.player.stopIfPlaying(track)
            if case .failure(let error) = self.nanosApp.library.delete(track) {
                self.showAlert(title: "Could Not Delete", message: error.localizedDescription)
            }
        })
        present(alert, animated: true)
    }

    private func presentPlaylistOptions(for track: Track) {
        let message = nanosApp.library.playlists.isEmpty
            ? "Create a playlist first."
            : "Tap a playlist to add or remove this song."
        let alert = UIAlertController(
            title: track.title,
            message: message,
            preferredStyle: .actionSheet
        )

        for playlist in nanosApp.library.playlists {
            let isIncluded = nanosApp.library.contains(track, in: playlist)
            let actionTitle = isIncluded
                ? "Remove from \(playlist.name)"
                : "Add to \(playlist.name)"
            alert.addAction(UIAlertAction(title: actionTitle, style: .default) { [weak self] _ in
                self?.nanosApp.library.toggle(track, in: playlist)
            })
        }

        alert.addAction(UIAlertAction(title: "New Playlist…", style: .default) { [weak self] _ in
            self?.presentNewPlaylistAlert(adding: track)
        })
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.popoverPresentationController?.sourceView = tableView
        present(alert, animated: true)
    }

    private func presentNewPlaylistAlert(adding track: Track) {
        let alert = UIAlertController(
            title: "New Playlist",
            message: "The song will be added after the playlist is created.",
            preferredStyle: .alert
        )
        alert.addTextField { textField in
            textField.placeholder = "Playlist Name"
            textField.autocapitalizationType = .words
            textField.returnKeyType = .done
        }
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Create", style: .default) { [weak self, weak alert] _ in
            guard let self else { return }
            let name = alert?.textFields?.first?.text ?? ""
            switch self.nanosApp.library.createPlaylist(named: name) {
            case .success(let playlist):
                self.nanosApp.library.add(track, to: playlist)
            case .failure(let error):
                DispatchQueue.main.async {
                    self.showAlert(title: "Could Not Create Playlist", message: error.localizedDescription)
                }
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
        nanosApp.library.tracks.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let identifier = "LocalTrackCell"
        let cell = tableView.dequeueReusableCell(withIdentifier: identifier)
            ?? UITableViewCell(style: .subtitle, reuseIdentifier: identifier)
        let track = nanosApp.library.tracks[indexPath.row]
        var configuration = cell.defaultContentConfiguration()
        configuration.text = track.title
        let details = [track.artist, track.album, track.genre]
            .compactMap { value -> String? in
                guard let value, !value.isEmpty else { return nil }
                return value
            }
        configuration.secondaryText = details.joined(separator: " • ")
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
        let selectedTrack = nanosApp.library.tracks[indexPath.row]
        guard let tabBarController,
              let playerNavigation = tabBarController.viewControllers?.first as? UINavigationController,
              let mainMenu = playerNavigation.viewControllers.first as? MainMenuViewController else {
            return
        }
        mainMenu.showNowPlaying(track: selectedTrack)
        playerNavigation.popToRootViewController(animated: false)
        tabBarController.selectedIndex = 0
    }

    func tableView(
        _ tableView: UITableView,
        trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath
    ) -> UISwipeActionsConfiguration? {
        let track = nanosApp.library.tracks[indexPath.row]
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

    func tableView(
        _ tableView: UITableView,
        leadingSwipeActionsConfigurationForRowAt indexPath: IndexPath
    ) -> UISwipeActionsConfiguration? {
        let track = nanosApp.library.tracks[indexPath.row]
        let playlistAction = UIContextualAction(
            style: .normal,
            title: "Playlists"
        ) { [weak self] _, _, done in
            self?.presentPlaylistOptions(for: track)
            done(true)
        }
        playlistAction.backgroundColor = .systemIndigo
        playlistAction.image = UIImage(systemName: "music.note.house")
        let configuration = UISwipeActionsConfiguration(actions: [playlistAction])
        configuration.performsFirstActionWithFullSwipe = false
        return configuration
    }
}

extension LocalTracksViewController: UIDocumentPickerDelegate {
    func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
        guard let url = urls.first else { return }
        switch nanosApp.library.importAudio(from: url) {
        case .success(let track):
            TrackSetupCoordinator.presentChoice(for: track, from: self)
        case .failure(let error):
            showAlert(title: "Could Not Import", message: error.localizedDescription)
        }
    }
}
