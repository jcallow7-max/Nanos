# NANOS 4-Minute Presentation Guide

You do not need to memorize every line. Remember the app as four parts:

**Storyboard interface → local library → audio player → public API search**

## The 4-Minute Order

### 0:00–0:35 — What the App Is

“My app is called NANOS. I make music and have demos and unreleased songs that are not on streaming, and they usually just sit in Files. NANOS gives those files a local music library with a click-wheel interface inspired by older music players.

The private library stays on the device. The app does not sign into Spotify or Apple Music, and it does not edit the actual audio.”

### 0:35–1:40 — Walk Through the Local App

1. Show the Player tab and rotate the wheel.
2. Open Import Song and choose a short audio file.
3. Open Songs and select the imported song.
4. Show how the app returns to the nano and changes its upper display to Now Playing, then pause and resume.
5. Move the progress or volume slider.
6. Go back to Songs and swipe the row to show Edit, Favorite, and Delete.
7. Open Edit and show the title, artist, album, and cover options.
8. Change the player color under Appearance.

Say:

“When I import a file, the app copies the audio into its Documents folder. It creates a `Track` struct for the song and encodes the Track array with `Codable`. That encoded custom data is stored in `UserDefaults`, so the library can come back when the app opens again. `AVAudioPlayer` handles the real local playback.”

### 1:40–2:20 — Show the Required API

1. Tap the Discover tab.
2. Search for an artist or song.
3. Open one result and show the detail screen.

Say:

“The Discover tab satisfies the public API requirement. I use `URLSession` to call the public iTunes Search API. The networking function takes an escaping completion closure. `JSONDecoder` turns the response into `ITunesSearchResponse` and `RemoteSong` structs that conform to `Codable`. The results appear in a table view, and selecting one passes the `RemoteSong` into a separate detail controller.

This is only public metadata. It does not connect to the user's Apple Music account or put streaming songs into the private library.”

### 2:20–3:20 — Explain the Code Structure

“The app uses Swift and UIKit with no SwiftUI. `Main.storyboard` contains a tab bar controller, two navigation controllers, and the main screens with Auto Layout.

`MainMenuViewController` runs the click-wheel menu. `ClickWheelView` uses a pan gesture and `atan2` to measure the angle of the finger around the center. After enough clockwise or counterclockwise movement, it sends one menu step.

`MusicLibrary` owns local importing and persistence. `AudioPlayer` wraps `AVAudioPlayer`. `ITunesService` owns the URLSession request. I also made a custom `MusicSearching` protocol so the networking code is separate from the view controller and could be replaced for testing.”

### 3:20–4:00 — Hardest Part and Improvements

“The hardest part was making the wheel actually work instead of just looking like a wheel. A normal button only handles taps, so I had to track circular movement, handle the angle wrapping from positive pi to negative pi, and turn the movement into stable steps.

If I had more time, I would add custom playlists, shuffle and repeat, better background playback with lock-screen controls, and more automated tests. I would also separate the artwork storage from UserDefaults if the library became large.”

## What Every Important File Does

### `Main.storyboard`

The UIKit Interface Builder file. It starts with a `UITabBarController`, then gives Player and Discover their own `UINavigationController`. The main views use Auto Layout constraints and contain the labels, buttons, sliders, image views, search bar, and table views.

### `AppDelegate.swift` and `SceneDelegate.swift`

These handle the current iOS scene lifecycle. `Info.plist` explicitly registers `SceneDelegate`. The scene delegate creates the tab/navigation structure, loads the two main screens from `Main.storyboard`, and puts the result in the app window.

### `MainMenuViewController.swift`

Connects the wheel to the menu and embedded player. It swaps the nano's upper display between the menu and Now Playing so playback never removes the wheel from the screen.

### `ClickWheelView.swift`

Creates the wheel buttons and circular pan gesture. The gesture calculates finger angle with `atan2`. When the accumulated angle crosses a limit, the view calls its closure with `1` or `-1`.

### `Track.swift`

The custom local song struct. It stores the title, artist, album, local filename, optional artwork, duration, date, and favorite state. It conforms to `Codable` so it can be encoded and decoded.

### `MusicLibrary.swift`

Copies imported files into the NANOS audio folder. It encodes `[Track]` into `Data` with `JSONEncoder` and stores that data in `UserDefaults`. On launch it decodes the data back into `[Track]`.

### `LocalTracksViewController.swift`

Shows the saved local songs in a `UITableView`. Selecting a row passes that `Track` back to `MainMenuViewController`, starts playback, and returns to the embedded player display. Swipe actions handle editing, favorites, and deletion.

### `AudioPlayer.swift`

Wraps `AVAudioPlayer`. It handles play, pause, seek, volume, previous, next, and a timer that updates the interface.

### `TrackEditorViewController.swift`

Uses UIKit text fields to edit the displayed song metadata and `PHPickerViewController` to select cover artwork.

### `ITunesService.swift`

Contains:

- The `MusicSearching` custom protocol.
- The `RemoteSong` and `ITunesSearchResponse` Codable structs.
- The `URLSession` request.
- The `@escaping` result closure.
- HTTP response typecasting and JSON decoding.

### `DiscoverViewController.swift`

Takes search input, calls the service, handles success or failure, and displays API results in a table view.

### `RemoteSongDetailViewController.swift`

Receives the selected `RemoteSong` and displays its public title, artist, album, and genre. This is the second clear example of passing data between view controllers.

### `AppEnvironment.swift`

Keeps one shared instance of the library, player, and search service so different screens use the same app state.

## Fast Answers for Questions

### Did you use SwiftUI?

“No. The entire app is Swift with UIKit and Main.storyboard.”

### What API did you use?

“The public iTunes Search API. I call it with URLSession and decode the JSON with Codable. It is only public metadata and does not connect to an Apple Music account.”

### Where is the escaping closure?

“In the `MusicSearching` protocol and `ITunesService.search`. The completion closure escapes because URLSession finishes later, after the search function has returned.”

### What custom protocol did you make?

“`MusicSearching`. `ITunesService` conforms to it. That keeps the view controller dependent on a behavior instead of one exact networking class.”

### How are you using Codable?

“I decode the API response into `RemoteSong` structs, and I encode my custom `[Track]` library into Data for UserDefaults.”

### How does persistence work?

“The audio file is copied into Documents. The Track array is encoded with JSONEncoder and stored as Data in UserDefaults. JSONDecoder restores it when `MusicLibrary` is created.”

### Where do you pass data?

“The Songs screen passes a Track back to the embedded player display. The Discover screen passes a RemoteSong API result to Song Details.”

### Where do you use typecasting?

“I cast the URL response to `HTTPURLResponse` before checking its status code. The photo picker also casts the loaded object to `UIImage`.”

### Why is there a Discover tab if NANOS is local?

“The final class rubric requires a public API. I kept the private player local and made the API a separate metadata lookup tab so it does not change the main purpose of the app.”

### Is it connected to Spotify or Apple Music?

“No account connection and no streaming library connection. The API tab only reads public catalog metadata.”

### What was the hardest part?

“The wheel. I had to convert circular finger movement into stable clockwise and counterclockwise menu steps.”

### What would you improve?

“Playlists, shuffle and repeat, lock-screen controls, better large-library storage, and automated tests.”

## Recording Checklist

Before recording, import one or two short audio files and make sure Discover has internet access.

1. Launch NANOS and show the icon and first screen.
2. Rotate the wheel and open Songs.
3. Import a file.
4. Select it and show Now Playing.
5. Pause, resume, seek, and change volume.
6. Swipe the song to show the library actions.
7. Change Appearance.
8. Open Discover, search, and open a detail.
9. Close and reopen the app to show persistence.

Do not spend too long typing or waiting for audio. Keep the entire presentation under four minutes.
