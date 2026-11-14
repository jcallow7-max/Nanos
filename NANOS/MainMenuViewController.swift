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
    @IBOutlet private weak var nowPlayingHintLabel: UILabel!

    private let environment = AppEnvironment.shared
    private var selectedIndex = 0
    private var displayMode: PlayerDisplayMode = .menu
    private var pendingTrack: Track?

    private let menuItems: [MainMenuItem] = [
        MainMenuItem(title: "Songs", iconName: "music.note.list", action: .songs),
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
                self?.updateSongCount()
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
        if displayMode == .nowPlaying {
            renderNowPlayingMode()
        } else {
            renderMenuMode()
        }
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
        displayMode = .nowPlaying
        if isViewLoaded {
            renderNowPlayingMode()
        }
    }

    private func renderMenuMode() {
        displayMode = .menu
        headerLabel.text = "NANOS"
        nowPlayingContainer.isHidden = true
        menuTableView.isHidden = false
        menuTableView.reloadData()
        updateSongCount()
        highlightSelectedRow(scroll: false)
    }

    private func renderNowPlayingMode() {
        displayMode = .nowPlaying
        headerLabel.text = "Now Playing"
        menuTableView.isHidden = true
        nowPlayingContainer.isHidden = false
        updateNowPlayingDisplay()
    }

    private func updateSongCount() {
        guard displayMode == .menu else { return }
        let count = environment.library.tracks.count
        songCountLabel.text = count == 1 ? "1 song" : "\(count) songs"
    }

    private func updatePlaybackState() {
        wheelView.isPlaying = environment.player.isPlaying
    }

    private func updateNowPlayingDisplay() {
        guard isViewLoaded, displayMode == .nowPlaying else { return }

        let track = environment.player.currentTrack ?? pendingTrack
        nowPlayingTitleLabel.text = track?.title ?? "Nothing Playing"
        nowPlayingArtistLabel.text = track?.artist ?? "Choose a song from Songs"
        nowPlayingAlbumLabel.text = track?.album ?? ""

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

        if track == nil {
            nowPlayingHintLabel.text = "MENU: Back"
        } else if environment.player.isPlaying {
            nowPlayingHintLabel.text = "Playing • Wheel controls volume"
        } else {
            nowPlayingHintLabel.text = "Paused • Wheel controls volume"
        }
        songCountLabel.text = "VOL \(Int(environment.player.volume * 100))%"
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
        menuTableView.reloadData()
        if displayMode == .menu {
            highlightSelectedRow(scroll: false)
        }
    }

    private func handleWheelRotation(_ direction: Int) {
        switch displayMode {
        case .menu:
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
        case .nowPlaying:
            environment.player.togglePlayPause()
        }
    }

    private func handleMenuButton() {
        if displayMode == .nowPlaying {
            renderMenuMode()
        } else {
            navigationController?.popViewController(animated: true)
        }
    }

    private func moveSelection(by direction: Int) {
        guard !menuItems.isEmpty else { return }
        selectedIndex = (selectedIndex + direction + menuItems.count) % menuItems.count
        highlightSelectedRow(scroll: true)
    }

    private func highlightSelectedRow(scroll: Bool) {
        let indexPath = IndexPath(row: selectedIndex, section: 0)
        menuTableView.selectRow(
            at: indexPath,
            animated: true,
            scrollPosition: scroll ? .middle : .none
        )
    }

    private func activateSelection() {
        guard menuItems.indices.contains(selectedIndex) else { return }
        perform(menuItems[selectedIndex].action)
    }

    private func perform(_ action: MainMenuAction) {
        switch action {
        case .songs:
            let controller = storyboard?.instantiateViewController(
                withIdentifier: "LocalTracksViewController"
            )
            guard let tracksController = controller as? LocalTracksViewController else { return }
            navigationController?.pushViewController(tracksController, animated: true)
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
        menuItems.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let identifier = "MainMenuCell"
        let cell = tableView.dequeueReusableCell(withIdentifier: identifier)
            ?? UITableViewCell(style: .default, reuseIdentifier: identifier)
        let item = menuItems[indexPath.row]
        var configuration = cell.defaultContentConfiguration()
        configuration.text = item.title
        configuration.image = UIImage(systemName: item.iconName)
        configuration.imageProperties.tintColor = NanosTheme.saved.highlightColor
        cell.contentConfiguration = configuration
        cell.accessoryType = item.action.showsDisclosure ? .disclosureIndicator : .none

        let selectedBackground = UIView()
        selectedBackground.backgroundColor = NanosTheme.saved.highlightColor.withAlphaComponent(0.22)
        cell.selectedBackgroundView = selectedBackground
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        selectedIndex = indexPath.row
        activateSelection()
    }
}

extension MainMenuViewController: UIDocumentPickerDelegate {
    func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
        guard let url = urls.first else { return }
        switch environment.library.importAudio(from: url) {
        case .success(let track):
            showAlert(title: "Song Imported", message: "\(track.title) is saved in NANOS.")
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
    case nowPlaying
    case importSong
    case appearance
    case about

    var showsDisclosure: Bool {
        switch self {
        case .songs, .nowPlaying:
            return true
        case .importSong, .appearance, .about:
            return false
        }
    }
}

private enum PlayerDisplayMode: Equatable {
    case menu
    case nowPlaying
}
