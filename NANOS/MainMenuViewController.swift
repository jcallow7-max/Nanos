import UniformTypeIdentifiers
import UIKit

final class MainMenuViewController: UIViewController {
    @IBOutlet private weak var headerLabel: UILabel!
    @IBOutlet private weak var songCountLabel: UILabel!
    @IBOutlet private weak var menuTableView: UITableView!
    @IBOutlet private weak var wheelView: ClickWheelView!

    @IBOutlet private weak var nowPlayingContainer: UIView!
    @IBOutlet private weak var nowPlayingArtworkView: UIImageView!
    @IBOutlet private weak var nowPlayingTitleLabel: UILabel!
    @IBOutlet private weak var nowPlayingArtistLabel: UILabel!
    @IBOutlet private weak var nowPlayingAlbumLabel: UILabel!
    @IBOutlet private weak var nowPlayingProgressView: UIProgressView!
    @IBOutlet private weak var nowPlayingElapsedLabel: UILabel!
    @IBOutlet private weak var nowPlayingRemainingLabel: UILabel!
    @IBOutlet private weak var nowPlayingVolumeSlider: UISlider!
    @IBOutlet private weak var nowPlayingHintLabel: UILabel!

    private let environment = AppEnvironment.shared
    private var selectedIndex = 0
    private var mainMenuSelectedIndex = 0
    private var playlistListSelectedIndex = 0
    private var displayMode: PlayerDisplayMode = .menu
    private var returnModeAfterNowPlaying: PlayerDisplayMode = .menu
    private var pendingTrack: Track?

    private let menuItems: [MainMenuItem] = [
        MainMenuItem(title: "Songs", iconName: "music.note.list", action: .songs),
        MainMenuItem(title: "Playlists", iconName: "music.note.house", action: .playlists),
        MainMenuItem(title: "Now Playing", iconName: "play.circle", action: .nowPlaying),
        MainMenuItem(title: "Import Song", iconName: "square.and.arrow.down", action: .importSong),
        MainMenuItem(title: "Appearance", iconName: "paintpalette", action: .appearance),
        MainMenuItem(title: "About", iconName: "info.circle", action: .about)
    ]

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "NANOS"
        navigationController?.tabBarItem.image = UIImage(systemName: "music.note.list")

        menuTableView.dataSource = self
        menuTableView.delegate = self
        menuTableView.rowHeight = 52
        menuTableView.separatorInset = .zero

        nowPlayingArtworkView.layer.cornerRadius = 8
        nowPlayingArtworkView.clipsToBounds = true
        nowPlayingContainer.isHidden = true
        nowPlayingVolumeSlider.minimumValue = 0
        nowPlayingVolumeSlider.maximumValue = 1
        nowPlayingVolumeSlider.isContinuous = true
        nowPlayingVolumeSlider.minimumValueImage = UIImage(systemName: "speaker.fill")
        nowPlayingVolumeSlider.maximumValueImage = UIImage(systemName: "speaker.wave.3.fill")
        nowPlayingVolumeSlider.addTarget(
            self,
            action: #selector(volumeSliderChanged(_:)),
            for: .valueChanged
        )

        wheelView.onRotate = { [weak self] direction in
            self?.handleWheelRotation(direction)
        }
        wheelView.onSelect = { [weak self] in
            self?.handleCenterButton()
        }
        wheelView.onMenu = { [weak self] in
            self?.handleMenuButton()
        }
        wheelView.onPrevious = { [weak self] in
            self?.environment.player.previous()
        }
        wheelView.onNext = { [weak self] in
            self?.environment.player.next()
        }
        wheelView.onPlayPause = { [weak self] in
            self?.environment.player.togglePlayPause()
            self?.updatePlaybackState()
            self?.updateNowPlayingDisplay()
        }

        applyTheme()
        renderMenuMode()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)

        environment.library.onChange = { [weak self] in
            DispatchQueue.main.async {
                self?.refreshCurrentDisplay()
            }
        }
        environment.player.onUpdate = { [weak self] in
            DispatchQueue.main.async {
                self?.updatePlaybackState()
                self?.updateNowPlayingDisplay()
            }
        }
        environment.player.onError = { [weak self] message in
            DispatchQueue.main.async {
                self?.showAlert(title: "Playback Error", message: message)
            }
        }

        if let pendingTrack {
            environment.player.play(
                pendingTrack,
                in: environment.library.tracks,
                urlProvider: environment.library.audioURL(for:)
            )
            self.pendingTrack = nil
        }

        applyTheme()
        refreshCurrentDisplay()
        updatePlaybackState()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        environment.library.onChange = nil
        environment.player.onUpdate = nil
        environment.player.onError = nil
    }

    func showNowPlaying(track: Track? = nil) {
        if let track {
            pendingTrack = track
        }
        returnModeAfterNowPlaying = .menu
        displayMode = .nowPlaying
        if isViewLoaded {
            renderNowPlayingMode()
        }
    }

    private func renderMenuMode() {
        displayMode = .menu
        selectedIndex = mainMenuSelectedIndex
        headerLabel.text = "NANOS"
        nowPlayingContainer.isHidden = true
        menuTableView.isHidden = false
        menuTableView.reloadData()
        updateHeaderStatus()
        highlightSelectedRow(scroll: false)
    }

    private func renderSongsMode(resetSelection: Bool = true) {
        displayMode = .songs
        if resetSelection { selectedIndex = 0 }
        headerLabel.text = "Songs"
        nowPlayingContainer.isHidden = true
        menuTableView.isHidden = false
        menuTableView.reloadData()
        updateHeaderStatus()
        clampSelection()
        highlightSelectedRow(scroll: false)
    }

    private func renderPlaylistsMode(resetSelection: Bool = true) {
        displayMode = .playlists
        if resetSelection { selectedIndex = 0 }
        headerLabel.text = "Playlists"
        nowPlayingContainer.isHidden = true
        menuTableView.isHidden = false
        menuTableView.reloadData()
        updateHeaderStatus()
        clampSelection()
        highlightSelectedRow(scroll: false)
    }

    private func renderPlaylistSongsMode(playlistID: UUID, resetSelection: Bool = true) {
        guard let playlist = environment.library.playlist(withID: playlistID) else {
            renderPlaylistsMode()
            return
        }
        displayMode = .playlistSongs(playlistID)
        if resetSelection { selectedIndex = 0 }
        headerLabel.text = playlist.name
        nowPlayingContainer.isHidden = true
        menuTableView.isHidden = false
        menuTableView.reloadData()
        updateHeaderStatus()
        clampSelection()
        highlightSelectedRow(scroll: false)
    }

    private func renderPlaylistEditorMode(playlistID: UUID, resetSelection: Bool = true) {
        guard environment.library.playlist(withID: playlistID) != nil else {
            renderPlaylistsMode()
            return
        }
        displayMode = .playlistEditor(playlistID)
        if resetSelection { selectedIndex = 0 }
        headerLabel.text = "Add / Remove"
        nowPlayingContainer.isHidden = true
        menuTableView.isHidden = false
        menuTableView.reloadData()
        updateHeaderStatus()
        clampSelection()
        highlightSelectedRow(scroll: false)
    }

    private func renderNowPlayingMode() {
        displayMode = .nowPlaying
        headerLabel.text = "Now Playing"
        menuTableView.isHidden = true
        nowPlayingContainer.isHidden = false
        updateNowPlayingDisplay()
    }

    private func refreshCurrentDisplay() {
        guard isViewLoaded else { return }
        switch displayMode {
        case .menu:
            renderMenuMode()
        case .songs:
            renderSongsMode(resetSelection: false)
        case .playlists:
            renderPlaylistsMode(resetSelection: false)
        case .playlistSongs(let playlistID):
            renderPlaylistSongsMode(playlistID: playlistID, resetSelection: false)
        case .playlistEditor(let playlistID):
            renderPlaylistEditorMode(playlistID: playlistID, resetSelection: false)
        case .nowPlaying:
            renderNowPlayingMode()
        }
    }

    private func updateHeaderStatus() {
        switch displayMode {
        case .menu, .songs:
            songCountLabel.text = countText(environment.library.tracks.count, singular: "song")
        case .playlists:
            songCountLabel.text = countText(environment.library.playlists.count, singular: "playlist")
        case .playlistSongs(let playlistID):
            let count = environment.library.playlist(withID: playlistID)
                .map { environment.library.tracks(in: $0).count } ?? 0
            songCountLabel.text = countText(count, singular: "song")
        case .playlistEditor(let playlistID):
            let count = environment.library.playlist(withID: playlistID)?.trackIDs.count ?? 0
            songCountLabel.text = "\(count) selected"
        case .nowPlaying:
            break
        }
    }

    private func countText(_ count: Int, singular: String) -> String {
        count == 1 ? "1 \(singular)" : "\(count) \(singular)s"
    }

    private func updatePlaybackState() {
        wheelView.isPlaying = environment.player.isPlaying
    }

    private func updateNowPlayingDisplay() {
        guard isViewLoaded, displayMode == .nowPlaying else { return }

        let track = environment.player.currentTrack ?? pendingTrack
        nowPlayingTitleLabel.text = track?.title ?? "Nothing Playing"
        nowPlayingArtistLabel.text = track?.artist ?? "Choose a song from Songs"
        if let track {
            let details = [track.album, track.genre]
                .compactMap { value -> String? in
                    guard let value, !value.isEmpty else { return nil }
                    return value
                }
            nowPlayingAlbumLabel.text = details.joined(separator: " • ")
        } else {
            nowPlayingAlbumLabel.text = ""
        }

        if let artworkData = track?.artworkData,
           let artwork = UIImage(data: artworkData) {
            nowPlayingArtworkView.image = artwork
            nowPlayingArtworkView.contentMode = .scaleAspectFill
            nowPlayingArtworkView.backgroundColor = .clear
        } else {
            nowPlayingArtworkView.image = UIImage(systemName: "music.note")
            nowPlayingArtworkView.contentMode = .center
            nowPlayingArtworkView.tintColor = .white
            nowPlayingArtworkView.backgroundColor = NanosTheme.saved.bodyColor
        }

        let duration = environment.player.duration > 0
            ? environment.player.duration
            : (track?.duration ?? 0)
        let progress = duration > 0 ? environment.player.elapsed / duration : 0
        nowPlayingProgressView.progress = Float(min(max(progress, 0), 1))
        nowPlayingProgressView.progressTintColor = NanosTheme.saved.highlightColor
        nowPlayingElapsedLabel.text = formatTime(environment.player.elapsed)
        nowPlayingRemainingLabel.text = "-\(formatTime(max(duration - environment.player.elapsed, 0)))"
        nowPlayingVolumeSlider.setValue(Float(environment.player.volume), animated: false)
        nowPlayingVolumeSlider.minimumTrackTintColor = NanosTheme.saved.highlightColor
        nowPlayingVolumeSlider.tintColor = NanosTheme.saved.highlightColor

        if track == nil {
            nowPlayingHintLabel.text = "MENU: Back"
        } else if environment.player.isPlaying {
            nowPlayingHintLabel.text = "Playing • Wheel controls volume"
        } else {
            nowPlayingHintLabel.text = "Paused • Wheel controls volume"
        }
        let volumePercent = Int((environment.player.volume * 100).rounded())
        songCountLabel.text = "VOL \(volumePercent)%"
    }

    @objc private func volumeSliderChanged(_ slider: UISlider) {
        environment.player.volume = Double(slider.value)
        updateNowPlayingDisplay()
    }

    private func formatTime(_ seconds: Double) -> String {
        guard seconds.isFinite else { return "0:00" }
        let totalSeconds = max(Int(seconds), 0)
        return String(format: "%d:%02d", totalSeconds / 60, totalSeconds % 60)
    }

    private func applyTheme() {
        let theme = NanosTheme.saved
        view.backgroundColor = theme.bodyColor
        wheelView.playerColor = theme.bodyColor
        navigationController?.navigationBar.tintColor = theme.highlightColor
        tabBarController?.tabBar.tintColor = theme.highlightColor
        menuTableView.tintColor = theme.highlightColor
        nowPlayingProgressView.progressTintColor = theme.highlightColor
        nowPlayingVolumeSlider.minimumTrackTintColor = theme.highlightColor
        nowPlayingVolumeSlider.tintColor = theme.highlightColor
        menuTableView.reloadData()
        if displayMode != .nowPlaying {
            highlightSelectedRow(scroll: false)
        }
    }

    private func handleWheelRotation(_ direction: Int) {
        switch displayMode {
        case .menu, .songs, .playlists, .playlistSongs(_), .playlistEditor(_):
            moveSelection(by: direction)
        case .nowPlaying:
            environment.player.adjustVolume(by: Double(direction) * 0.05)
            updateNowPlayingDisplay()
        }
    }

    private func handleCenterButton() {
        switch displayMode {
        case .menu:
            activateSelection()
        case .songs:
            playSelectedSong(at: selectedIndex, from: environment.library.tracks)
        case .playlists:
            activatePlaylistSelection()
        case .playlistSongs(let playlistID):
            guard let playlist = environment.library.playlist(withID: playlistID) else { return }
            if selectedIndex == 0 {
                renderPlaylistEditorMode(playlistID: playlistID)
            } else {
                playSelectedSong(
                    at: selectedIndex - 1,
                    from: environment.library.tracks(in: playlist)
                )
            }
        case .playlistEditor(let playlistID):
            toggleSelectedSong(in: playlistID)
        case .nowPlaying:
            environment.player.togglePlayPause()
        }
    }

    private func handleMenuButton() {
        switch displayMode {
        case .playlistSongs(_):
            selectedIndex = playlistListSelectedIndex
            renderPlaylistsMode(resetSelection: false)
        case .playlistEditor(let playlistID):
            renderPlaylistSongsMode(playlistID: playlistID)
        case .songs, .playlists:
            renderMenuMode()
        case .nowPlaying:
            displayMode = returnModeAfterNowPlaying
            refreshCurrentDisplay()
        case .menu:
            navigationController?.popViewController(animated: true)
        }
    }

    private func moveSelection(by direction: Int) {
        let count = currentRowCount
        guard count > 0 else { return }
        selectedIndex = (selectedIndex + direction + count) % count
        if displayMode == .menu {
            mainMenuSelectedIndex = selectedIndex
        } else if displayMode == .playlists {
            playlistListSelectedIndex = selectedIndex
        }
        highlightSelectedRow(scroll: true)
    }

    private func highlightSelectedRow(scroll: Bool) {
        guard currentRowCount > 0 else { return }
        let indexPath = IndexPath(row: selectedIndex, section: 0)
        menuTableView.selectRow(
            at: indexPath,
            animated: true,
            scrollPosition: scroll ? .middle : .none
        )
    }

    private func activateSelection() {
        guard menuItems.indices.contains(selectedIndex) else { return }
        mainMenuSelectedIndex = selectedIndex
        perform(menuItems[selectedIndex].action)
    }

    private func activatePlaylistSelection() {
        if selectedIndex == 0 {
            presentNewPlaylistAlert()
            return
        }
        let playlistIndex = selectedIndex - 1
        guard environment.library.playlists.indices.contains(playlistIndex) else { return }
        playlistListSelectedIndex = selectedIndex
        renderPlaylistSongsMode(playlistID: environment.library.playlists[playlistIndex].id)
    }

    private func playSelectedSong(at index: Int, from tracks: [Track]) {
        guard tracks.indices.contains(index) else { return }
        let track = tracks[index]
        returnModeAfterNowPlaying = displayMode
        environment.player.play(
            track,
            in: tracks,
            urlProvider: environment.library.audioURL(for:)
        )
        pendingTrack = nil
        renderNowPlayingMode()
    }

    private func toggleSelectedSong(in playlistID: UUID) {
        guard let playlist = environment.library.playlist(withID: playlistID),
              environment.library.tracks.indices.contains(selectedIndex) else { return }
        let track = environment.library.tracks[selectedIndex]
        environment.library.toggle(track, in: playlist)
        updateHeaderStatus()
        menuTableView.reloadRows(
            at: [IndexPath(row: selectedIndex, section: 0)],
            with: .none
        )
        highlightSelectedRow(scroll: false)
    }

    private var currentRowCount: Int {
        switch displayMode {
        case .menu:
            return menuItems.count
        case .songs:
            return max(environment.library.tracks.count, 1)
        case .playlists:
            return environment.library.playlists.count + 1
        case .playlistSongs(let playlistID):
            guard let playlist = environment.library.playlist(withID: playlistID) else { return 0 }
            return environment.library.tracks(in: playlist).count + 1
        case .playlistEditor(_):
            return max(environment.library.tracks.count, 1)
        case .nowPlaying:
            return 0
        }
    }

    private func clampSelection() {
        let count = currentRowCount
        selectedIndex = count > 0 ? min(max(selectedIndex, 0), count - 1) : 0
    }

    private func perform(_ action: MainMenuAction) {
        switch action {
        case .songs:
            renderSongsMode()
        case .playlists:
            renderPlaylistsMode()
        case .nowPlaying:
            showNowPlaying()
        case .importSong:
            presentImporter()
        case .appearance:
            presentAppearanceOptions()
        case .about:
            showAlert(
                title: "About NANOS",
                message: "NANOS is a local music-file player inspired by classic click-wheel players. It does not connect to a streaming account."
            )
        }
    }

    private func presentNewPlaylistAlert() {
        let alert = UIAlertController(
            title: "New Playlist",
            message: "Name the playlist.",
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
            switch self.environment.library.createPlaylist(named: name) {
            case .success(let playlist):
                self.renderPlaylistsMode(resetSelection: false)
                if let index = self.environment.library.playlists.firstIndex(where: {
                    $0.id == playlist.id
                }) {
                    self.selectedIndex = index + 1
                    self.playlistListSelectedIndex = self.selectedIndex
                    self.highlightSelectedRow(scroll: true)
                }
            case .failure(let error):
                DispatchQueue.main.async {
                    self.showAlert(title: "Could Not Create Playlist", message: error.localizedDescription)
                }
            }
        })
        present(alert, animated: true)
    }

    private func presentRenamePlaylistAlert(_ playlist: Playlist) {
        let alert = UIAlertController(
            title: "Rename Playlist",
            message: nil,
            preferredStyle: .alert
        )
        alert.addTextField { textField in
            textField.text = playlist.name
            textField.autocapitalizationType = .words
            textField.returnKeyType = .done
        }
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Save", style: .default) { [weak self, weak alert] _ in
            guard let self else { return }
            let name = alert?.textFields?.first?.text ?? ""
            if case .failure(let error) = self.environment.library.rename(playlist, to: name) {
                DispatchQueue.main.async {
                    self.showAlert(title: "Could Not Rename Playlist", message: error.localizedDescription)
                }
            }
        })
        present(alert, animated: true)
    }

    private func confirmDeletePlaylist(_ playlist: Playlist) {
        let alert = UIAlertController(
            title: "Delete \(playlist.name)?",
            message: "The songs stay in your NANOS library.",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: "Delete", style: .destructive) { [weak self] _ in
            guard let self else { return }

            self.environment.library.delete(playlist)

            // Keep the click-wheel selection valid and refresh this screen
            // immediately instead of waiting for the user to leave and return.
            self.playlistListSelectedIndex = min(
                self.playlistListSelectedIndex,
                self.environment.library.playlists.count
            )
            self.selectedIndex = self.playlistListSelectedIndex
            self.renderPlaylistsMode(resetSelection: false)
        })
        present(alert, animated: true)
    }

    private func presentImporter() {
        let picker = UIDocumentPickerViewController(forOpeningContentTypes: [.audio], asCopy: true)
        picker.delegate = self
        picker.allowsMultipleSelection = false
        present(picker, animated: true)
    }

    private func presentAppearanceOptions() {
        let alert = UIAlertController(
            title: "Appearance",
            message: "Choose a NANOS color.",
            preferredStyle: .actionSheet
        )
        NanosTheme.allCases.forEach { theme in
            alert.addAction(UIAlertAction(title: theme.rawValue, style: .default) { [weak self] _ in
                theme.save()
                self?.applyTheme()
            })
        }
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.popoverPresentationController?.sourceView = wheelView
        present(alert, animated: true)
    }

    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}

extension MainMenuViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        currentRowCount
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let identifier = "MainMenuCell"
        let cell = tableView.dequeueReusableCell(withIdentifier: identifier)
            ?? UITableViewCell(style: .default, reuseIdentifier: identifier)
        var configuration = cell.defaultContentConfiguration()
        cell.selectionStyle = .default
        cell.accessoryType = .none

        switch displayMode {
        case .menu:
            let item = menuItems[indexPath.row]
            configuration.text = item.title
            configuration.image = UIImage(systemName: item.iconName)
            cell.accessoryType = item.action.showsDisclosure ? .disclosureIndicator : .none

        case .songs:
            let tracks = environment.library.tracks
            if tracks.indices.contains(indexPath.row) {
                configure(configuration: &configuration, for: tracks[indexPath.row])
                cell.accessoryType = .disclosureIndicator
            } else {
                configuration.text = "No Songs Yet"
                configuration.secondaryText = "Use Import Song from the main menu"
                configuration.image = UIImage(systemName: "music.note")
                cell.selectionStyle = .none
            }

        case .playlists:
            if indexPath.row == 0 {
                configuration.text = "New Playlist"
                configuration.secondaryText = "Create a list for your files"
                configuration.image = UIImage(systemName: "plus.circle")
            } else {
                let playlist = environment.library.playlists[indexPath.row - 1]
                let count = environment.library.tracks(in: playlist).count
                configuration.text = playlist.name
                configuration.secondaryText = countText(count, singular: "song")
                configuration.image = UIImage(systemName: "music.note.house")
                cell.accessoryType = .disclosureIndicator
            }

        case .playlistSongs(let playlistID):
            if indexPath.row == 0 {
                configuration.text = "Add / Remove Songs"
                configuration.secondaryText = "Use the wheel and center button"
                configuration.image = UIImage(systemName: "text.badge.plus")
                cell.accessoryType = .disclosureIndicator
            } else {
                let tracks = environment.library.playlist(withID: playlistID)
                    .map { environment.library.tracks(in: $0) } ?? []
                let trackIndex = indexPath.row - 1
                if tracks.indices.contains(trackIndex) {
                    configure(configuration: &configuration, for: tracks[trackIndex])
                    cell.accessoryType = .disclosureIndicator
                }
            }

        case .playlistEditor(let playlistID):
            let tracks = environment.library.tracks
            if tracks.indices.contains(indexPath.row),
               let playlist = environment.library.playlist(withID: playlistID) {
                let track = tracks[indexPath.row]
                configure(configuration: &configuration, for: track)
                cell.accessoryType = environment.library.contains(track, in: playlist)
                    ? .checkmark
                    : .none
            } else {
                configuration.text = "No Songs Yet"
                configuration.secondaryText = "Import a song first"
                configuration.image = UIImage(systemName: "music.note")
                cell.selectionStyle = .none
            }

        case .nowPlaying:
            break
        }

        configuration.imageProperties.tintColor = NanosTheme.saved.highlightColor
        cell.contentConfiguration = configuration

        let selectedBackground = UIView()
        selectedBackground.backgroundColor = NanosTheme.saved.highlightColor.withAlphaComponent(0.22)
        cell.selectedBackgroundView = selectedBackground
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        selectedIndex = indexPath.row
        if displayMode == .menu {
            mainMenuSelectedIndex = selectedIndex
        } else if displayMode == .playlists {
            playlistListSelectedIndex = selectedIndex
        }
        handleCenterButton()
    }

    func tableView(
        _ tableView: UITableView,
        trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath
    ) -> UISwipeActionsConfiguration? {
        switch displayMode {
        case .playlists where indexPath.row > 0:
            let playlistIndex = indexPath.row - 1
            guard environment.library.playlists.indices.contains(playlistIndex) else { return nil }
            let playlist = environment.library.playlists[playlistIndex]

            let deleteAction = UIContextualAction(
                style: .destructive,
                title: "Delete"
            ) { [weak self] _, _, done in
                self?.confirmDeletePlaylist(playlist)
                done(true)
            }
            let renameAction = UIContextualAction(
                style: .normal,
                title: "Rename"
            ) { [weak self] _, _, done in
                self?.presentRenamePlaylistAlert(playlist)
                done(true)
            }
            renameAction.backgroundColor = NanosTheme.saved.highlightColor
            return UISwipeActionsConfiguration(actions: [deleteAction, renameAction])

        case .playlistSongs(let playlistID) where indexPath.row > 0:
            guard let playlist = environment.library.playlist(withID: playlistID) else { return nil }
            let tracks = environment.library.tracks(in: playlist)
            let trackIndex = indexPath.row - 1
            guard tracks.indices.contains(trackIndex) else { return nil }
            let track = tracks[trackIndex]
            let removeAction = UIContextualAction(
                style: .destructive,
                title: "Remove"
            ) { [weak self] _, _, done in
                self?.environment.library.remove(track, from: playlist)
                done(true)
            }
            return UISwipeActionsConfiguration(actions: [removeAction])

        default:
            return nil
        }
    }

    private func configure(
        configuration: inout UIListContentConfiguration,
        for track: Track
    ) {
        configuration.text = track.title
        let details = [track.artist, track.album]
            .filter { !$0.isEmpty }
        configuration.secondaryText = details.joined(separator: " • ")
        configuration.image = track.artworkData.flatMap { UIImage(data: $0) }
            ?? UIImage(systemName: "music.note")
        configuration.imageProperties.maximumSize = CGSize(width: 36, height: 36)
        configuration.imageProperties.cornerRadius = 5
    }
}

extension MainMenuViewController: UIDocumentPickerDelegate {
    func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
        guard let url = urls.first else { return }
        switch environment.library.importAudio(from: url) {
        case .success(let track):
            TrackSetupCoordinator.presentChoice(for: track, from: self)
        case .failure(let error):
            showAlert(title: "Could Not Import", message: error.localizedDescription)
        }
    }
}

private struct MainMenuItem {
    let title: String
    let iconName: String
    let action: MainMenuAction
}

private enum MainMenuAction {
    case songs
    case playlists
    case nowPlaying
    case importSong
    case appearance
    case about

    var showsDisclosure: Bool {
        switch self {
        case .songs, .playlists, .nowPlaying:
            return true
        case .importSong, .appearance, .about:
            return false
        }
    }
}

private enum PlayerDisplayMode: Equatable {
    case menu
    case songs
    case playlists
    case playlistSongs(UUID)
    case playlistEditor(UUID)
    case nowPlaying
}
