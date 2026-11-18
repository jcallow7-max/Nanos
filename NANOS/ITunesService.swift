import Foundation

struct ITunesSearchResponse: Codable {
    let resultCount: Int
    let results: [RemoteSong]
}

enum CatalogSource: String, Codable {
    case iTunes = "iTunes"
    case musicBrainz = "MusicBrainz"

    var displayName: String { rawValue }
}

struct RemoteSong: Codable {
    let trackId: Int?
    let trackName: String
    let artistName: String
    let collectionName: String?
    let primaryGenreName: String?
    let artworkUrl100: URL?
    let previewUrl: URL?
    let trackViewUrl: URL?
    let releaseDate: String?
    let source: CatalogSource?
    let catalogIdentifier: String?
    let directArtworkURL: URL?

    init(
        trackId: Int? = nil,
        trackName: String,
        artistName: String,
        collectionName: String? = nil,
        primaryGenreName: String? = nil,
        artworkUrl100: URL? = nil,
        previewUrl: URL? = nil,
        trackViewUrl: URL? = nil,
        releaseDate: String? = nil,
        source: CatalogSource? = nil,
        catalogIdentifier: String? = nil,
        directArtworkURL: URL? = nil
    ) {
        self.trackId = trackId
        self.trackName = trackName
        self.artistName = artistName
        self.collectionName = collectionName
        self.primaryGenreName = primaryGenreName
        self.artworkUrl100 = artworkUrl100
        self.previewUrl = previewUrl
        self.trackViewUrl = trackViewUrl
        self.releaseDate = releaseDate
        self.source = source
        self.catalogIdentifier = catalogIdentifier
        self.directArtworkURL = directArtworkURL
    }

    var catalogSource: CatalogSource {
        source ?? .iTunes
    }

    var resolvedCatalogIdentifier: String? {
        catalogIdentifier ?? trackId.map { String($0) }
    }

    var largeArtworkURL: URL? {
        if let directArtworkURL {
            return directArtworkURL
        }
        guard let artworkUrl100 else { return nil }
        let upgraded = artworkUrl100.absoluteString.replacingOccurrences(
            of: "100x100",
            with: "600x600"
        )
        return URL(string: upgraded)
    }
}

enum MusicSearchError: LocalizedError {
    case invalidURL
    case badResponse

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "NANOS could not create that search."
        case .badResponse:
            return "The music service returned an invalid response."
        }
    }
}

// This custom protocol lets both catalog services use the same search method.
protocol MusicSearching {
    func search(
        term: String,
        completion: @escaping (Result<[RemoteSong], Error>) -> Void
    )
}

final class ITunesService: MusicSearching {
    private let session: URLSession

    init(session: URLSession = .shared) {
        self.session = session
    }

    func search(
        term: String,
        completion: @escaping (Result<[RemoteSong], Error>) -> Void
    ) {
        // The escaping closure returns after URLSession finishes the request.
        var components = URLComponents(string: "https://itunes.apple.com/search")
        components?.queryItems = [
            URLQueryItem(name: "term", value: term),
            URLQueryItem(name: "media", value: "music"),
            URLQueryItem(name: "entity", value: "song"),
            URLQueryItem(name: "limit", value: "25")
        ]

        guard let url = components?.url else {
            completion(.failure(MusicSearchError.invalidURL))
            return
        }

        session.dataTask(with: url) { data, response, error in
            if let error {
                completion(.failure(error))
                return
            }

            guard let httpResponse = response as? HTTPURLResponse,
                  (200...299).contains(httpResponse.statusCode),
                  let data else {
                completion(.failure(MusicSearchError.badResponse))
                return
            }

            do {
                let response = try JSONDecoder().decode(ITunesSearchResponse.self, from: data)
                completion(.success(response.results))
            } catch {
                completion(.failure(error))
            }
        }.resume()
    }
}
