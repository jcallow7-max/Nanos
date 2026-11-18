import Foundation

// The choice made after a file is imported.
enum TrackKind: String, Codable, CaseIterable {
    case original
    case existing

    var displayName: String {
        switch self {
        case .original: return "Original Track"
        case .existing: return "Existing Released Song"
        }
    }
}

// A local audio file plus the information NANOS displays for it.
struct Track: Identifiable, Codable, Equatable {
    let id: UUID
    var title: String
    var artist: String
    var album: String
    let audioFileName: String
    var artworkData: Data?
    var duration: Double
    let dateAdded: Date
    var isFavorite: Bool
    var kind: TrackKind?
    var genre: String?
    var catalogTrackID: Int?
    var catalogIdentifier: String?
    var catalogSource: String?
    var catalogURL: URL?

    init(
        id: UUID = UUID(),
        title: String,
        artist: String = "Unknown Artist",
        album: String = "Unknown Album",
        audioFileName: String,
        artworkData: Data? = nil,
        duration: Double = 0,
        dateAdded: Date = Date(),
        isFavorite: Bool = false,
        kind: TrackKind? = nil,
        genre: String? = nil,
        catalogTrackID: Int? = nil,
        catalogIdentifier: String? = nil,
        catalogSource: String? = nil,
        catalogURL: URL? = nil
    ) {
        self.id = id
        self.title = title
        self.artist = artist
        self.album = album
        self.audioFileName = audioFileName
        self.artworkData = artworkData
        self.duration = duration
        self.dateAdded = dateAdded
        self.isFavorite = isFavorite
        self.kind = kind
        self.genre = genre
        self.catalogTrackID = catalogTrackID
        self.catalogIdentifier = catalogIdentifier
        self.catalogSource = catalogSource
        self.catalogURL = catalogURL
    }

    var isCatalogLinked: Bool {
        catalogTrackID != nil || catalogIdentifier != nil
    }
}

// Playlists store track IDs so the audio file never gets duplicated.
struct Playlist: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String
    var trackIDs: [UUID]
    let dateCreated: Date

    init(
        id: UUID = UUID(),
        name: String,
        trackIDs: [UUID] = [],
        dateCreated: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.trackIDs = trackIDs
        self.dateCreated = dateCreated
    }
}
