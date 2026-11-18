import AVFoundation
import Foundation
import MediaPlayer
import UIKit

// Keeps local playback, the queue, and iOS Now Playing controls together.
final class AudioPlayer: NSObject, AVAudioPlayerDelegate {
    private static let volumeStorageKey = "nanos.playbackVolume"

    private(set) var currentTrack: Track?
    private(set) var isPlaying = false
    private(set) var elapsed: Double = 0
    private(set) var duration: Double = 0

    private var savedVolume: Double

    var volume: Double {
        get { savedVolume }
        set {
            let clampedVolume = min(max(newValue, 0), 1)
            savedVolume = clampedVolume
            player?.volume = Float(clampedVolume)
            UserDefaults.standard.set(clampedVolume, forKey: Self.volumeStorageKey)
            onUpdate?()
        }
    }

    var onUpdate: (() -> Void)?
    var onError: ((String) -> Void)?

    private var player: AVAudioPlayer?
    private var timer: Timer?
    private var queue: [Track] = []
    private var urlProvider: ((Track) -> URL)?
    private var isAudioSessionConfigured = false
    private var wasPlayingBeforeInterruption = false
    private var lastPublishedSecond = -1

    override init() {
        let defaults = UserDefaults.standard
        if defaults.object(forKey: Self.volumeStorageKey) == nil {
            savedVolume = 0.65
        } else {
            savedVolume = min(max(defaults.double(forKey: Self.volumeStorageKey), 0), 1)
        }
        super.init()
        configureRemoteCommands()
        observeAudioSessionChanges()
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    func play(_ track: Track, in tracks: [Track], urlProvider: @escaping (Track) -> URL) {
        queue = tracks
        self.urlProvider = urlProvider
        start(track)
    }

    func togglePlayPause() {
        guard let player else { return }
        if player.isPlaying {
            pausePlayback()
        } else {
            resumePlayback()
        }
    }

    func next() {
        changeTrack(by: 1)
    }

    func previous() {
        if elapsed > 3 {
            seek(to: 0)
        } else {
            changeTrack(by: -1)
        }
    }

    func seek(to time: Double) {
        guard let player else { return }
        player.currentTime = min(max(time, 0), player.duration)
        elapsed = player.currentTime
        updateNowPlayingPlaybackState()
        onUpdate?()
    }

    func adjustVolume(by change: Double) {
        volume += change
    }

    func adjustProgress(by seconds: Double) {
        seek(to: elapsed + seconds)
    }

    func stopIfPlaying(_ track: Track) {
        queue.removeAll { $0.id == track.id }
        guard currentTrack?.id == track.id else {
            updateNowPlayingPlaybackState()
            return
        }
        player?.stop()
        player = nil
        currentTrack = nil
        elapsed = 0
        duration = 0
        isPlaying = false
        stopTimer()
        clearNowPlayingInfo()
        onUpdate?()
    }

    func refreshTrack(_ track: Track, queue: [Track]) {
        self.queue = queue
        if currentTrack?.id == track.id {
            currentTrack = track
            publishNowPlayingInfo()
            onUpdate?()
        }
    }

    func updateQueue(_ tracks: [Track]) {
        queue = tracks
        updateNowPlayingPlaybackState()
    }

    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        next()
    }

    private func start(_ track: Track) {
        guard let urlProvider else { return }
        configureAudioSession()
        guard isAudioSessionConfigured else { return }
        player?.stop()
        stopTimer()
        do {
            let newPlayer = try AVAudioPlayer(contentsOf: urlProvider(track))
            newPlayer.delegate = self
            newPlayer.volume = Float(volume)
            newPlayer.prepareToPlay()
            guard newPlayer.play() else {
                player = nil
                currentTrack = nil
                elapsed = 0
                duration = 0
                isPlaying = false
                clearNowPlayingInfo()
                onError?("NANOS could not play this audio file.")
                onUpdate?()
                return
            }
            player = newPlayer
            currentTrack = track
            elapsed = 0
            duration = newPlayer.duration
            isPlaying = true
            lastPublishedSecond = 0
            publishNowPlayingInfo()
            startTimer()
            onUpdate?()
        } catch {
            player = nil
            currentTrack = nil
            elapsed = 0
            duration = 0
            onError?("NANOS could not play this audio file.")
            isPlaying = false
            stopTimer()
            clearNowPlayingInfo()
            onUpdate?()
        }
    }

    private func changeTrack(by offset: Int) {
        guard !queue.isEmpty,
              let currentTrack,
              let currentIndex = queue.firstIndex(where: { $0.id == currentTrack.id }) else { return }
        let newIndex = (currentIndex + offset + queue.count) % queue.count
        start(queue[newIndex])
    }

    private func startTimer() {
        stopTimer()
        timer = Timer.scheduledTimer(withTimeInterval: 0.25, repeats: true) { [weak self] _ in
            guard let self, let player = self.player else { return }
            self.elapsed = player.currentTime
            self.duration = player.duration
            let currentSecond = Int(self.elapsed)
            if currentSecond != self.lastPublishedSecond {
                self.lastPublishedSecond = currentSecond
                self.updateNowPlayingPlaybackState()
            }
            self.onUpdate?()
        }
    }

    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }

    private func configureAudioSession() {
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)
            isAudioSessionConfigured = true
        } catch {
            isAudioSessionConfigured = false
            onError?("NANOS could not start the audio system.")
        }
    }

    private func pausePlayback() {
        guard let player else { return }
        player.pause()
        elapsed = player.currentTime
        isPlaying = false
        stopTimer()
        updateNowPlayingPlaybackState()
        onUpdate?()
    }

    private func resumePlayback() {
        guard let player else { return }
        do {
            try AVAudioSession.sharedInstance().setActive(true)
            isAudioSessionConfigured = true
            if player.play() {
                isPlaying = true
                startTimer()
            } else {
                isPlaying = false
                onError?("NANOS could not resume this audio file.")
            }
        } catch {
            isAudioSessionConfigured = false
            isPlaying = false
            onError?("NANOS could not resume the audio system.")
        }
        updateNowPlayingPlaybackState()
        onUpdate?()
    }

    private func publishNowPlayingInfo() {
        guard let track = currentTrack else {
            clearNowPlayingInfo()
            return
        }

        var info: [String: Any] = [
            MPMediaItemPropertyTitle: track.title,
            MPMediaItemPropertyArtist: track.artist,
            MPMediaItemPropertyAlbumTitle: track.album,
            MPMediaItemPropertyPlaybackDuration: duration,
            MPNowPlayingInfoPropertyElapsedPlaybackTime: elapsed,
            MPNowPlayingInfoPropertyPlaybackRate: isPlaying ? 1.0 : 0.0,
            MPNowPlayingInfoPropertyMediaType: MPNowPlayingInfoMediaType.audio.rawValue
        ]

        if let genre = track.genre, !genre.isEmpty {
            info[MPMediaItemPropertyGenre] = genre
        }

        if let artworkData = track.artworkData,
           let artworkImage = UIImage(data: artworkData) {
            info[MPMediaItemPropertyArtwork] = MPMediaItemArtwork(
                boundsSize: artworkImage.size
            ) { _ in
                artworkImage
            }
        }

        if let queueIndex = queue.firstIndex(where: { $0.id == track.id }) {
            info[MPNowPlayingInfoPropertyPlaybackQueueCount] = queue.count
            info[MPNowPlayingInfoPropertyPlaybackQueueIndex] = queueIndex
        }

        MPNowPlayingInfoCenter.default().nowPlayingInfo = info
    }

    private func updateNowPlayingPlaybackState() {
        guard currentTrack != nil else {
            clearNowPlayingInfo()
            return
        }

        var info = MPNowPlayingInfoCenter.default().nowPlayingInfo ?? [:]
        info[MPMediaItemPropertyPlaybackDuration] = duration
        info[MPNowPlayingInfoPropertyElapsedPlaybackTime] = elapsed
        info[MPNowPlayingInfoPropertyPlaybackRate] = isPlaying ? 1.0 : 0.0

        if let currentTrack,
           let queueIndex = queue.firstIndex(where: { $0.id == currentTrack.id }) {
            info[MPNowPlayingInfoPropertyPlaybackQueueCount] = queue.count
            info[MPNowPlayingInfoPropertyPlaybackQueueIndex] = queueIndex
        }

        MPNowPlayingInfoCenter.default().nowPlayingInfo = info
    }

    private func clearNowPlayingInfo() {
        MPNowPlayingInfoCenter.default().nowPlayingInfo = nil
    }

    private func configureRemoteCommands() {
        // These are the buttons shown on the Lock Screen and in Control Center.
        let commandCenter = MPRemoteCommandCenter.shared()

        commandCenter.playCommand.isEnabled = true
        commandCenter.playCommand.addTarget { [weak self] _ in
            guard self?.currentTrack != nil else { return .noSuchContent }
            DispatchQueue.main.async {
                self?.resumePlayback()
            }
            return .success
        }

        commandCenter.pauseCommand.isEnabled = true
        commandCenter.pauseCommand.addTarget { [weak self] _ in
            guard self?.currentTrack != nil else { return .noSuchContent }
            DispatchQueue.main.async {
                self?.pausePlayback()
            }
            return .success
        }

        commandCenter.togglePlayPauseCommand.isEnabled = true
        commandCenter.togglePlayPauseCommand.addTarget { [weak self] _ in
            guard self?.currentTrack != nil else { return .noSuchContent }
            DispatchQueue.main.async {
                self?.togglePlayPause()
            }
            return .success
        }

        commandCenter.nextTrackCommand.isEnabled = true
        commandCenter.nextTrackCommand.addTarget { [weak self] _ in
            guard self?.currentTrack != nil else { return .noSuchContent }
            DispatchQueue.main.async {
                self?.next()
            }
            return .success
        }

        commandCenter.previousTrackCommand.isEnabled = true
        commandCenter.previousTrackCommand.addTarget { [weak self] _ in
            guard self?.currentTrack != nil else { return .noSuchContent }
            DispatchQueue.main.async {
                self?.previous()
            }
            return .success
        }

        commandCenter.changePlaybackPositionCommand.isEnabled = true
        commandCenter.changePlaybackPositionCommand.addTarget { [weak self] event in
            guard self?.currentTrack != nil,
                  let positionEvent = event as? MPChangePlaybackPositionCommandEvent else {
                return .commandFailed
            }
            DispatchQueue.main.async {
                self?.seek(to: positionEvent.positionTime)
            }
            return .success
        }
    }

    private func observeAudioSessionChanges() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleAudioInterruption(_:)),
            name: AVAudioSession.interruptionNotification,
            object: AVAudioSession.sharedInstance()
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleAudioRouteChange(_:)),
            name: AVAudioSession.routeChangeNotification,
            object: AVAudioSession.sharedInstance()
        )
    }

    @objc private func handleAudioInterruption(_ notification: Notification) {
        guard let rawType = notification.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt,
              let type = AVAudioSession.InterruptionType(rawValue: rawType) else { return }

        switch type {
        case .began:
            DispatchQueue.main.async { [weak self] in
                guard let self else { return }
                self.wasPlayingBeforeInterruption = self.isPlaying
                self.pausePlayback()
            }
        case .ended:
            let rawOptions = notification.userInfo?[AVAudioSessionInterruptionOptionKey] as? UInt ?? 0
            let options = AVAudioSession.InterruptionOptions(rawValue: rawOptions)
            DispatchQueue.main.async { [weak self] in
                guard let self else { return }
                if self.wasPlayingBeforeInterruption && options.contains(.shouldResume) {
                    self.resumePlayback()
                }
                self.wasPlayingBeforeInterruption = false
            }
        @unknown default:
            break
        }
    }

    @objc private func handleAudioRouteChange(_ notification: Notification) {
        guard let rawReason = notification.userInfo?[AVAudioSessionRouteChangeReasonKey] as? UInt,
              let reason = AVAudioSession.RouteChangeReason(rawValue: rawReason),
              reason == .oldDeviceUnavailable,
              let previousRoute = notification.userInfo?[AVAudioSessionRouteChangePreviousRouteKey]
                as? AVAudioSessionRouteDescription else { return }

        let privateListeningDeviceWasDisconnected = previousRoute.outputs.contains { output in
            switch output.portType {
            case .headphones, .bluetoothA2DP, .bluetoothHFP, .bluetoothLE:
                return true
            default:
                return false
            }
        }

        if privateListeningDeviceWasDisconnected {
            DispatchQueue.main.async { [weak self] in
                self?.pausePlayback()
            }
        }
    }
}
