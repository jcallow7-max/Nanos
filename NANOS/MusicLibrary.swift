import AVFoundation
import Foundation

final class MusicLibrary {
    private(set) var tracks: [Track] = []
    var onChange: (() -> Void)?

    private let fileManager = FileManager.default
    private let defaults: UserDefaults
    private let storageKey = "nanos.savedTracks"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        createFoldersIfNeeded()
        load()
    }

    var artists: [String] {
        Array(Set(tracks.map(\.artist))).sorted { $0.localizedCaseInsensitiveCompare($1) == .orderedAscending }
    }

    var albums: [String] {
        Array(Set(tracks.map(\.album))).sorted { $0.localizedCaseInsensitiveCompare($1) == .orderedAscending }
    }

    func tracks(forArtist artist: String) -> [Track] {
        tracks.filter { $0.artist == artist }
    }

    func tracks(forAlbum album: String) -> [Track] {
        tracks.filter { $0.album == album }
    }

    func audioURL(for track: Track) -> URL {
        audioFolder.appendingPathComponent(track.audioFileName)
    }

    @discardableResult
    func importAudio(from sourceURL: URL) -> Result<Track, Error> {
        let hasAccess = sourceURL.startAccessingSecurityScopedResource()
        var copiedURL: URL?
        defer {
            if hasAccess { sourceURL.stopAccessingSecurityScopedResource() }
        }

        do {
            let allowedExtensions = ["mp3", "m4a", "wav", "aac", "aif", "aiff", "caf"]
            let fileExtension = sourceURL.pathExtension.lowercased()
            guard allowedExtensions.contains(fileExtension) else {
                throw LibraryError.unsupportedFormat
            }

            let storedName = "\(UUID().uuidString).\(fileExtension)"
            let destination = audioFolder.appendingPathComponent(storedName)
            try fileManager.copyItem(at: sourceURL, to: destination)
            copiedURL = destination

            let player = try AVAudioPlayer(contentsOf: destination)
            let cleanTitle = sourceURL.deletingPathExtension().lastPathComponent
            let track = Track(
                title: cleanTitle.isEmpty ? "Untitled" : cleanTitle,
                audioFileName: storedName,
                duration: player.duration
            )
            tracks.append(track)
            sortTracks()
            save()
            onChange?()
            return .success(track)
        } catch {
            if let copiedURL, fileManager.fileExists(atPath: copiedURL.path) {
                try? fileManager.removeItem(at: copiedURL)
            }
            return .failure(error)
        }
    }

    func update(_ track: Track) {
        guard let index = tracks.firstIndex(where: { $0.id == track.id }) else { return }
        tracks[index] = track
        sortTracks()
        save()
        onChange?()
    }

    @discardableResult
    func delete(_ track: Track) -> Result<Void, Error> {
        do {
            let url = audioURL(for: track)
            if fileManager.fileExists(atPath: url.path) {
                try fileManager.removeItem(at: url)
            }
            tracks.removeAll { $0.id == track.id }
            save()
            onChange?()
            return .success(())
        } catch {
            return .failure(error)
        }
    }

    private var nanosFolder: URL {
        let documents = fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]
        return documents.appendingPathComponent("NANOS", isDirectory: true)
    }

    private var audioFolder: URL {
        nanosFolder.appendingPathComponent("Audio", isDirectory: true)
    }

    private func createFoldersIfNeeded() {
        try? fileManager.createDirectory(at: audioFolder, withIntermediateDirectories: true)
    }

    private func load() {
        guard let data = defaults.data(forKey: storageKey) else { return }
        do {
            tracks = try JSONDecoder().decode([Track].self, from: data)
            sortTracks()
        } catch {
            tracks = []
        }
    }

    private func save() {
        do {
            let data = try JSONEncoder().encode(tracks)
            defaults.set(data, forKey: storageKey)
        } catch {
            assertionFailure("Could not encode the NANOS music library: \(error)")
        }
    }

    private func sortTracks() {
        tracks.sort { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
    }
}

enum LibraryError: LocalizedError {
    case unsupportedFormat

    var errorDescription: String? {
        "Choose an MP3, M4A, WAV, AAC, AIFF, or CAF audio file."
    }
}
