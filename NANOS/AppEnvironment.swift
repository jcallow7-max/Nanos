import Foundation

// Both tabs use the same library, player, and search service.
final class AppEnvironment {
    static let shared = AppEnvironment()

    let library = MusicLibrary()
    let player = AudioPlayer()
    let searchService: MusicSearching = CatalogSearchService()

    private init() {}
}
