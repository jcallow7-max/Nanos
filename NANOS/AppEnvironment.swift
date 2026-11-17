import Foundation

/// One shared place for the local library and audio player.
/// Both tabs can access the same state without duplicating it.
final class AppEnvironment {
    static let shared = AppEnvironment()

    let library = MusicLibrary()
    let player = AudioPlayer()
    let searchService: MusicSearching = CatalogSearchService()

    private init() {}
}
