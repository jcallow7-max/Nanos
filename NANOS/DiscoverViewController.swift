import UIKit

// Searches metadata for an existing song without replacing its local audio.
final class DiscoverViewController: UIViewController {
    @IBOutlet private weak var searchBar: UISearchBar!
    @IBOutlet private weak var tableView: UITableView!
    @IBOutlet private weak var statusLabel: UILabel!
    @IBOutlet private weak var activityIndicator: UIActivityIndicatorView!

    private let searchService: MusicSearching = AppEnvironment.shared.searchService
    private var catalogResults: [RemoteSong] = []
    private var latestSearchID = UUID()

    var trackToLink: Track?
    var onLinkComplete: ((Track) -> Void)?

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Catalog Match"
        searchBar.delegate = self
        tableView.dataSource = self
        tableView.delegate = self
        tableView.rowHeight = 64
        searchBar.placeholder = "Search song or artist"
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .cancel,
            target: self,
            action: #selector(cancel)
        )

        let initialTerm = suggestedSearchTerm
        searchBar.text = initialTerm
        statusLabel.text = "Search for the official song information."
        if !initialTerm.isEmpty {
            performSearch(term: initialTerm)
        }
    }

    private var suggestedSearchTerm: String {
        guard let trackToLink else { return "" }
        return trackToLink.title
            .replacingOccurrences(of: "_", with: " ")
            .replacingOccurrences(of: "-", with: " ")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    @objc private func cancel() {
        dismiss(animated: true)
    }

    private func performSearch(term: String) {
        let cleanedTerm = term.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanedTerm.isEmpty else {
            statusLabel.text = "Enter an artist or song."
            return
        }

        activityIndicator.startAnimating()
        statusLabel.text = "Searching…"
        let searchID = UUID()
        latestSearchID = searchID
        searchService.search(term: cleanedTerm) { [weak self] result in
            DispatchQueue.main.async {
                // Ignore an older response if the user searched again quickly.
                guard let self, self.latestSearchID == searchID else { return }
                self.activityIndicator.stopAnimating()
                switch result {
                case .success(let songs):
                    self.catalogResults = songs
                    if songs.isEmpty {
                        self.statusLabel.text = "No songs found. Try a shorter search."
                    } else {
                        let iTunesCount = songs.filter { $0.catalogSource == .iTunes }.count
                        let musicBrainzCount = songs.filter { $0.catalogSource == .musicBrainz }.count
                        self.statusLabel.text = "\(songs.count) results • \(iTunesCount) iTunes • \(musicBrainzCount) MusicBrainz"
                    }
                    self.tableView.reloadData()
                case .failure(let error):
                    self.catalogResults = []
                    self.tableView.reloadData()
                    self.statusLabel.text = "Search failed: \(error.localizedDescription)"
                }
            }
        }
    }
}

extension DiscoverViewController: UISearchBarDelegate {
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        searchBar.resignFirstResponder()
        performSearch(term: searchBar.text ?? "")
    }
}

extension DiscoverViewController: UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        catalogResults.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let identifier = "RemoteSongCell"
        let cell = tableView.dequeueReusableCell(withIdentifier: identifier)
            ?? UITableViewCell(style: .subtitle, reuseIdentifier: identifier)
        let song = catalogResults[indexPath.row]
        var configuration = cell.defaultContentConfiguration()
        configuration.text = song.trackName
        let album = song.collectionName.map { " • \($0)" } ?? ""
        configuration.secondaryText = "\(song.artistName)\(album) • \(song.catalogSource.displayName)"
        configuration.image = UIImage(
            systemName: song.catalogSource == .musicBrainz
                ? "waveform.badge.magnifyingglass"
                : "music.note"
        )
        configuration.imageProperties.tintColor = NanosTheme.saved.highlightColor
        cell.contentConfiguration = configuration
        cell.accessoryType = .disclosureIndicator
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let controller = storyboard?.instantiateViewController(withIdentifier: "RemoteSongDetailViewController")
        guard let detailController = controller as? RemoteSongDetailViewController else { return }
        detailController.song = catalogResults[indexPath.row]
        detailController.trackToLink = trackToLink
        detailController.onLinkComplete = onLinkComplete
        navigationController?.pushViewController(detailController, animated: true)
    }
}
