import UniformTypeIdentifiers
import UIKit

// One controller swaps the content inside the nano display.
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

    private let nanosApp = AppEnvironment.shared
    private var wheelIndex = 0
    private var savedMenuIndex = 0
    private var savedPlaylistIndex = 0
    // This enum state decides what the wheel and center button do.
    private var displayMode: PlayerDisplayMode = .menu
    private var returnModeAfterNowPlaying: PlayerDisplayMode = .menu
    private var trackFromLibrary: Track?

    private let menuItems: [MainMenuItem] = [
        MainMenuItem(title: "Songs", iconName: "music.note.list", action: .songs),
        MainMenuItem(title: "Playlists", iconName: "music.note.house", action: .playlists),
        MainMenuItem(title: "Now Playing", iconName: "play.circle", action: .nowPlaying),
        MainMenuItem(title: "Import Song", iconName: "square.and.arrow.down", action: .importSong),
        MainMenuItem(title: "Appearance", iconName: "paintpalette", action: .appearance),
        MainMenuItem(title: "About", iconName: "info.circle", action: .about)
    ]

    private var aboutItems: [AboutItem] {
        [
            AboutItem(
                title: "NANOS",
                subtitle: "Local music-file player",
                iconName: "info.circle.fill"
            ),
            AboutItem(
                title: "Songs",
                subtitle: countText(nanosApp.library.tracks.count, singular: "stored song"),
                iconName: "music.note"
            ),
            AboutItem(
                title: "Playlists",
                subtitle: countText(nanosApp.library.playlists.count, singular: "saved playlist"),
                iconName: "music.note.house"
            ),
            AboutItem(
                title: "Playback",
                subtitle: "Imported local audio only",
                iconName: "internaldrive"
            ),
            AboutItem(
                title: "Version",
                subtitle: "1.0",
                iconName: "number"
            )
        ]
    }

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
        nowPlayingVolumeSlider.isUserInteractionEnabled = false
        nowPlayingVolumeSlider.minimumValueImage = UIImage(systemName: "speaker.fill")
        nowPlayingVolumeSlider.maximumValueImage = UIImage(systemName: "speaker.wave.3.fill")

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
            self?.nanosApp.player.previous()
        }
        wheelView.onNext = { [weak self] in
            self?.nanosApp.player.next()
        }
        wheelView.onPlayPause = { [weak self] in
            self?.nanosApp.player.togglePlayPause()
            self?.updatePlaybackState()
            self?.updateNowPlayingDisplay()
        }

        applyTheme()
        renderMenuMode()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)

        nanosApp.library.onChange = { [weak self] in
            DispatchQueue.main.async {
                self?.refreshCurrentDisplay()
            }
        }
        nanosApp.player.onUpdate = { [weak self] in
            DispatchQueue.main.async {
                self?.updatePlaybackState()
                self?.updateNowPlayingDisplay()
            }
        }
        nanosApp.player.onError = { [weak self] message in
            DispatchQueue.main.async {
                self?.showAlert(title: "Playback Error", message: message)
            }
        }

        if let trackFromLibrary {
            nanosApp.player.play(
                trackFromLibrary,
                in: nanosApp.library.tracks,
                urlProvider: nanosApp.library.audioURL(for:)
            )
            self.trackFromLibrary = nil
        }

        applyTheme()
        refreshCurrentDisplay()
        updatePlaybackState()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        nanosApp.library.onChange = nil
        nanosApp.player.onUpdate = nil
        nanosApp.player.onError = nil
    }

    func showNowPlaying(track: Track? = nil) {
        if let track {
            trackFromLibrary = track
        }
        returnModeAfterNowPlaying = .menu
        displayMode = .nowPlaying
        if isViewLoaded {
            renderNowPlayingMode()
        }
    }

    private func renderMenuMode() {
        displayMode = .menu
        wheelIndex = savedMenuIndex
        headerLabel.text = "NANOS"
        nowPlayingContainer.isHidden = true
        menuTableView.isHidden = false
        menuTableView.reloadData()
        updateHeaderStatus()
        highlightSelectedRow(scroll: false)
    }

    private func renderSongsMode(resetSelection: Bool = true) {
        displayMode = .songs
        if resetSelection { wheelIndex = 0 }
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
        if resetSelection { wheelIndex = 0 }
        headerLabel.text = "Playlists"
        nowPlayingContainer.isHidden = true
        menuTableView.isHidden = false
        menuTableView.reloadData()
        updateHeaderStatus()
        clampSelection()
        highlightSelectedRow(scroll: false)
    }

    private func renderPlaylistSongsMode(playlistID: UUID, resetSelection: Bool = true) {
        guard let playlist = nanosApp.library.playlist(withID: playlistID) else {
            renderPlaylistsMode()
            return
        }
        displayMode = .playlistSongs(playlistID)
        if resetSelection { wheelIndex = 0 }
        headerLabel.text = playlist.name
        nowPlayingContainer.isHidden = true
        menuTableView.isHidden = false
        menuTableView.reloadData()
        updateHeaderStatus()
        clampSelection()
        highlightSelectedRow(scroll: false)
    }

    private func renderPlaylistEditorMode(playlistID: UUID, resetSelection: Bool = true) {
        guard nanosApp.library.playlist(withID: playlistID) != nil else {
            renderPlaylistsMode()
            return
        }
        displayMode = .playlistEditor(playlistID)
        if resetSelection { wheelIndex = 0 }
        headerLabel.text = "Add / Remove"
        nowPlayingContainer.isHidden = true
        menuTableView.isHidden = false
        menuTableView.reloadData()
        updateHeaderStatus()
        clampSelection()
        highlightSelectedRow(scroll: false)
    }

    private func renderAppearanceMode(resetSelection: Bool = true) {
        displayMode = .appearance
        if resetSelection {
            wheelIndex = NanosTheme.allCases.firstIndex(of: NanosTheme.saved) ?? 0
        }
        headerLabel.text = "Appearance"
        nowPlayingContainer.isHidden = true
        menuTableView.isHidden = false
        menuTableView.reloadData()
        updateHeaderStatus()
        clampSelection()
        highlightSelectedRow(scroll: false)
    }

    private func renderAboutMode(resetSelection: Bool = true) {
        displayMode = .about
        if resetSelection { wheelIndex = 0 }
        headerLabel.text = "About"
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
        case .appearance:
            renderAppearanceMode(resetSelection: false)
        case .about:
            renderAboutMode(resetSelection: false)
        case .nowPlaying:
            renderNowPlayingMode()
        }
    }

    private func updateHeaderStatus() {
        switch displayMode {
        case .menu, .songs:
            songCountLabel.text = countText(nanosApp.library.tracks.count, singular: "song")
        case .playlists:
            songCountLabel.text = countText(nanosApp.library.playlists.count, singular: "playlist")
        case .playlistSongs(let playlistID):
            let count = nanosApp.library.playlist(withID: playlistID)
                .map { nanosApp.library.tracks(in: $0).count } ?? 0
            songCountLabel.text = countText(count, singular: "song")
        case .playlistEditor(let playlistID):
            let count = nanosApp.library.playlist(withID: playlistID)?.trackIDs.count ?? 0
            songCountLabel.text = "\(count) selected"
        case .appearance:
            songCountLabel.text = "\(NanosTheme.allCases.count) colors"
        case .about:
            songCountLabel.text = "Local only"
        case .nowPlaying:
            break
        }
    }

    private func countText(_ count: Int, singular: String) -> String {
        count == 1 ? "1 \(singular)" : "\(count) \(singular)s"
    }

    private func updatePlaybackState() {
        wheelView.isPlaying = nanosApp.player.isPlaying
    }

    private func updateNowPlayingDisplay() {
        guard isViewLoaded, displayMode == .nowPlaying else { return }

        let track = nanosApp.player.currentTrack ?? trackFromLibrary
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

        let duration = nanosApp.player.duration > 0
            ? nanosApp.player.duration
            : (track?.duration ?? 0)
        let progress = duration > 0 ? nanosApp.player.elapsed / duration : 0
        nowPlayingProgressView.progress = Float(min(max(progress, 0), 1))
        nowPlayingProgressView.progressTintColor = NanosTheme.saved.highlightColor
        nowPlayingElapsedLabel.text = formatTime(nanosApp.player.elapsed)
        nowPlayingRemainingLabel.text = "-\(formatTime(max(duration - nanosApp.player.elapsed, 0)))"
        nowPlayingVolumeSlider.setValue(Float(nanosApp.player.volume), animated: false)
        nowPlayingVolumeSlider.minimumTrackTintColor = NanosTheme.saved.highlightColor
        nowPlayingVolumeSlider.tintColor = NanosTheme.saved.highlightColor

        if track == nil {
            nowPlayingHintLabel.text = "MENU: Back"
        } else if nanosApp.player.isPlaying {
            nowPlayingHintLabel.text = "Playing • Wheel controls volume"
        } else {
            nowPlayingHintLabel.text = "Paused • Wheel controls volume"
        }
        let volumePercent = Int((nanosApp.player.volume * 100).rounded())
        songCountLabel.text = "VOL \(volumePercent)%"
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
        case .menu, .songs, .playlists, .playlistSongs(_), .playlistEditor(_),
             .appearance, .about:
            moveSelection(by: direction)
        case .nowPlaying:
            nanosApp.player.adjustVolume(by: Double(direction) * 0.05)
            updateNowPlayingDisplay()
        }
    }

    private func handleCenterButton() {
        switch displayMode {
        case .menu:
            activateSelection()
        case .songs:
            playSelectedSong(at: wheelIndex, from: nanosApp.library.tracks)
        case .playlists:
            activatePlaylistSelection()
        case .playlistSongs(let playlistID):
            guard let playlist = nanosApp.library.playlist(withID: playlistID) else { return }
            if wheelIndex == 0 {
                renderPlaylistEditorMode(playlistID: playlistID)
            } else {
                playSelectedSong(
                    at: wheelIndex - 1,
                    from: nanosApp.library.tracks(in: playlist)
                )
            }
        case .playlistEditor(let playlistID):
            toggleSelectedSong(in: playlistID)
        case .appearance:
            guard NanosTheme.allCases.indices.contains(wheelIndex) else { return }
            NanosTheme.allCases[wheelIndex].save()
            applyTheme()
            updateHeaderStatus()
        case .about:
            break
        case .nowPlaying:
            nanosApp.player.togglePlayPause()
        }
    }

    private func handleMenuButton() {
        switch displayMode {
        case .playlistSongs(_):
            wheelIndex = savedPlaylistIndex
            renderPlaylistsMode(resetSelection: false)
        case .playlistEditor(let playlistID):
            renderPlaylistSongsMode(playlistID: playlistID)
        case .songs, .playlists, .appearance, .about:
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
        wheelIndex = (wheelIndex + direction + count) % count
        if displayMode == .menu {
            savedMenuIndex = wheelIndex
        } else if displayMode == .playlists {
            savedPlaylistIndex = wheelIndex
        }
        highlightSelectedRow(scroll: true)
    }

    private func highlightSelectedRow(scroll: Bool) {
        guard currentRowCount > 0 else { return }
        let indexPath = IndexPath(row: wheelIndex, section: 0)
        menuTableView.selectRow(
            at: indexPath,
            animated: true,
            scrollPosition: scroll ? .middle : .none
        )
    }

    private func activateSelection() {
        guard menuItems.indices.contains(wheelIndex) else { return }
        savedMenuIndex = wheelIndex
        perform(menuItems[wheelIndex].action)
    }

    private func activatePlaylistSelection() {
        if wheelIndex == 0 {
            presentNewPlaylistAlert()
            return
        }
        let playlistIndex = wheelIndex - 1
        guard nanosApp.library.playlists.indices.contains(playlistIndex) else { return }
        savedPlaylistIndex = wheelIndex
        renderPlaylistSongsMode(playlistID: nanosApp.library.playlists[playlistIndex].id)
    }

    private func playSelectedSong(at index: Int, from tracks: [Track]) {
        guard tracks.indices.contains(index) else { return }
        let track = tracks[index]
        returnModeAfterNowPlaying = displayMode
        nanosApp.player.play(
            track,
            in: tracks,
            urlProvider: nanosApp.library.audioURL(for:)
        )
        trackFromLibrary = nil
        renderNowPlayingMode()
    }

    private func toggleSelectedSong(in playlistID: UUID) {
        guard let playlist = nanosApp.library.playlist(withID: playlistID),
              nanosApp.library.tracks.indices.contains(wheelIndex) else { return }
        let track = nanosApp.library.tracks[wheelIndex]
        nanosApp.library.toggle(track, in: playlist)
        updateHeaderStatus()
        menuTableView.reloadRows(
            at: [IndexPath(row: wheelIndex, section: 0)],
            with: .none
        )
        highlightSelectedRow(scroll: false)
    }

    private var currentRowCount: Int {
        switch displayMode {
        case .menu:
            return menuItems.count
        case .songs:
            return max(nanosApp.library.tracks.count, 1)
        case .playlists:
            return nanosApp.library.playlists.count + 1
        case .playlistSongs(let playlistID):
            guard let playlist = nanosApp.library.playlist(withID: playlistID) else { return 0 }
            return nanosApp.library.tracks(in: playlist).count + 1
        case .playlistEditor(_):
            return max(nanosApp.library.tracks.count, 1)
        case .appearance:
            return NanosTheme.allCases.count
        case .about:
            return aboutItems.count
        case .nowPlaying:
            return 0
        }
    }

    private func clampSelection() {
        let count = currentRowCount
        wheelIndex = count > 0 ? min(max(wheelIndex, 0), count - 1) : 0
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
            renderAppearanceMode()
        case .about:
            renderAboutMode()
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
            switch self.nanosApp.library.createPlaylist(named: name) {
            case .success(let playlist):
                self.renderPlaylistsMode(resetSelection: false)
                if let index = self.nanosApp.library.playlists.firstIndex(where: {
                    $0.id == playlist.id
                }) {
                    self.wheelIndex = index + 1
                    self.savedPlaylistIndex = self.wheelIndex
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
            if case .failure(let error) = self.nanosApp.library.rename(playlist, to: name) {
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

            self.nanosApp.library.delete(playlist)

            // Keep the click-wheel selection valid and refresh this screen
            // immediately instead of waiting for the user to leave and return.
            self.savedPlaylistIndex = min(
                self.savedPlaylistIndex,
                self.nanosApp.library.playlists.count
            )
            self.wheelIndex = self.savedPlaylistIndex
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
            let tracks = nanosApp.library.tracks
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
                let playlist = nanosApp.library.playlists[indexPath.row - 1]
                let count = nanosApp.library.tracks(in: playlist).count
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
                let tracks = nanosApp.library.playlist(withID: playlistID)
                    .map { nanosApp.library.tracks(in: $0) } ?? []
                let trackIndex = indexPath.row - 1
                if tracks.indices.contains(trackIndex) {
                    configure(configuration: &configuration, for: tracks[trackIndex])
                    cell.accessoryType = .disclosureIndicator
                }
            }

        case .playlistEditor(let playlistID):
            let tracks = nanosApp.library.tracks
            if tracks.indices.contains(indexPath.row),
               let playlist = nanosApp.library.playlist(withID: playlistID) {
                let track = tracks[indexPath.row]
                configure(configuration: &configuration, for: track)
                cell.accessoryType = nanosApp.library.contains(track, in: playlist)
                    ? .checkmark
                    : .none
            } else {
                configuration.text = "No Songs Yet"
                configuration.secondaryText = "Import a song first"
                configuration.image = UIImage(systemName: "music.note")
                cell.selectionStyle = .none
            }

        case .appearance:
            let themes = NanosTheme.allCases
            if themes.indices.contains(indexPath.row) {
                let theme = themes[indexPath.row]
                configuration.text = theme.rawValue
                configuration.secondaryText = theme == NanosTheme.saved ? "Current color" : nil
                configuration.image = UIImage(systemName: "circle.fill")
                cell.accessoryType = theme == NanosTheme.saved ? .checkmark : .none
            }

        case .about:
            if aboutItems.indices.contains(indexPath.row) {
                let item = aboutItems[indexPath.row]
                configuration.text = item.title
                configuration.secondaryText = item.subtitle
                configuration.image = UIImage(systemName: item.iconName)
            }

        case .nowPlaying:
            break
        }

        if displayMode == .appearance,
           NanosTheme.allCases.indices.contains(indexPath.row) {
            configuration.imageProperties.tintColor = NanosTheme.allCases[indexPath.row].bodyColor
        } else {
            configuration.imageProperties.tintColor = NanosTheme.saved.highlightColor
        }
        cell.contentConfiguration = configuration

        let selectedBackground = UIView()
        selectedBackground.backgroundColor = NanosTheme.saved.highlightColor.withAlphaComponent(0.22)
        cell.selectedBackgroundView = selectedBackground
        return cell
    }

    func tableView(_ tableView: UITableView, shouldHighlightRowAt indexPath: IndexPath) -> Bool {
        false
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        // The upper display behaves like a non-touch click-wheel player.
        // Direct row taps never activate an item; the wheel and center button do.
        highlightSelectedRow(scroll: false)
    }

    func tableView(
        _ tableView: UITableView,
        trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath
    ) -> UISwipeActionsConfiguration? {
        switch displayMode {
        case .playlists where indexPath.row > 0:
            let playlistIndex = indexPath.row - 1
            guard nanosApp.library.playlists.indices.contains(playlistIndex) else { return nil }
            let playlist = nanosApp.library.playlists[playlistIndex]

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
            guard let playlist = nanosApp.library.playlist(withID: playlistID) else { return nil }
            let tracks = nanosApp.library.tracks(in: playlist)
            let trackIndex = indexPath.row - 1
            guard tracks.indices.contains(trackIndex) else { return nil }
            let track = tracks[trackIndex]
            let removeAction = UIContextualAction(
                style: .destructive,
                title: "Remove"
            ) { [weak self] _, _, done in
                self?.nanosApp.library.remove(track, from: playlist)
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
        switch nanosApp.library.importAudio(from: url) {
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

private struct AboutItem {
    let title: String
    let subtitle: String
    let iconName: String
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
        case .songs, .playlists, .nowPlaying, .appearance, .about:
            return true
        case .importSong:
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
    case appearance
    case about
    case nowPlaying
}
