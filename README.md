# NANOS

Submitted by: **Jackson S. Calloway**

## What NANOS Is

NANOS is a local music player for demos, unreleased songs, beats, and any other audio files that are already on your phone. I wanted it to feel like an old click-wheel player instead of a normal file manager. On the main screen, the top half is the display and the bottom half is the wheel. The phone itself is the player.

The main library is local. NANOS does not sign into Apple Music or Spotify, upload private music, record audio, trim songs, or edit the actual sound. It only lets the user import a file, play it, and change the title, artist, album, genre, or artwork shown inside the app.

After a file is imported, the user chooses **Original Track** or **Existing Released Song**. Original tracks are filled out by the user. For an existing song, NANOS searches both the public iTunes Search API and MusicBrainz so underground artists have a better chance of appearing. It can link the title, artist, album, genre, and available cover to the local file. The local file is still what plays. NANOS never streams or downloads the catalog result.

## Why I Made It

I make music and end up with demos that are not on streaming. Those files usually sit in random folders with no cover or organization. NANOS gives them one place to live and makes listening to them feel more like using a real music player than opening a file in Files.

## App Evaluation

- **Category:** Music / Entertainment
- **Mobile:** Uses the touchscreen click wheel, haptics, Files picker, photo picker, and local iPhone storage.
- **Story:** Demos and unreleased songs deserve something better than a random folder.
- **Market:** Musicians, producers, people with unreleased music, or anybody who likes older music players.
- **Habit:** I could open it whenever I want to check a demo or listen to something that is not on streaming.
- **Scope:** Local importing and playback are the core. Catalog matching helps organize existing released songs without changing the local-first idea.

## Main User Stories

### Implemented in the Project

- [x] User can open NANOS to a UIKit click-wheel interface.
- [x] User can rotate the virtual wheel to move the highlighted menu row.
- [x] User can press the center button to select a menu item.
- [x] Rows in the Player display ignore direct taps so menu navigation stays wheel-controlled.
- [x] User can import an audio file with the iOS Files picker.
- [x] NANOS copies the imported audio into its Documents folder.
- [x] User can classify an import as an original track or an existing released song.
- [x] User can enter metadata and artwork manually for an original track.
- [x] User can search the public catalog and link official metadata and artwork to an existing song file.
- [x] User can open Songs inside the nano display without being sent to the Library tab.
- [x] User can scroll through local songs with the wheel and press the center button to play one.
- [x] User can create, rename, delete, and open local playlists inside the nano display.
- [x] User can add or remove playlist songs with the wheel and center button inside the nano display.
- [x] User can add or remove Library songs from playlists without duplicating or deleting the audio file.
- [x] User can play a playlist as its own previous/next queue.
- [x] User can select a song and open the embedded Now Playing display without losing the click wheel.
- [x] User can play, pause, track progress, change volume with the wheel, see the slider update live, and move to the previous or next local song.
- [x] Audio keeps playing when the phone is locked or NANOS is in the background.
- [x] The Lock Screen and Control Center show the current song, artwork, progress, and playback controls.
- [x] Lock Screen controls can play, pause, seek, and move through the local queue.
- [x] Playback responds safely to audio interruptions and pauses when headphones are disconnected.
- [x] User can edit the displayed title, artist, album, genre, and cover image.
- [x] The song editor keeps the active metadata field visible above the iPhone keyboard.
- [x] User can favorite or delete a local song with swipe actions.
- [x] User can change the NANOS color.
- [x] The custom `Track` array is encoded with `Codable` and stored in `UserDefaults`.
- [x] The custom `Playlist` array and its ordered track IDs are also persisted with `Codable` and `UserDefaults`.
- [x] The selected appearance is also stored in `UserDefaults`.
- [x] Catalog Match uses `URLSession`, an escaping completion closure, and `Codable` JSON models.
- [x] User can pass a selected API result into a confirmation controller and apply it to a local `Track`.
- [x] The interface is built with UIKit, `Main.storyboard`, and Auto Layout.
- [x] The app includes both navigation controllers and a tab bar controller.
- [x] The project contains no SwiftUI.

### Final Checks That Must Be Done on a Mac

- [ ] Build the final project in Xcode with Command-B.
- [ ] Run it in an iPhone simulator and confirm the first screen appears.
- [ ] Import and play at least one real MP3 or M4A file.
- [ ] Close and relaunch the app to confirm the local library returns.
- [ ] Create a playlist, add two songs, relaunch, and confirm the playlist returns.
- [ ] Import an existing song, search for its match, link it, and confirm the metadata persists.
- [ ] Lock the physical iPhone during playback and test every Lock Screen control.
- [ ] Fix anything found during the final simulator test.
- [ ] Record the final walkthrough video.

## Screens

### Player Tab / Main Menu

The main menu has Songs, Playlists, Now Playing, Import Song, Appearance, and About. The wheel moves through the menu and the center button opens the selected item. Tapping a row does not activate it, so the upper display behaves like a non-touch click-wheel player. Playlist management swipes remain available.

### Songs and Playlists in the Nano Display

Songs no longer opens the separate Library tab. It replaces the main menu inside the upper display with the local song list. The wheel scrolls, the center button plays the highlighted song, and `MENU` moves back one level. Playlists works the same way. Each playlist has an Add / Remove Songs row where the wheel scrolls through every local song and the center button toggles a checkmark. The user can then scroll through the playlist and play it as its own queue. Swiping a playlist allows Rename or Delete, and swiping a song inside a playlist removes only that membership.

### Library Tab

Shows the local imported library in a `UITableView`. Selecting a row passes that `Track` back to the main player and changes its upper display to Now Playing. Swiping left gives Edit, Favorite, and Delete. Swiping right opens playlist membership options.

### Now Playing

Now Playing is a state inside the nano's upper display, not a separate full-screen page. It shows the cover, title, artist, album, progress, time, and a live volume indicator while the click wheel stays visible. Rotating the wheel changes volume in real time and moves the indicator. `MENU` returns to the Songs or playlist list that started playback.

### Appearance and About

Appearance and About open inside the upper display instead of using iOS popups. Appearance is a wheel-controlled color list with a checkmark beside the current color. About shows local library and version information. `MENU` returns to the main menu from either screen.

### Import Type / Edit Song

After import, the user chooses Original Track or Existing Released Song. The editor lets the user change only the information NANOS displays. It uses text fields and `PHPickerViewController` for a cover image. The original audio file is not modified.

### Catalog Match

Searches iTunes and MusicBrainz with `URLSession` for the file currently being organized. The combined results are deduplicated, ranked against the search words, labeled by source, decoded into Swift structs, and displayed in a table view. MusicBrainz artwork comes from Cover Art Archive when it is available.

### Confirm Song Information

Receives the selected `RemoteSong`, shows its title, artist, album, genre, and artwork, then applies that information to the local `Track`. It never replaces the local audio file.

## Navigation

`SceneDelegate` creates a `UITabBarController` and loads its root screens from `Main.storyboard`.

- **Player tab** — `UINavigationController`
  - Main Menu
  - Songs list inside the nano display
  - Playlists and playlist songs inside the nano display
  - Embedded Now Playing display
  - Import Song
- **Library tab** — `UINavigationController`
  - Local songs
  - Edit Song (modal navigation controller)
- **Catalog Match modal** — `UINavigationController`
  - Search Results
  - Confirm Song Information

This setup satisfies the course requirement while keeping the click wheel as the main visual idea of NANOS.

## Final Capstone Requirement Map

| Requirement | Where it is shown |
| --- | --- |
| Swift classes | View controllers, `MusicLibrary`, `AudioPlayer`, `ITunesService`, `MusicBrainzService`, `CatalogSearchService` |
| Swift structs | `Track`, `Playlist`, `RemoteSong`, API response models, `MainMenuItem` |
| Swift enums | `TrackKind`, `NanosTheme`, `MainMenuAction`, `MusicSearchError`, `LibraryError` |
| Functions and optionals | Used throughout the controllers, library, player, and API service |
| Typecasting | HTTP response cast in `ITunesService`; image cast in the artwork picker |
| Closure | Wheel callbacks, alert actions, playback updates, and API completion |
| Escaping closure | `MusicSearching.search(term:completion:)` |
| Custom protocol | `MusicSearching`, separate from the table view protocols |
| UIKit | Every screen and control |
| Interface Builder | All main app scenes are in `Main.storyboard` |
| Auto Layout | Storyboard constraints position every main scene |
| UILabel / UIButton | Main menu, Now Playing, editor, Catalog Match, and confirmation screens |
| UITableView | Local Library, main menu, embedded Songs / Playlists, and catalog results |
| UINavigationController | Player, Library, editor, and Catalog Match flows |
| UITabBarController | Root controller with Player and Library tabs |
| URLSession API | iTunes Search API and MusicBrainz API |
| Codable JSON | iTunes and MusicBrainz response structs decode API JSON |
| Display API data | Catalog Match results and confirmation screen |
| Data passing | `Track` from Library to the player; `RemoteSong` to confirmation; linked metadata back to `Track` |
| UserDefaults persistence | Encoded `[Track]`, encoded `[Playlist]`, saved appearance, and playback volume |
| Background audio | `AVAudioSession` playback category plus the audio background mode in `Info.plist` |
| Lock Screen integration | `MPNowPlayingInfoCenter` metadata and `MPRemoteCommandCenter` controls |
| No SwiftUI | No SwiftUI files or imports exist in the project |

## How the Code Is Split Up

- The harder parts of the code have short comments explaining why they work that way.
- `Info.plist`, `AppDelegate.swift`, and `SceneDelegate.swift` handle the iOS app and scene lifecycle. `SceneDelegate` creates the tab/navigation structure and loads the two main screens from `Main.storyboard`.
- `Main.storyboard` contains the tab bar, both navigation controllers, and the main screens with Auto Layout constraints.
- `MainMenuViewController.swift` connects the click wheel to the main menu, embedded Songs, Playlists, playlist songs, and Now Playing states.
- `ClickWheelView.swift` turns circular finger movement into clockwise or counterclockwise steps and handles its buttons.
- `LocalTracksViewController.swift` displays the saved local library, manages playlist membership with a swipe action, and passes a selected `Track` back to the main player display.
- `TrackEditorViewController.swift` edits displayed metadata and cover art and can start a catalog match.
- `TrackSetupCoordinator.swift` handles the Original Track / Existing Released Song choice and presents the correct setup flow.
- `Track.swift` defines the custom `Track` and `Playlist` models, which both conform to `Codable`.
- `MusicLibrary.swift` copies audio files and persists both the `Track` and `Playlist` arrays in `UserDefaults`.
- `AudioPlayer.swift` wraps `AVAudioPlayer` and handles playback, progress, seeking, volume, previous, next, background audio, interruptions, and Lock Screen controls.
- `ITunesService.swift` defines the custom networking protocol and decodes iTunes results.
- `MusicBrainzService.swift` searches underground-friendly MusicBrainz data, follows its one-request-per-second rule, and builds Cover Art Archive URLs.
- `CatalogSearchService.swift` runs both sources, removes duplicate songs, and ranks the combined results.
- `DiscoverViewController.swift` searches and displays possible catalog matches for an imported file.
- `RemoteSongDetailViewController.swift` receives one result and links its public metadata and artwork to the local `Track`.
- `AppEnvironment.swift` keeps one shared library, player, and search service.
- `NanosTheme.swift` defines the color choices as an enum.

## Frameworks and APIs

- **UIKit:** Storyboard scenes, view controllers, labels, buttons, tables, tab bar, navigation, alerts, sliders, and Auto Layout.
- **URLSession:** Makes both public catalog requests and downloads selected artwork.
- **iTunes Search API:** Returns public Apple catalog metadata and artwork as JSON.
- **MusicBrainz API:** Adds a free, no-login metadata source with stronger coverage for some underground and independent releases.
- **Cover Art Archive:** Supplies artwork for MusicBrainz releases when a cover has been archived.
- **Codable / JSONEncoder / JSONDecoder:** Decodes API JSON and encodes the custom local `Track` and `Playlist` data.
- **UserDefaults:** Stores the encoded `[Track]`, encoded `[Playlist]`, selected theme, and playback volume.
- **AVFoundation / AVAudioPlayer:** Plays imported local audio and reads duration.
- **AVAudioSession:** Uses the playback category so audio can continue with the screen locked or the app in the background.
- **MediaPlayer:** Publishes Now Playing metadata and receives Lock Screen / Control Center play, pause, seek, previous, and next commands.
- **UIDocumentPickerViewController:** Lets the user choose an audio file from Files.
- **FileManager:** Creates the NANOS audio folder and copies or deletes local audio.
- **PhotosUI / PHPickerViewController:** Lets the user choose cover artwork.
- **UIPanGestureRecognizer:** Reads circular finger movement on the wheel.
- **UISelectionFeedbackGenerator:** Adds a small haptic step while rotating the wheel.

## Data Stored by NANOS

The actual audio files live in the app's Documents folder. The custom `[Track]` and `[Playlist]` arrays are encoded to `Data` and saved in `UserDefaults`, which is the persistence method required for this capstone. A playlist stores only ordered Track IDs, so it never duplicates an audio file.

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
| `kind` | `TrackKind?` | Original or existing-song classification |
| `genre` | `String?` | Display genre |
| `catalogTrackID` | `Int?` | ID of the linked public catalog result |
| `catalogIdentifier` | `String?` | iTunes or MusicBrainz catalog identifier |
| `catalogSource` | `String?` | Catalog used for the linked result |
| `catalogURL` | `URL?` | Public source URL for the linked result |

| `Playlist` property | Type | Purpose |
| --- | --- | --- |
| `id` | `UUID` | Unique playlist ID |
| `name` | `String` | User-created playlist name |
| `trackIDs` | `[UUID]` | Ordered references to local Tracks |
| `dateCreated` | `Date` | Creation date |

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
- [x] Connected API search to imported files through catalog matching.
- [x] Added MusicBrainz and Cover Art Archive as an underground-music fallback.
- [x] Added API result, confirmation, artwork download, and metadata linking with data passing.
- [x] Added an app icon.
- [x] Added background playback and a real iOS Lock Screen / Control Center experience.
- [x] Added remote play, pause, seek, previous, and next controls plus interruption handling.
- [x] Moved the Songs browser into the nano display with full wheel navigation.
- [x] Added persistent playlists, playlist queues, and Library membership controls.
- [x] Moved Appearance and About into the nano display and made Player navigation wheel-only.
- [x] Fixed keyboard avoidance so the Genre field stays visible while typing.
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
5. Import a file, choose Original or Existing, and use Catalog Match when the file is an existing released song.

## Install It on Your iPhone

1. Connect the iPhone to the Mac, unlock it, and trust the computer if asked.
2. In Xcode, sign in under **Xcode → Settings → Accounts**.
3. Select the NANOS project and target, open **Signing & Capabilities**, turn on **Automatically manage signing**, and choose your Personal Team.
4. Select your iPhone as the run destination and press Run.
5. If asked, enable **Developer Mode** under **Settings → Privacy & Security** on the iPhone, restart it, confirm Developer Mode, and run again.
6. In NANOS, choose **Import Song** and select an MP3, M4A, WAV, AAC, AIFF, or CAF file from the iPhone Files app.

A free Apple Account works for personal testing, but its development install expires after seven days. Run the project from Xcode again to reinstall it. A paid Apple Developer membership is only needed for longer distribution methods such as TestFlight or the App Store.

## Demo Day Files

- [`DEMO_DAY_FINAL_SCRIPT.md`](DEMO_DAY_FINAL_SCRIPT.md) — the timed script to rehearse and use for the four-minute presentation.
- [`DEMO_DAY_CHEAT_SHEET.md`](DEMO_DAY_CHEAT_SHEET.md) — the short presentation order and quick answers.
- [`DEMO_WALKTHROUGH.md`](DEMO_WALKTHROUGH.md) — the full four-minute script and code explanation.
- [`FINAL_TESTING_CHECKLIST.md`](FINAL_TESTING_CHECKLIST.md) — the device test that must pass before recording.

## Current Status

The final rubric features are implemented, including the wheel-only Player display, embedded Songs, in-display Appearance and About screens, persistent playlists, background playback, and Lock Screen controls. The remaining work is device verification: build it in Xcode, run the complete checklist on the iPhone, fix any issue Xcode reports, and record the final video.
