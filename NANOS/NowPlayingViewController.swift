import UIKit

// Storyboard-based playback controls kept for the full UIKit flow.
final class NowPlayingViewController: UIViewController {
    @IBOutlet private weak var artworkImageView: UIImageView!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var artistLabel: UILabel!
    @IBOutlet private weak var albumLabel: UILabel!
    @IBOutlet private weak var progressSlider: UISlider!
    @IBOutlet private weak var elapsedLabel: UILabel!
    @IBOutlet private weak var remainingLabel: UILabel!
    @IBOutlet private weak var previousButton: UIButton!
    @IBOutlet private weak var playPauseButton: UIButton!
    @IBOutlet private weak var nextButton: UIButton!
    @IBOutlet private weak var volumeSlider: UISlider!

    var track: Track?

    private let nanosApp = AppEnvironment.shared
    private var shouldStartTrack = true

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Now Playing"
        artworkImageView.layer.cornerRadius = 14
        artworkImageView.clipsToBounds = true
        artworkImageView.contentMode = .scaleAspectFill
        progressSlider.addTarget(self, action: #selector(progressChanged), for: .valueChanged)
        previousButton.addTarget(self, action: #selector(previousTapped), for: .touchUpInside)
        playPauseButton.addTarget(self, action: #selector(playPauseTapped), for: .touchUpInside)
        nextButton.addTarget(self, action: #selector(nextTapped), for: .touchUpInside)
        volumeSlider.addTarget(self, action: #selector(volumeChanged), for: .valueChanged)
        volumeSlider.value = Float(nanosApp.player.volume)
        configureButtonImages()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        nanosApp.player.onUpdate = { [weak self] in
            DispatchQueue.main.async {
                self?.updateInterface()
            }
        }
        nanosApp.player.onError = { [weak self] message in
            DispatchQueue.main.async {
                self?.showAlert(title: "Playback Error", message: message)
            }
        }

        if shouldStartTrack, let track,
           nanosApp.player.currentTrack?.id != track.id {
            nanosApp.player.play(
                track,
                in: nanosApp.library.tracks,
                urlProvider: nanosApp.library.audioURL(for:)
            )
        }
        shouldStartTrack = false
        updateInterface()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        nanosApp.player.onUpdate = nil
        nanosApp.player.onError = nil
    }

    @objc private func previousTapped() {
        nanosApp.player.previous()
    }

    @objc private func playPauseTapped() {
        if nanosApp.player.currentTrack == nil, let firstTrack = nanosApp.library.tracks.first {
            nanosApp.player.play(
                firstTrack,
                in: nanosApp.library.tracks,
                urlProvider: nanosApp.library.audioURL(for:)
            )
        } else {
            nanosApp.player.togglePlayPause()
        }
    }

    @objc private func nextTapped() {
        nanosApp.player.next()
    }

    @objc private func progressChanged() {
        nanosApp.player.seek(to: Double(progressSlider.value))
    }

    @objc private func volumeChanged() {
        nanosApp.player.volume = Double(volumeSlider.value)
    }

    private func updateInterface() {
        let currentTrack = nanosApp.player.currentTrack ?? track
        let hasTrack = currentTrack != nil
        titleLabel.text = currentTrack?.title ?? "Nothing Playing"
        artistLabel.text = currentTrack?.artist ?? "Import a song to begin"
        albumLabel.text = currentTrack?.album ?? ""

        if let artworkData = currentTrack?.artworkData,
           let image = UIImage(data: artworkData) {
            artworkImageView.image = image
            artworkImageView.backgroundColor = .clear
            artworkImageView.tintColor = nil
        } else {
            artworkImageView.image = UIImage(systemName: "music.note")
            artworkImageView.tintColor = .white
            artworkImageView.backgroundColor = NanosTheme.saved.bodyColor
        }

        let duration = nanosApp.player.duration > 0
            ? nanosApp.player.duration
            : (currentTrack?.duration ?? 0)
        progressSlider.minimumValue = 0
        progressSlider.maximumValue = Float(max(duration, 1))
        progressSlider.value = Float(nanosApp.player.elapsed)
        progressSlider.isEnabled = nanosApp.player.currentTrack != nil
        elapsedLabel.text = formatTime(nanosApp.player.elapsed)
        remainingLabel.text = "-\(formatTime(max(duration - nanosApp.player.elapsed, 0)))"
        previousButton.isEnabled = hasTrack
        playPauseButton.isEnabled = hasTrack || !nanosApp.library.tracks.isEmpty
        nextButton.isEnabled = hasTrack
        configureButtonImages()
    }

    private func configureButtonImages() {
        previousButton.setImage(UIImage(systemName: "backward.end.fill"), for: .normal)
        let playImage = nanosApp.player.isPlaying ? "pause.circle.fill" : "play.circle.fill"
        playPauseButton.setImage(UIImage(systemName: playImage), for: .normal)
        nextButton.setImage(UIImage(systemName: "forward.end.fill"), for: .normal)
        [previousButton, playPauseButton, nextButton].forEach {
            $0.tintColor = NanosTheme.saved.highlightColor
        }
    }

    private func formatTime(_ seconds: Double) -> String {
        guard seconds.isFinite else { return "0:00" }
        let totalSeconds = max(Int(seconds), 0)
        return String(format: "%d:%02d", totalSeconds / 60, totalSeconds % 60)
    }

    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
