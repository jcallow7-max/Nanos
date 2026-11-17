import UIKit

/// Keeps the post-import choice consistent whether a song is added from
/// the click-wheel screen or from the Library tab.
enum TrackSetupCoordinator {
    private static let environment = AppEnvironment.shared

    static func presentChoice(for track: Track, from presenter: UIViewController) {
        let alert = UIAlertController(
            title: "Song Imported",
            message: "Is this your original track, or an existing released song?",
            preferredStyle: .alert
        )

        alert.addAction(UIAlertAction(title: TrackKind.original.displayName, style: .default) { _ in
            var originalTrack = track
            originalTrack.kind = .original
            originalTrack.catalogTrackID = nil
            originalTrack.catalogIdentifier = nil
            originalTrack.catalogSource = nil
            originalTrack.catalogURL = nil
            environment.library.update(originalTrack)
            presentEditor(for: originalTrack, from: presenter)
        })

        alert.addAction(UIAlertAction(title: TrackKind.existing.displayName, style: .default) { _ in
            var existingTrack = track
            existingTrack.kind = .existing
            environment.library.update(existingTrack)
            presentCatalogMatch(for: existingTrack, from: presenter)
        })

        alert.addAction(UIAlertAction(title: "Decide Later", style: .cancel))
        presenter.present(alert, animated: true)
    }

    static func presentEditor(for track: Track, from presenter: UIViewController) {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        guard let editor = storyboard.instantiateViewController(
            withIdentifier: "TrackEditorViewController"
        ) as? TrackEditorViewController else { return }

        editor.track = track
        editor.onSave = { updatedTrack in
            environment.library.update(updatedTrack)
            environment.player.refreshTrack(
                updatedTrack,
                queue: environment.library.tracks
            )
            presenter.tabBarController?.selectedIndex = 1
        }
        presenter.present(UINavigationController(rootViewController: editor), animated: true)
    }

    static func presentCatalogMatch(
        for track: Track,
        from presenter: UIViewController,
        onLinked: ((Track) -> Void)? = nil
    ) {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        guard let catalog = storyboard.instantiateViewController(
            withIdentifier: "DiscoverViewController"
        ) as? DiscoverViewController else { return }

        catalog.trackToLink = track
        catalog.onLinkComplete = { linkedTrack in
            if let onLinked {
                onLinked(linkedTrack)
            } else {
                environment.library.update(linkedTrack)
                environment.player.refreshTrack(
                    linkedTrack,
                    queue: environment.library.tracks
                )
                presenter.tabBarController?.selectedIndex = 1
            }
        }
        presenter.present(UINavigationController(rootViewController: catalog), animated: true)
    }
}
