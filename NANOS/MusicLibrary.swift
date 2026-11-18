import AVFoundation
import Foundation

// Copies audio files and saves the custom Track and Playlist data.
final class MusicLibrary {
    private(set) var tracks: [Track] = []
    private(set) var playlists: [Playlist] = []
    var onChange: (() -> Void)?

    private let fileManager = FileManager.default
    private let defaults: UserDefaults
    private let storageKey = "nanos.savedTracks"
    private let playlistStorageKey = "nanos.savedPlaylists"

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

    func playlist(withID id: UUID) -> Playlist? {
        playlists.first { $0.id == id }
    }

    func tracks(in playlist: Playlist) -> [Track] {
        let tracksByID = Dictionary(uniqueKeysWithValues: tracks.map { ($0.id, $0) })
        return playlist.trackIDs.compactMap { tracksByID[$0] }
    }

    func contains(_ track: Track, in playlist: Playlist) -> Bool {
        playlist.trackIDs.contains(track.id)
    }

    @discardableResult
    func createPlaylist(named name: String) -> Result<Playlist, Error> {
        let cleanName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanName.isEmpty else {
            return .failure(PlaylistError.emptyName)
        }
        guard !playlists.contains(where: {
            $0.name.localizedCaseInsensitiveCompare(cleanName) == .orderedSame
        }) else {
            return .failure(PlaylistError.duplicateName)
        }

        let playlist = Playlist(name: cleanName)
        playlists.append(playlist)
        sortPlaylists()
        save()
        onChange?()
        return .success(playlist)
    }

    @discardableResult
    func rename(_ playlist: Playlist, to name: String) -> Result<Playlist, Error> {
        let cleanName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanName.isEmpty else {
            return .failure(PlaylistError.emptyName)
        }
        guard !playlists.contains(where: {
            $0.id != playlist.id
                && $0.name.localizedCaseInsensitiveCompare(cleanName) == .orderedSame
        }) else {
            return .failure(PlaylistError.duplicateName)
        }
        guard let index = playlists.firstIndex(where: { $0.id == playlist.id }) else {
            return .failure(PlaylistError.notFound)
        }

        playlists[index].name = cleanName
        let updatedPlaylist = playlists[index]
        sortPlaylists()
        save()
        onChange?()
        return .success(updatedPlaylist)
    }

    func delete(_ playlist: Playlist) {
        playlists.removeAll { $0.id == playlist.id }
        save()
        onChange?()
    }

    func add(_ track: Track, to playlist: Playlist) {
        guard let index = playlists.firstIndex(where: { $0.id == playlist.id }),
              !playlists[index].trackIDs.contains(track.id) else { return }
        playlists[index].trackIDs.append(track.id)
        save()
        onChange?()
    }

    func remove(_ track: Track, from playlist: Playlist) {
        guard let index = playlists.firstIndex(where: { $0.id == playlist.id }) else { return }
        playlists[index].trackIDs.removeAll { $0 == track.id }
        save()
        onChange?()
    }

    func toggle(_ track: Track, in playlist: Playlist) {
        if contains(track, in: playlist) {
            remove(track, from: playlist)
        } else {
            add(track, to: playlist)
        }
    }

    func audioURL(for track: Track) -> URL {
        audioFolder.appendingPathComponent(track.audioFileName)
    }

    @discardableResult
    func importAudio(from sourceURL: URL) -> Result<Track, Error> {
        // Files gives NANOS a security-scoped URL on a real iPhone.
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

            let durationReader = try AVAudioPlayer(contentsOf: destination)
            let cleanTitle = sourceURL.deletingPathExtension().lastPathComponent
            let track = Track(
                title: cleanTitle.isEmpty ? "Untitled" : cleanTitle,
                audioFileName: storedName,
                duration: durationReader.duration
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
            for index in playlists.indices {
                playlists[index].trackIDs.removeAll { $0 == track.id }
            }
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
        // Track and Playlist both use Codable before going into UserDefaults.
        if let data = defaults.data(forKey: storageKey) {
            do {
                tracks = try JSONDecoder().decode([Track].self, from: data)
                sortTracks()
            } catch {
                tracks = []
            }
        }

        if let data = defaults.data(forKey: playlistStorageKey) {
            do {
                playlists = try JSONDecoder().decode([Playlist].self, from: data)
                let validTrackIDs = Set(tracks.map(\.id))
                for index in playlists.indices {
                    playlists[index].trackIDs.removeAll { !validTrackIDs.contains($0) }
                }
                sortPlaylists()
            } catch {
                playlists = []
            }
        }
    }

    private func save() {
        do {
            let data = try JSONEncoder().encode(tracks)
            defaults.set(data, forKey: storageKey)
        } catch {
            assertionFailure("Could not encode the NANOS music library: \(error)")
        }

        do {
            let data = try JSONEncoder().encode(playlists)
            defaults.set(data, forKey: playlistStorageKey)
        } catch {
            assertionFailure("Could not encode the NANOS playlists: \(error)")
        }
    }

    private func sortTracks() {
        tracks.sort { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
    }

    private func sortPlaylists() {
        playlists.sort { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }
}

enum LibraryError: LocalizedError {
    case unsupportedFormat

    var errorDescription: String? {
        "Choose an MP3, M4A, WAV, AAC, AIFF, or CAF audio file."
    }
}

enum PlaylistError: LocalizedError {
    case emptyName
    case duplicateName
    case notFound

    var errorDescription: String? {
        switch self {
        case .emptyName:
            return "Enter a playlist name."
        case .duplicateName:
            return "A playlist with that name already exists."
        case .notFound:
            return "That playlist could not be found."
        }
    }
}
