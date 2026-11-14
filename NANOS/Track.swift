import Foundation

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

    init(
        id: UUID = UUID(),
        title: String,
        artist: String = "Unknown Artist",
        album: String = "Unknown Album",
        audioFileName: String,
        artworkData: Data? = nil,
        duration: Double = 0,
        dateAdded: Date = Date(),
        isFavorite: Bool = false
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
    }
}
