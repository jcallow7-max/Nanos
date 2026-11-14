import UIKit

final class DiscoverViewController: UIViewController {
    @IBOutlet private weak var searchBar: UISearchBar!
    @IBOutlet private weak var tableView: UITableView!
    @IBOutlet private weak var statusLabel: UILabel!
    @IBOutlet private weak var activityIndicator: UIActivityIndicatorView!

    private let searchService: MusicSearching = AppEnvironment.shared.searchService
    private var songs: [RemoteSong] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Discover"
        navigationController?.tabBarItem.image = UIImage(systemName: "magnifyingglass")
        searchBar.delegate = self
        tableView.dataSource = self
        tableView.delegate = self
        tableView.rowHeight = 64
        searchBar.text = "indie"
        performSearch(term: "indie")
    }

    private func performSearch(term: String) {
        let cleanedTerm = term.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanedTerm.isEmpty else {
            statusLabel.text = "Enter an artist or song."
            return
        }

        activityIndicator.startAnimating()
        statusLabel.text = "Searching…"
        searchService.search(term: cleanedTerm) { [weak self] result in
            DispatchQueue.main.async {
                guard let self else { return }
                self.activityIndicator.stopAnimating()
                switch result {
                case .success(let songs):
                    self.songs = songs
                    self.statusLabel.text = songs.isEmpty
                        ? "No songs found."
                        : "\(songs.count) public catalog results"
                    self.tableView.reloadData()
                case .failure(let error):
                    self.songs = []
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
        songs.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let identifier = "RemoteSongCell"
        let cell = tableView.dequeueReusableCell(withIdentifier: identifier)
            ?? UITableViewCell(style: .subtitle, reuseIdentifier: identifier)
        let song = songs[indexPath.row]
        var configuration = cell.defaultContentConfiguration()
        configuration.text = song.trackName
        configuration.secondaryText = song.artistName
        configuration.image = UIImage(systemName: "globe.americas.fill")
        configuration.imageProperties.tintColor = NanosTheme.saved.highlightColor
        cell.contentConfiguration = configuration
        cell.accessoryType = .disclosureIndicator
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let controller = storyboard?.instantiateViewController(withIdentifier: "RemoteSongDetailViewController")
        guard let detailController = controller as? RemoteSongDetailViewController else { return }
        detailController.song = songs[indexPath.row]
        navigationController?.pushViewController(detailController, animated: true)
    }
}
