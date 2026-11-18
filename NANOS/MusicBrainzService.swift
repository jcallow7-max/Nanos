import Foundation

private struct MusicBrainzSearchResponse: Decodable {
    let recordings: [MusicBrainzRecording]
}

private struct MusicBrainzRecording: Decodable {
    let id: String
    let title: String
    let artistCredit: [MusicBrainzNameCredit]?
    let firstReleaseDate: String?
    let releases: [MusicBrainzRelease]?
    let genres: [MusicBrainzGenre]?

    enum CodingKeys: String, CodingKey {
        case id
        case title
        case releases
        case genres
        case artistCredit = "artist-credit"
        case firstReleaseDate = "first-release-date"
    }
}

private struct MusicBrainzNameCredit: Decodable {
    let name: String?
    let joinphrase: String?
    let artist: MusicBrainzArtist?

    var displayName: String {
        name ?? artist?.name ?? "Unknown Artist"
    }
}

private struct MusicBrainzArtist: Decodable {
    let name: String
}

private struct MusicBrainzRelease: Decodable {
    let id: String
    let title: String
    let status: String?
    let date: String?
    let coverArtArchive: MusicBrainzCoverArtAvailability?

    enum CodingKeys: String, CodingKey {
        case id
        case title
        case status
        case date
        case coverArtArchive = "cover-art-archive"
    }
}

private struct MusicBrainzCoverArtAvailability: Decodable {
    let artwork: Bool?
    let front: Bool?
}

private struct MusicBrainzGenre: Decodable {
    let name: String
    let count: Int?
}

enum MusicBrainzSearchError: LocalizedError {
    case invalidURL
    case badResponse

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "NANOS could not create the MusicBrainz search."
        case .badResponse:
            return "MusicBrainz returned an invalid response."
        }
    }
}

// MusicBrainz gives NANOS better coverage for some underground releases.
final class MusicBrainzService: MusicSearching {
    private let session: URLSession
    private let schedulingQueue = DispatchQueue(label: "com.jacksoncalloway.NANOS.musicbrainz")
    private var lastScheduledRequest = Date.distantPast

    init(session: URLSession = .shared) {
        self.session = session
    }

    func search(
        term: String,
        completion: @escaping (Result<[RemoteSong], Error>) -> Void
    ) {
        let cleanedTerm = term.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanedTerm.isEmpty else {
            completion(.success([]))
            return
        }

        // MusicBrainz allows one request per second per client/IP. Scheduling
        // searches here keeps quick repeated searches inside that limit.
        schedulingQueue.async { [weak self] in
            guard let self else { return }
            let now = Date()
            let earliestStart = self.lastScheduledRequest.addingTimeInterval(1.05)
            let delay = max(earliestStart.timeIntervalSince(now), 0)
            self.lastScheduledRequest = now.addingTimeInterval(delay)

            self.schedulingQueue.asyncAfter(deadline: .now() + delay) { [weak self] in
                self?.performSearch(term: cleanedTerm, completion: completion)
            }
        }
    }

    private func performSearch(
        term: String,
        completion: @escaping (Result<[RemoteSong], Error>) -> Void
    ) {
        var components = URLComponents(string: "https://musicbrainz.org/ws/2/recording/")
        components?.queryItems = [
            URLQueryItem(name: "query", value: musicBrainzQuery(for: term)),
            URLQueryItem(name: "fmt", value: "json"),
            URLQueryItem(name: "limit", value: "25")
        ]

        guard let url = components?.url else {
            completion(.failure(MusicBrainzSearchError.invalidURL))
            return
        }

        var request = URLRequest(url: url)
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue(
            "NANOS/1.0 (https://github.com/jcallow7-max/Nanos)",
            forHTTPHeaderField: "User-Agent"
        )

        session.dataTask(with: request) { data, response, error in
            if let error {
                completion(.failure(error))
                return
            }

            guard let httpResponse = response as? HTTPURLResponse,
                  (200...299).contains(httpResponse.statusCode),
                  let data else {
                completion(.failure(MusicBrainzSearchError.badResponse))
                return
            }

            do {
                let response = try JSONDecoder().decode(MusicBrainzSearchResponse.self, from: data)
                let songs = response.recordings.map { self.makeRemoteSong(from: $0) }
                completion(.success(songs))
            } catch {
                completion(.failure(error))
            }
        }.resume()
    }

    private func musicBrainzQuery(for term: String) -> String {
        let ignoredWords: Set<String> = [
            "audio", "download", "lyrics", "mp3", "official", "video", "youtube"
        ]
        let tokens = term
            .lowercased()
            .components(separatedBy: CharacterSet.alphanumerics.inverted)
            .filter { !$0.isEmpty && !ignoredWords.contains($0) }
            .prefix(8)

        guard !tokens.isEmpty else { return term }
        let strictMatch = tokens.map { token in
            "(recording:\(token) OR artist:\(token) OR release:\(token))"
        }.joined(separator: " AND ")

        guard tokens.count > 1,
              let firstToken = tokens.first,
              let lastToken = tokens.last else {
            return strictMatch
        }

        // Filenames are commonly "Artist - Title" or "Title - Artist". The
        // broader artist clauses keep underground artist results visible even
        // when the exact recording has not been entered into MusicBrainz.
        return "(\(strictMatch)) OR artist:\(firstToken) OR artist:\(lastToken)"
    }

    private func makeRemoteSong(from recording: MusicBrainzRecording) -> RemoteSong {
        let artistName = joinedArtistName(recording.artistCredit ?? [])
        let releases = recording.releases ?? []
        let release = releases.first(where: { $0.coverArtArchive?.front == true })
            ?? releases.first(where: { $0.status == "Official" })
            ?? releases.first
        let genre = recording.genres?
            .sorted { ($0.count ?? 0) > ($1.count ?? 0) }
            .first?.name
        let catalogURL = URL(string: "https://musicbrainz.org/recording/\(recording.id)")
        let artworkURL = release.flatMap {
            URL(string: "https://coverartarchive.org/release/\($0.id)/front-500")
        }

        return RemoteSong(
            trackName: recording.title,
            artistName: artistName,
            collectionName: release?.title,
            primaryGenreName: genre,
            trackViewUrl: catalogURL,
            releaseDate: recording.firstReleaseDate ?? release?.date,
            source: .musicBrainz,
            catalogIdentifier: recording.id,
            directArtworkURL: artworkURL
        )
    }

    private func joinedArtistName(_ credits: [MusicBrainzNameCredit]) -> String {
        guard !credits.isEmpty else { return "Unknown Artist" }
        var result = ""
        for (index, credit) in credits.enumerated() {
            result += credit.displayName
            if let joinphrase = credit.joinphrase {
                result += joinphrase
            } else if index < credits.count - 1 {
                result += ", "
            }
        }
        return result
    }
}
