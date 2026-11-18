import UIKit

// Applies selected catalog metadata while keeping the imported audio file.
final class RemoteSongDetailViewController: UIViewController {
    @IBOutlet private weak var artworkImageView: UIImageView!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var artistLabel: UILabel!
    @IBOutlet private weak var albumLabel: UILabel!
    @IBOutlet private weak var genreLabel: UILabel!
    @IBOutlet private weak var linkButton: UIButton!
    @IBOutlet private weak var sourceLabel: UILabel!

    var song: RemoteSong?
    var trackToLink: Track?
    var onLinkComplete: ((Track) -> Void)?

    private var previewArtworkData: Data?

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Song Details"
        artworkImageView.layer.cornerRadius = 14
        artworkImageView.clipsToBounds = true
        linkButton.layer.cornerRadius = 10
        linkButton.backgroundColor = NanosTheme.saved.highlightColor
        linkButton.tintColor = .white
        linkButton.addTarget(self, action: #selector(linkSongInformation), for: .touchUpInside)
        configureInterface()
    }

    private func configureInterface() {
        guard let song else {
            titleLabel.text = "No song selected"
            return
        }

        titleLabel.text = song.trackName
        artistLabel.text = song.artistName
        albumLabel.text = "Album: \(song.collectionName ?? "Unknown")"
        genreLabel.text = "Genre: \(song.primaryGenreName ?? "Unknown")"
        switch song.catalogSource {
        case .iTunes:
            sourceLabel.text = "Metadata and artwork are provided by the iTunes Search API. Your local file remains the audio source."
        case .musicBrainz:
            sourceLabel.text = "Metadata is provided by MusicBrainz and available artwork comes from Cover Art Archive. Your local file remains the audio source."
        }
        artworkImageView.image = UIImage(systemName: "globe.americas.fill")
        artworkImageView.contentMode = .scaleAspectFit
        artworkImageView.tintColor = .white
        artworkImageView.backgroundColor = NanosTheme.saved.bodyColor
        loadArtworkPreview()
    }

    private func loadArtworkPreview() {
        guard let url = song?.largeArtworkURL else { return }
        URLSession.shared.dataTask(with: url) { [weak self] data, _, _ in
            guard let data, UIImage(data: data) != nil else { return }
            DispatchQueue.main.async {
                self?.previewArtworkData = data
                self?.artworkImageView.image = UIImage(data: data)
                self?.artworkImageView.contentMode = .scaleAspectFill
                self?.artworkImageView.backgroundColor = .clear
            }
        }.resume()
    }

    @objc private func linkSongInformation() {
        guard let song, var updatedTrack = trackToLink else { return }

        linkButton.isEnabled = false
        linkButton.setTitle("Linking…", for: .normal)
        updatedTrack.kind = .existing
        updatedTrack.title = song.trackName
        updatedTrack.artist = song.artistName
        updatedTrack.album = song.collectionName ?? "Unknown Album"
        updatedTrack.genre = song.primaryGenreName ?? "Unknown Genre"
        updatedTrack.catalogTrackID = song.trackId
        updatedTrack.catalogIdentifier = song.resolvedCatalogIdentifier
        updatedTrack.catalogSource = song.catalogSource.rawValue
        updatedTrack.catalogURL = song.trackViewUrl

        if let previewArtworkData {
            updatedTrack.artworkData = previewArtworkData
            finishLinking(updatedTrack)
            return
        }

        guard let artworkURL = song.largeArtworkURL else {
            finishLinking(updatedTrack)
            return
        }

        URLSession.shared.dataTask(with: artworkURL) { [weak self] data, _, _ in
            if let data, UIImage(data: data) != nil {
                updatedTrack.artworkData = data
            }
            DispatchQueue.main.async {
                self?.finishLinking(updatedTrack)
            }
        }.resume()
    }

    private func finishLinking(_ track: Track) {
        onLinkComplete?(track)
        navigationController?.dismiss(animated: true)
    }
}
