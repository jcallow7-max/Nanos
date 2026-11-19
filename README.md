# NANOS

Submitted by: **Jackson S. Calloway**

## Overview

NANOS is a local music player for demos, unreleased songs, beats, and other audio files already saved on the phone. I wanted it to feel like an old click-wheel player instead of a normal file manager. The top half of the screen is the display, the bottom half is the wheel, and the phone itself becomes the player.

The app does not connect to Apple Music or Spotify. It does not record, trim, or change the actual audio. It imports a copy of the file, plays it locally, and lets the user organize the title, artist, album, genre, artwork, and playlists.

After importing a file, the user can mark it as an **Original Track** or an **Existing Released Song**. Original tracks are filled out manually. Existing songs can be matched with public information from iTunes and MusicBrainz. The linked information only changes what NANOS displays; the imported file remains the audio source.

## Why I Made It

I make music and end up with demos that are not on streaming services. Those files usually sit in random folders with no artwork or organization. NANOS gives them one place to live and makes listening to them feel more like using a real music player.

## App Evaluation

- **Category:** Music / Entertainment
- **Mobile:** Uses a touchscreen click wheel, haptics, Files picker, photo picker, and local iPhone storage.
- **Story:** Demos and unreleased songs deserve something better than a random folder.
- **Market:** Musicians, producers, people with unreleased music, and anybody who likes older music players.
- **Habit:** The app can be opened whenever the user wants to check a demo or play something that is not on streaming.
- **Scope:** Local importing, organization, and playback are the core features. Catalog matching only helps fill in information for released songs.

## Completed Features

- [x] Navigate the Player with a custom click wheel, center button, and `MENU` button.
- [x] Keep Player menu selection wheel-controlled instead of activating rows by touch.
- [x] Import MP3, M4A, WAV, AAC, AIFF, and CAF files through the Files picker.
- [x] Copy imported audio into NANOS local storage.
- [x] Classify an import as an original track or existing released song.
- [x] Edit the displayed title, artist, album, genre, and artwork.
- [x] Search iTunes and MusicBrainz for released-song information and artwork.
- [x] Browse Songs and Playlists inside the nano display without losing the wheel.
- [x] Play, pause, seek, change volume, and move to the previous or next song.
- [x] Show Now Playing information inside the nano display.
- [x] Create, rename, delete, and play persistent playlists.
- [x] Add or remove songs from playlists without duplicating the audio file.
- [x] Favorite, edit, or delete songs from the Library tab.
- [x] Save tracks, playlists, appearance, and playback volume between launches.
- [x] Continue audio in the background and provide Lock Screen / Control Center controls.
- [x] Change the NANOS player color from the Appearance menu.
- [x] Use UIKit, Storyboards, Auto Layout, navigation controllers, and a tab bar controller with no SwiftUI.

## Main Screens

| Screen | What it does |
| --- | --- |
| Player / Main Menu | Shows Songs, Playlists, Now Playing, Import Song, and Appearance. The wheel moves the highlight and the center button selects it. |
| Songs | Displays every imported track inside the nano display and starts playback with the center button. |
| Playlists | Creates and organizes local playlists, adds or removes tracks, and uses each playlist as its own playback queue. |
| Now Playing | Shows artwork, song information, progress, time, and live volume while keeping the wheel visible. |
| Library | Shows all imported tracks in a `UITableView` with Edit, Favorite, Delete, and playlist swipe actions. |
| Edit Song | Updates displayed metadata and lets the user choose artwork with `PHPickerViewController`. |
| Catalog Match | Searches iTunes and MusicBrainz, displays the results, and applies the selected information to the local track. |

## Navigation

`SceneDelegate` creates the tab bar and navigation structure using screens loaded from `Main.storyboard`.

- **Player tab:** Main Menu, Songs, Playlists, Now Playing, Import Song, and Appearance.
- **Library tab:** Local songs and the Edit Song modal.
- **Catalog Match modal:** Search Results and Confirm Song Information.

Selecting a Library track passes the `Track` to the Player. Selecting a catalog result passes a `RemoteSong` to the confirmation screen, then returns the linked information to the local `Track`.

## Capstone Requirement Map

| Requirement | Where it is shown |
| --- | --- |
| Classes | View controllers, `MusicLibrary`, `AudioPlayer`, and the API services |
| Structs | `Track`, `Playlist`, `RemoteSong`, API response models, and `MainMenuItem` |
| Enums | `TrackKind`, `NanosTheme`, `MainMenuAction`, and error types |
| Functions and optionals | Used throughout the controllers, player, library, and networking code |
| Typecasting | HTTP response casting and artwork image casting |
| Closures | Wheel callbacks, alert actions, playback updates, and networking completion handlers |
| Escaping closure | `MusicSearching.search(term:completion:)` |
| Custom protocol | `MusicSearching`, separate from table-view protocols |
| UIKit / Interface Builder | UIKit controls and scenes built in `Main.storyboard` |
| Auto Layout | Storyboard constraints position the main screens |
| UILabel / UIButton | Used throughout the Player, editor, search, and confirmation screens |
| UITableView | Main menu, Songs, Playlists, Library, and catalog results |
| UINavigationController | Player, Library, editor, and Catalog Match flows |
| UITabBarController | Root Player and Library tabs |
| URLSession API | iTunes Search API, MusicBrainz, and artwork requests |
| Codable JSON | iTunes and MusicBrainz response models |
| Display API data | Catalog results and the confirmation screen |
| Data passing | Library to Player, catalog result to confirmation, and linked data back to `Track` |
| Custom Codable persistence | Encoded `[Track]` and `[Playlist]` arrays stored in `UserDefaults` |
| No SwiftUI | The project contains no SwiftUI files or imports |

## Code Structure

- `Main.storyboard`, `AppDelegate.swift`, and `SceneDelegate.swift` set up the UIKit application, constraints, tabs, and navigation controllers.
- `MainMenuViewController.swift` and `ClickWheelView.swift` control the nano display and click-wheel input.
- `Track.swift` and `MusicLibrary.swift` define the local models, copy audio files, and save tracks and playlists.
- `AudioPlayer.swift` handles local playback, queues, background audio, and Lock Screen controls.
- `LocalTracksViewController.swift`, `TrackEditorViewController.swift`, and `TrackSetupCoordinator.swift` handle the Library and import setup flow.
- `ITunesService.swift`, `MusicBrainzService.swift`, and `CatalogSearchService.swift` fetch, decode, combine, and rank public catalog results.
- `DiscoverViewController.swift` and `RemoteSongDetailViewController.swift` display the API results and link selected information to a local track.

## Local Storage

The imported audio files are copied into the app's Documents folder. The custom `[Track]` and `[Playlist]` arrays are encoded with `Codable` and saved in `UserDefaults`, which is the persistence method required for this capstone. Playlists only store ordered Track IDs, so they do not duplicate audio files.

## Wireframes

The wireframes cover the click-wheel menus, local music lists, playback, importing, editing, appearance, and empty states.

![NANOS wireframes](wireframes/NANOS_Wireframes.png)

[Open the NANOS Figma file](https://www.figma.com/design/QN8o3vfTcL8NwbtO96TbFs/Untitled?node-id=0-1&p=f&t=Q44QyHb3ywjYFNi2-0)

## Sprint Progress

### Unit 8 — Planning and First Interface

- [x] Chose the NANOS idea and scope.
- [x] Finished `brainstorming.md` and the first product spec.
- [x] Made the Figma wireframes.
- [x] Built the first click-wheel interface and color choices.
- [x] Added the first build video.

The first version proved that the wheel idea could work, but it still used placeholder songs and did not cover the final technical requirements.

### Unit 9 / Final Build

- [x] Rebuilt the project with Swift, UIKit, Storyboards, and Auto Layout.
- [x] Added the tab bar, navigation controllers, real local models, and Files import.
- [x] Added `Codable` track and playlist persistence with `UserDefaults`.
- [x] Added local playback, the embedded Now Playing display, and playlist queues.
- [x] Added metadata editing, artwork selection, and keyboard handling.
- [x] Added iTunes, MusicBrainz, Cover Art Archive, `URLSession`, and JSON decoding.
- [x] Added catalog-result data passing and metadata linking.
- [x] Added background playback and Lock Screen / Control Center controls.
- [x] Added the final app icon, Appearance menu, and wheel-controlled Player navigation.
- [x] Tested the final build on a physical iPhone and recorded the final walkthrough.

## Build Videos

### Final / Unit 9 Video

[Watch the final NANOS walkthrough on Google Drive](https://drive.google.com/file/d/1KdAV20Hq5K21daEIGrmG7c7KwQajVfco/view?usp=sharing)

### Unit 8 Video

[Watch the original Unit 8 build video on Google Drive](https://drive.google.com/file/d/1zc4b_Ftd0xQJTPOhs5NxzxqbXBjzEl8M/view?usp=sharing)

The Unit 8 video is kept to show the earlier milestone, as required.

## Run the Project

1. Open `NANOS.xcodeproj` in Xcode.
2. Select an iPhone simulator or connected iPhone.
3. Build and run the project.
4. Import an audio file from Files to begin.
