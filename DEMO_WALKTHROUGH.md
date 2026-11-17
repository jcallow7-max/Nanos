# NANOS 4-Minute Presentation Guide

You do not need to memorize every line. Remember the app as four parts:

**Storyboard interface → local library → audio player → catalog matching**

## The 4-Minute Order

### 0:00–0:35 — What the App Is

“My app is called NANOS. I make music and have demos and unreleased songs that are not on streaming, and they usually just sit in Files. NANOS gives those files a local music library with a click-wheel interface inspired by older music players.

The private library stays on the device. The app does not sign into Spotify or Apple Music, and it does not edit the actual audio.”

### 0:35–1:40 — Walk Through the Local App

1. Show the Player tab and rotate the wheel.
2. Open Songs and point out that the songs stay inside the nano display while the wheel remains visible.
3. Scroll to a song with the wheel and press the center button to play it.
4. Press MENU, open Playlists, and show how Add / Remove Songs uses the wheel and center button before opening the playlist queue.
5. Lock the phone for a few seconds and show the artwork and playback controls on the Lock Screen.
6. Unlock it, open Library, and swipe left for Edit / Favorite / Delete and right for Playlists.

Say:

“When I import a file, the app copies the audio into its Documents folder. I choose whether it is my original track or an existing released song. It creates a `Track` struct, and playlists store ordered Track IDs instead of copying the audio. Both custom arrays use `Codable` and `UserDefaults`, so the library and playlists come back when the app opens again. `AVAudioPlayer` handles the actual local playback.

The audio session uses the playback category and the app declares the audio background mode, so the song keeps playing when I lock the phone or switch apps. `MPNowPlayingInfoCenter` sends the metadata and artwork to iOS, and `MPRemoteCommandCenter` sends Lock Screen controls back to NANOS.”

### 1:40–2:20 — Show the Required API

1. Import a file, choose Existing Released Song, and search for it.
2. Open one result and show the confirmation screen.
3. Tap Link Song Information and show the updated Library row.

Say:

“Catalog Match uses `URLSession` to search both the iTunes Search API and MusicBrainz. MusicBrainz improves coverage for underground artists, and Cover Art Archive supplies artwork when it is available. The networking function takes an escaping completion closure. `JSONDecoder` turns both responses into Swift models, then `CatalogSearchService` removes duplicates and ranks the combined results. Selecting one passes the `RemoteSong` into a separate confirmation controller.

When I confirm it, the official title, artist, album, genre, and artwork are copied onto my local Track. The audio still comes from the file I imported. There is no Apple Music login and no streaming.”

### 2:20–3:20 — Explain the Code Structure

“The app uses Swift and UIKit with no SwiftUI. `Main.storyboard` contains the main screens and their Auto Layout constraints. `SceneDelegate` creates the Player and Library tab/navigation structure.

`MainMenuViewController` runs the click-wheel menu. `ClickWheelView` uses a pan gesture and `atan2` to measure the angle of the finger around the center. After enough clockwise or counterclockwise movement, it sends one menu step.

`MusicLibrary` owns local importing, Track persistence, Playlist persistence, and playlist membership. `MainMenuViewController` uses one table inside the nano display for the main menu, Songs, Playlists, and playlist songs. `AudioPlayer` wraps `AVAudioPlayer` and also handles the audio session, Lock Screen metadata, and remote commands. `ITunesService` and `MusicBrainzService` own the URLSession requests. `CatalogSearchService` combines their results. I also made a custom `MusicSearching` protocol so the networking code stays separate from the view controller.”

### 3:20–4:00 — Hardest Part and Improvements

“The hardest part was making the wheel actually work instead of just looking like a wheel. A normal button only handles taps, so I had to track circular movement, handle the angle wrapping from positive pi to negative pi, and turn the movement into stable steps.

If I had more time, I would add shuffle and repeat. Since the app is also meant for personal demos, I would add optional playback-speed and pitch controls so somebody could audition a song faster, slower, higher, or lower without modifying the original file. I would also add manual playlist reordering and move artwork into separate files if the library became large.”

## What Every Important File Does

### `Main.storyboard`

The UIKit Interface Builder file. The main views use Auto Layout constraints and contain the labels, buttons, image views, search bar, text fields, and table views.

### `AppDelegate.swift` and `SceneDelegate.swift`

These handle the current iOS scene lifecycle. `Info.plist` explicitly registers `SceneDelegate`. The scene delegate creates the tab/navigation structure, loads the two main screens from `Main.storyboard`, and puts the result in the app window.

### `MainMenuViewController.swift`

Connects the wheel to the main menu, all songs, playlists, playlist songs, and embedded player. It swaps only the nano's upper display, so browsing and playback never remove the wheel from the screen.

### `ClickWheelView.swift`

Creates the wheel buttons and circular pan gesture. The gesture calculates finger angle with `atan2`. When the accumulated angle crosses a limit, the view calls its closure with `1` or `-1`.

### `Track.swift`

Defines both custom models. `Track` stores the local song information. `Playlist` stores a name and an ordered array of Track IDs, so one audio file can appear in several playlists without being duplicated. Both conform to `Codable`.

### `MusicLibrary.swift`

Copies imported files into the NANOS audio folder. It encodes `[Track]` and `[Playlist]` into `Data` with `JSONEncoder` and stores both in `UserDefaults`. It also creates, renames, deletes, and changes playlist membership.

### `LocalTracksViewController.swift`

Shows the saved local songs in a `UITableView`. Selecting a row passes that `Track` back to `MainMenuViewController`, switches to Player, starts playback, and keeps the wheel visible. Left-swipe actions handle editing, favorites, and deletion. The right-swipe action adds or removes a song from playlists.

### `AudioPlayer.swift`

Wraps `AVAudioPlayer`. It handles play, pause, seek, volume, previous, next, and a timer that updates the interface. It configures the playback audio session, publishes song metadata and artwork through `MPNowPlayingInfoCenter`, handles `MPRemoteCommandCenter` controls, responds to interruptions, and pauses after headphones are disconnected.

### `TrackEditorViewController.swift`

Uses UIKit text fields to edit the displayed song metadata and `PHPickerViewController` to select cover artwork. Its lookup button can start Catalog Match for the current local Track.

### `TrackSetupCoordinator.swift`

Handles the Original Track / Existing Released Song choice after import and passes the imported Track into the correct setup flow.

### `ITunesService.swift`, `MusicBrainzService.swift`, and `CatalogSearchService.swift`

Contains:

- The `MusicSearching` custom protocol.
- Codable response models for both catalogs.
- The two `URLSession` requests.
- The `@escaping` result closure.
- HTTP response typecasting and JSON decoding.
- MusicBrainz rate limiting, result deduplication, and local relevance ranking.

### `DiscoverViewController.swift` / Catalog Match

Takes search input for the current local Track, calls the service, handles success or failure, and displays possible matches in a table view.

### `RemoteSongDetailViewController.swift`

Receives the selected `RemoteSong`, displays its public metadata and artwork, then passes an updated local `Track` back through a closure.

### `AppEnvironment.swift`

Keeps one shared instance of the library, player, and search service so different screens use the same app state.

## Fast Answers for Questions

### Did you use SwiftUI?

“No. The entire app is Swift with UIKit and Main.storyboard.”

### What API did you use?

“I use the public iTunes Search API and MusicBrainz, plus Cover Art Archive for MusicBrainz covers. I call them with URLSession and decode the JSON with Codable. They only provide public metadata and do not connect to a streaming account.”

### Where is the escaping closure?

“In the `MusicSearching` protocol and both catalog services. The completion closure escapes because URLSession finishes later, after the search function has returned.”

### What custom protocol did you make?

“`MusicSearching`. Both source services and the combined service conform to it. That keeps the view controller dependent on a behavior instead of one exact networking class.”

### How are you using Codable?

“I decode the API response into `RemoteSong` structs, and I encode my custom `[Track]` library into Data for UserDefaults.”

### How does persistence work?

“The audio file is copied into Documents. The Track and Playlist arrays are encoded with JSONEncoder and stored as Data in UserDefaults. JSONDecoder restores both when `MusicLibrary` is created.”

### Where do you pass data?

“The Library passes a Track to the embedded player. Catalog Match passes a RemoteSong to the confirmation screen, and the confirmed metadata comes back as an updated local Track.”

### Where do you use typecasting?

“I cast the URL response to `HTTPURLResponse` before checking its status code. The photo picker also casts the loaded object to `UIImage`.”

### How does the API fit a local player?

“It only identifies an existing song file and fills in its public metadata and artwork. The imported file stays local and remains the audio source.”

### Is it connected to Spotify or Apple Music?

“No account connection and no streaming library connection. Catalog Match only reads public metadata and applies it to my local file.”

### How does it keep playing when the phone is locked?

“`AVAudioSession` uses the playback category and `Info.plist` declares the audio background mode. The audio is still the local file played by `AVAudioPlayer`.”

### How do the Lock Screen controls work?

“`MPNowPlayingInfoCenter` gives iOS the title, artist, artwork, time, and duration. `MPRemoteCommandCenter` receives play, pause, seek, previous, and next commands and sends them to my shared `AudioPlayer`.”

### What was the hardest part?

“The wheel. I had to convert circular finger movement into stable clockwise and counterclockwise menu steps.”

### What would you improve?

“Shuffle and repeat, non-destructive speed and pitch controls for previewing demos, manual playlist reordering, and better large-library storage.”

## Recording Checklist

Before recording, keep one short audio file ready in Files and make sure the simulator has internet access.

1. Launch NANOS and show the icon and first screen.
2. Rotate the wheel, open Songs inside the nano display, and play one with the center button.
3. Open Playlists and play a song from a saved playlist.
4. Pause, resume, show the progress, and change volume.
5. Lock the phone, show Lock Screen artwork and controls, then unlock it.
6. Import a file, choose Existing Released Song, search, and link a catalog match.
7. Swipe the Library song in both directions to show editing and playlist membership.
8. Change Appearance.
9. Close and reopen the app to show library and playlist persistence.

Do not spend too long typing or waiting for audio. Keep the entire presentation under four minutes.
