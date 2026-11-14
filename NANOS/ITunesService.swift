import Foundation

struct ITunesSearchResponse: Codable {
    let resultCount: Int
    let results: [RemoteSong]
}

struct RemoteSong: Codable {
    let trackId: Int?
    let trackName: String
    let artistName: String
    let collectionName: String?
    let primaryGenreName: String?
    let artworkUrl100: URL?
    let previewUrl: URL?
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

/// A custom protocol makes the networking layer replaceable and testable.
/// It also demonstrates protocol use beyond UITableView protocols.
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
