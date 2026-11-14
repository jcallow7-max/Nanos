# NANOS

Submitted by: **Jackson S. Calloway**

## What NANOS Is

NANOS is a local music player for demos, unreleased songs, beats, and any other audio files that are already on your phone. I wanted it to feel like an old click-wheel player instead of a normal file manager. On the main screen, the top half is the display and the bottom half is the wheel. The phone itself is the player.

The main library is local. NANOS does not sign into Apple Music or Spotify, upload private music, record audio, trim songs, or edit the actual sound. It only lets the user import a file, play it, and change the title, artist, album, or artwork shown inside the app.

The Discover tab uses the public iTunes Search API because this capstone requires a public API. It only looks up public song metadata. It does **not** connect to the user's Apple Music account and it does not add those results to the private NANOS library.

## Why I Made It

I make music and end up with demos that are not on streaming. Those files usually sit in random folders with no cover or organization. NANOS gives them one place to live and makes listening to them feel more like using a real music player than opening a file in Files.

## App Evaluation

- **Category:** Music / Entertainment
- **Mobile:** Uses the touchscreen click wheel, haptics, Files picker, photo picker, and local iPhone storage.
- **Story:** Demos and unreleased songs deserve something better than a random folder.
- **Market:** Musicians, producers, people with unreleased music, or anybody who likes older music players.
- **Habit:** I could open it whenever I want to check a demo or listen to something that is not on streaming.
- **Scope:** Local importing and playback are the core. The API tab is a small metadata lookup feature added for the course requirement.

## Main User Stories

### Implemented in the Project

- [x] User can open NANOS to a UIKit click-wheel interface.
- [x] User can rotate the virtual wheel to move the highlighted menu row.
- [x] User can press the center button to select a menu item.
- [x] User can import an audio file with the iOS Files picker.
- [x] NANOS copies the imported audio into its Documents folder.
- [x] User can see imported songs in a table view.
- [x] User can select a song and return to the embedded Now Playing display without losing the click wheel.
- [x] User can play, pause, seek, change volume, and move to the previous or next local song.
- [x] User can edit the displayed title, artist, album, and cover image.
- [x] User can favorite or delete a local song with swipe actions.
- [x] User can change the NANOS color.
- [x] The custom `Track` array is encoded with `Codable` and stored in `UserDefaults`.
- [x] The selected appearance is also stored in `UserDefaults`.
- [x] User can open the Discover tab and search public song metadata.
- [x] Discover uses `URLSession`, an escaping completion closure, and `Codable` JSON models.
- [x] User can select an API result and pass it to a separate detail controller.
- [x] The interface is built with UIKit, `Main.storyboard`, and Auto Layout.
- [x] The app includes both navigation controllers and a tab bar controller.
- [x] The project contains no SwiftUI.

### Final Checks That Must Be Done on a Mac

- [ ] Build the final project in Xcode with Command-B.
- [ ] Run it in an iPhone simulator and confirm the first screen appears.
- [ ] Import and play at least one real MP3 or M4A file.
- [ ] Close and relaunch the app to confirm the local library returns.
- [ ] Search in Discover and open a result.
- [ ] Fix anything found during the final simulator test.
- [ ] Record the final walkthrough video.

## Screens

### Player Tab / Main Menu

The main menu has Songs, Now Playing, Import Song, Appearance, and About. The wheel moves through the menu and the center button opens the selected item.

### Songs

Shows the local imported library in a `UITableView`. Selecting a row passes that `Track` back to the main player and changes its upper display to Now Playing. Swiping a row gives the user Edit, Favorite, and Delete actions.

### Now Playing

Now Playing is a state inside the nano's upper display, not a separate full-screen page. It shows the cover, title, artist, album, progress, time, and volume while the click wheel stays visible. The wheel controls play/pause, previous, next, and volume. `MENU` returns the display to the menu.

### Edit Song

Lets the user change only the information NANOS displays. It uses text fields and `PHPickerViewController` for a cover image. The original audio file is not modified.

### Discover Tab

Searches the public iTunes Search API with `URLSession`. The results are decoded into Swift structs and displayed in a second table view.

### Song Details

Receives the selected `RemoteSong` from Discover and shows its title, artist, album, and genre.

## Navigation

The storyboard starts with a `UITabBarController`.

- **Player tab** — `UINavigationController`
  - Main Menu / embedded Now Playing display
  - Songs
  - Edit Song (modal navigation controller)
- **Discover tab** — `UINavigationController`
  - Search Results
  - Song Details

This setup satisfies the course requirement while keeping the click wheel as the main visual idea of NANOS.

## Final Capstone Requirement Map

| Requirement | Where it is shown |
| --- | --- |
| Swift classes | View controllers, `MusicLibrary`, `AudioPlayer`, `ITunesService` |
| Swift structs | `Track`, `RemoteSong`, `ITunesSearchResponse`, `MainMenuItem` |
| Swift enums | `NanosTheme`, `MainMenuAction`, `MusicSearchError`, `LibraryError` |
| Functions and optionals | Used throughout the controllers, library, player, and API service |
| Typecasting | HTTP response cast in `ITunesService`; image cast in the artwork picker |
| Closure | Wheel callbacks, alert actions, playback updates, and API completion |
| Escaping closure | `MusicSearching.search(term:completion:)` |
| Custom protocol | `MusicSearching`, separate from the table view protocols |
| UIKit | Every screen and control |
| Interface Builder | All main app scenes are in `Main.storyboard` |
| Auto Layout | Storyboard constraints position every main scene |
| UILabel / UIButton | Main menu, Now Playing, Discover, and detail screens |
| UITableView | Local Songs, main menu, and Discover results |
| UINavigationController | Both tabs contain a navigation controller |
| UITabBarController | Root controller with Player and Discover tabs |
| URLSession API | Public iTunes Search API in `ITunesService.swift` |
| Codable JSON | `ITunesSearchResponse` and `RemoteSong` decode API JSON |
| Display API data | Discover results and Song Details |
| Data passing | `Track` from Songs back to the embedded player; `RemoteSong` to Song Details |
| UserDefaults persistence | Encoded `[Track]` library and saved appearance |
| No SwiftUI | No SwiftUI files or imports exist in the project |

## How the Code Is Split Up

- `Info.plist`, `AppDelegate.swift`, and `SceneDelegate.swift` handle the iOS app and scene lifecycle. `SceneDelegate` creates the tab/navigation structure and loads the two main screens from `Main.storyboard`.
- `Main.storyboard` contains the tab bar, both navigation controllers, and the main screens with Auto Layout constraints.
- `MainMenuViewController.swift` connects the click wheel to the menu and swaps the nano display between the menu and embedded Now Playing.
- `ClickWheelView.swift` turns circular finger movement into clockwise or counterclockwise steps and handles its buttons.
- `LocalTracksViewController.swift` displays the saved local library and passes a selected `Track` back to the main player display.
- `TrackEditorViewController.swift` edits the displayed metadata and cover image.
- `Track.swift` defines the custom local song model and conforms to `Codable`.
- `MusicLibrary.swift` copies audio files, encodes the `Track` array, and stores it in `UserDefaults`.
- `AudioPlayer.swift` wraps `AVAudioPlayer` and handles playback, progress, seeking, volume, previous, and next.
- `ITunesService.swift` defines the custom networking protocol, API models, `URLSession` request, escaping closure, and JSON decoding.
- `DiscoverViewController.swift` searches and displays API results.
- `RemoteSongDetailViewController.swift` receives and displays one selected API result.
- `AppEnvironment.swift` keeps one shared library, player, and search service.
- `NanosTheme.swift` defines the color choices as an enum.

## Frameworks and APIs

- **UIKit:** Storyboard scenes, view controllers, labels, buttons, tables, tab bar, navigation, alerts, sliders, and Auto Layout.
- **URLSession:** Makes the public catalog request.
- **iTunes Search API:** Returns public song metadata as JSON. No key or user account is needed.
- **Codable / JSONEncoder / JSONDecoder:** Decodes API JSON and encodes the custom local `Track` data.
- **UserDefaults:** Stores the encoded `[Track]` data and selected theme.
- **AVFoundation / AVAudioPlayer:** Plays imported local audio and reads duration.
- **UIDocumentPickerViewController:** Lets the user choose an audio file from Files.
- **FileManager:** Creates the NANOS audio folder and copies or deletes local audio.
- **PhotosUI / PHPickerViewController:** Lets the user choose cover artwork.
- **UIPanGestureRecognizer:** Reads circular finger movement on the wheel.
- **UISelectionFeedbackGenerator:** Adds a small haptic step while rotating the wheel.

## Data Stored by NANOS

The actual audio files live in the app's Documents folder. The custom `[Track]` array is encoded to `Data` and saved in `UserDefaults`, which is the persistence method required for this capstone.

| `Track` property | Type | Purpose |
| --- | --- | --- |
| `id` | `UUID` | Unique song ID |
| `title` | `String` | Display title |
| `artist` | `String` | Display artist |
| `album` | `String` | Display album |
| `audioFileName` | `String` | Name of the copied audio file |
| `artworkData` | `Data?` | Optional cover image |
| `duration` | `Double` | Song length |
| `dateAdded` | `Date` | Import date |
| `isFavorite` | `Bool` | Favorite state |

## Wireframes

The Figma work covers the original click-wheel menus, local music lists, playback, importing, editing, appearance, and empty states.

![NANOS wireframes](wireframes/NANOS_Wireframes.png)

[Open the NANOS Figma file](https://www.figma.com/design/QN8o3vfTcL8NwbtO96TbFs/Untitled?node-id=0-1&p=f&t=Q44QyHb3ywjYFNi2-0)

## Sprint Progress

### Unit 8 — Planning and First Interface

- [x] Chose the NANOS idea and scope.
- [x] Finished `brainstorming.md` and the first product spec.
- [x] Made the Figma wireframes.
- [x] Built the first click-wheel interface and color choices.
- [x] Added the first build video.

The first version proved that the wheel idea could work, but it still used placeholder songs and did not cover the final class rubric.

### Unit 9 / Final Build — Course Requirements and Real Features

- [x] Rebuilt the main project with Swift, UIKit, and Storyboards.
- [x] Added the root tab bar and navigation controllers.
- [x] Added the real local `Track` model and Files import.
- [x] Added `Codable` custom-data persistence in `UserDefaults`.
- [x] Added local playback and a real Now Playing screen.
- [x] Added metadata and artwork editing.
- [x] Added the public API, `URLSession`, escaping closure, and JSON decoding.
- [x] Added API result and detail screens with data passing.
- [x] Added an app icon.
- [ ] Run the final Xcode build and simulator test.
- [ ] Record and add the final video.

## Build Videos

### Final / Unit 9 Video

**Add the new final video link here after the simulator test and recording. Keep the older video below it.**

### Unit 8 Video

[Watch the original Unit 8 build video on Google Drive](https://drive.google.com/file/d/1zc4b_Ftd0xQJTPOhs5NxzxqbXBjzEl8M/view?usp=sharing)

The Unit 8 video is being kept to show the earlier milestone, as required.

## Run the Project

1. Open `NANOS.xcodeproj` in Xcode.
2. Select an iPhone simulator.
3. Press Command-B to build.
4. Press Run.
5. Use the Player tab for local files and the Discover tab for the required API feature.

## Current Status

The final rubric features are implemented in the source project. The remaining work is the Mac-only verification step: build it in Xcode, run the complete checklist, fix any issue Xcode reports, and record the final video.
