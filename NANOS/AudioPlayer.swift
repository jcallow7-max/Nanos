import AVFoundation
import Foundation

final class AudioPlayer: NSObject, AVAudioPlayerDelegate {
    private(set) var currentTrack: Track?
    private(set) var isPlaying = false
    private(set) var elapsed: Double = 0
    private(set) var duration: Double = 0
    var volume: Double = 0.65 {
        didSet { player?.volume = Float(volume) }
    }
    var onUpdate: (() -> Void)?
    var onError: ((String) -> Void)?

    private var player: AVAudioPlayer?
    private var timer: Timer?
    private var queue: [Track] = []
    private var urlProvider: ((Track) -> URL)?
    private var isAudioSessionConfigured = false

    func play(_ track: Track, in tracks: [Track], urlProvider: @escaping (Track) -> URL) {
        if !isAudioSessionConfigured {
            configureAudioSession()
        }
        queue = tracks
        self.urlProvider = urlProvider
        start(track)
    }

    func togglePlayPause() {
        guard let player else { return }
        if player.isPlaying {
            player.pause()
            isPlaying = false
            stopTimer()
        } else {
            player.play()
            isPlaying = true
            startTimer()
        }
        onUpdate?()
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
        onUpdate?()
    }

    func adjustVolume(by change: Double) {
        volume = min(max(volume + change, 0), 1)
    }

    func adjustProgress(by seconds: Double) {
        seek(to: elapsed + seconds)
    }

    func stopIfPlaying(_ track: Track) {
        guard currentTrack?.id == track.id else { return }
        player?.stop()
        player = nil
        currentTrack = nil
        elapsed = 0
        duration = 0
        isPlaying = false
        stopTimer()
        onUpdate?()
    }

    func refreshTrack(_ track: Track, queue: [Track]) {
        self.queue = queue
        if currentTrack?.id == track.id {
            currentTrack = track
            onUpdate?()
        }
    }

    func updateQueue(_ tracks: [Track]) {
        queue = tracks
    }

    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        next()
    }

    private func start(_ track: Track) {
        guard let urlProvider else { return }
        do {
            let newPlayer = try AVAudioPlayer(contentsOf: urlProvider(track))
            newPlayer.delegate = self
            newPlayer.volume = Float(volume)
            newPlayer.prepareToPlay()
            newPlayer.play()
            player = newPlayer
            currentTrack = track
            elapsed = 0
            duration = newPlayer.duration
            isPlaying = true
            startTimer()
            onUpdate?()
        } catch {
            onError?("NANOS could not play this audio file.")
            isPlaying = false
            stopTimer()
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
            onError?("NANOS could not start the audio system.")
        }
    }
}
