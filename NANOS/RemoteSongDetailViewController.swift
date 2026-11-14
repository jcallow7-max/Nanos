import UIKit

final class RemoteSongDetailViewController: UIViewController {
    @IBOutlet private weak var artworkImageView: UIImageView!
    @IBOutlet private weak var titleLabel: UILabel!
    @IBOutlet private weak var artistLabel: UILabel!
    @IBOutlet private weak var albumLabel: UILabel!
    @IBOutlet private weak var genreLabel: UILabel!
    @IBOutlet private weak var sourceLabel: UILabel!

    var song: RemoteSong?

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Song Details"
        artworkImageView.layer.cornerRadius = 14
        artworkImageView.clipsToBounds = true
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
        sourceLabel.text = "Metadata from the public iTunes Search API. This does not connect to your Apple Music account."
        artworkImageView.image = UIImage(systemName: "globe.americas.fill")
        artworkImageView.contentMode = .scaleAspectFit
        artworkImageView.tintColor = .white
        artworkImageView.backgroundColor = NanosTheme.saved.bodyColor
    }
}
