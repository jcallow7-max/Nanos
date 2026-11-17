import Foundation

enum CatalogSearchError: LocalizedError {
    case allSourcesFailed

    var errorDescription: String? {
        "Both public music catalogs were unavailable. Check the connection and try again."
    }
}

/// Searches both sources every time. MusicBrainz is not only used when iTunes
/// returns zero rows, because an unrelated iTunes result should not hide a
/// better underground-music match.
final class CatalogSearchService: MusicSearching {
    private let iTunesService: MusicSearching
    private let musicBrainzService: MusicSearching

    init(
        iTunesService: MusicSearching = ITunesService(),
        musicBrainzService: MusicSearching = MusicBrainzService()
    ) {
        self.iTunesService = iTunesService
        self.musicBrainzService = musicBrainzService
    }

    func search(
        term: String,
        completion: @escaping (Result<[RemoteSong], Error>) -> Void
    ) {
        iTunesService.search(term: term) { [weak self] iTunesResult in
            guard let self else { return }
            self.musicBrainzService.search(term: term) { musicBrainzResult in
                let iTunesSongs = try? iTunesResult.get()
                let musicBrainzSongs = try? musicBrainzResult.get()

                if iTunesSongs == nil && musicBrainzSongs == nil {
                    completion(.failure(CatalogSearchError.allSourcesFailed))
                    return
                }

                let merged = self.mergedAndRanked(
                    (iTunesSongs ?? []) + (musicBrainzSongs ?? []),
                    for: term
                )
                completion(.success(merged))
            }
        }
    }

    private func mergedAndRanked(_ songs: [RemoteSong], for term: String) -> [RemoteSong] {
        var seen: Set<String> = []
        let uniqueSongs = songs.filter { song in
            let key = normalized("\(song.trackName)|\(song.artistName)")
            return seen.insert(key).inserted
        }

        return uniqueSongs.sorted { left, right in
            let leftScore = relevanceScore(for: left, term: term)
            let rightScore = relevanceScore(for: right, term: term)
            if leftScore != rightScore {
                return leftScore > rightScore
            }
            if left.catalogSource != right.catalogSource {
                return left.catalogSource == .iTunes
            }
            return left.trackName.localizedCaseInsensitiveCompare(right.trackName) == .orderedAscending
        }
    }

    private func relevanceScore(for song: RemoteSong, term: String) -> Int {
        let title = normalized(song.trackName)
        let artist = normalized(song.artistName)
        let album = normalized(song.collectionName ?? "")
        let completeResult = "\(title) \(artist) \(album)"
        let cleanedTerm = normalized(term)
        let tokens = cleanedTerm
            .components(separatedBy: CharacterSet.alphanumerics.inverted)
            .filter { $0.count > 1 }

        var score = tokens.reduce(0) { partial, token in
            partial + (completeResult.contains(token) ? 12 : 0)
        }
        if completeResult.contains(cleanedTerm) { score += 80 }
        if title == cleanedTerm { score += 120 }
        return score
    }

    private func normalized(_ value: String) -> String {
        value.folding(
            options: [.caseInsensitive, .diacriticInsensitive],
            locale: .current
        ).lowercased()
    }
}
