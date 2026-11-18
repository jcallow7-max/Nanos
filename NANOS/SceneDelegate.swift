import UIKit

// Builds the two UIKit navigation stacks used by the tab bar.
final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let windowScene = scene as? UIWindowScene else { return }

        let storyboard = UIStoryboard(name: "Main", bundle: nil)

        guard let mainMenu = storyboard.instantiateViewController(
            withIdentifier: "MainMenuViewController"
        ) as? MainMenuViewController,
        let library = storyboard.instantiateViewController(
            withIdentifier: "LocalTracksViewController"
        ) as? LocalTracksViewController else {
            fatalError("NANOS could not load its main Storyboard screens.")
        }

        let playerNavigation = UINavigationController(rootViewController: mainMenu)
        playerNavigation.tabBarItem = UITabBarItem(
            title: "Player",
            image: UIImage(systemName: "music.note.list"),
            selectedImage: UIImage(systemName: "music.note.list")
        )

        let libraryNavigation = UINavigationController(rootViewController: library)
        libraryNavigation.tabBarItem = UITabBarItem(
            title: "Library",
            image: UIImage(systemName: "music.note.house"),
            selectedImage: UIImage(systemName: "music.note.house.fill")
        )

        let tabBarController = UITabBarController()
        tabBarController.viewControllers = [playerNavigation, libraryNavigation]
        tabBarController.selectedIndex = 0

        let window = UIWindow(windowScene: windowScene)
        window.backgroundColor = .systemBackground
        window.rootViewController = tabBarController
        window.makeKeyAndVisible()
        self.window = window
    }
}
