# NANOS Demo Day Cheat Sheet

This is the short version to keep open before the presentation. The full explanation is in `DEMO_WALKTHROUGH.md`.

## Set Up Before Class

- Charge the iPhone and Mac.
- Install the newest NANOS build from Xcode.
- Turn on a Focus mode so a call does not interrupt the demo.
- Keep two short audio files in Files: one original/demo and one released song.
- Have at least two songs already imported so previous and next can be shown.
- Give one song artwork so the Lock Screen looks finished.
- Link one released song before class as a backup in case the internet is slow.
- Test Catalog Match on the same Wi-Fi that will be used for the presentation.
- Keep the final recorded walkthrough ready as the backup demo.

## Four-Minute Route

### 0:00–0:25 — The Idea

“NANOS is a local music player for demos, unreleased music, and audio files that are already on the phone. I wanted the phone itself to feel like an old click-wheel player instead of making another normal file manager.”

### 0:25–1:25 — Show the App

1. Rotate the wheel and select an item with the center button.
2. Open Songs inside the nano display, scroll with the wheel, and select a song with the center button.
3. Press MENU, open Playlists, and show the wheel-controlled Add / Remove Songs list and the playlist queue inside the nano display.
4. Show the embedded Now Playing display, volume, progress, pause, and next.
5. Lock the phone and show the artwork and controls on the Lock Screen.
6. Unlock it and show that NANOS stayed synchronized.

### 1:25–2:05 — Show the API Feature

1. Open Catalog Match for an existing local song.
2. Search and point out the iTunes / MusicBrainz source labels.
3. Open a result and link its information.

Say: “The API only supplies public title, artist, album, genre, and artwork information. The imported local file is still the audio source.”

### 2:05–3:20 — Explain the Code

- Swift + UIKit, with no SwiftUI.
- `Main.storyboard` contains the views and Auto Layout constraints.
- `SceneDelegate` creates the tab bar and navigation controllers.
- `ClickWheelView` uses a pan gesture and `atan2` to turn circular movement into steps.
- `MusicLibrary` copies audio into Documents and saves the Codable `[Track]` and `[Playlist]` data in UserDefaults.
- `AudioPlayer` uses AVAudioPlayer, AVAudioSession, MPNowPlayingInfoCenter, and MPRemoteCommandCenter.
- `ITunesService` and `MusicBrainzService` use URLSession and Codable.
- `MusicSearching` is the custom protocol with the escaping completion closure.

### 3:20–4:00 — Hardest Part and Next Steps

“The hardest part was the click wheel because it had to behave like a real control, not just look like one. I had to calculate the finger angle, handle the jump between positive and negative pi, and convert that movement into stable menu steps.

If I continued the app, I would add shuffle and repeat. I would also add non-destructive speed and pitch controls for previewing demos without changing the source file, plus manual playlist reordering and better large-library storage.”

## Fast Answers

### Did you use SwiftUI?

“No. It is Swift with UIKit and Main.storyboard.”

### What APIs did you use?

“The iTunes Search API and MusicBrainz for public song metadata, plus Cover Art Archive for available MusicBrainz covers. URLSession makes the requests and JSONDecoder decodes them.”

### Where is the required escaping closure?

“The `MusicSearching.search` completion closure escapes because the URLSession request finishes after the search function returns.”

### What custom protocol did you make?

“`MusicSearching`. The individual services and combined search service conform to it, so the controller is not tied to one API class.”

### How is custom data saved?

“The audio itself is copied into Documents. My custom `[Track]` and `[Playlist]` arrays are encoded with JSONEncoder, stored as Data in UserDefaults, and decoded when the library launches. Playlists hold Track IDs instead of copying files.”

### How does background playback work?

“The audio session uses the playback category and the app declares the audio background mode. MPNowPlayingInfoCenter sends metadata to iOS, and MPRemoteCommandCenter receives Lock Screen controls.”

### Is the app replacing the Lock Screen or wallpaper?

“No. iOS owns the actual Lock Screen. NANOS uses the official Now Playing area for its cover art and controls.”

### What gets passed between screens?

“The Library passes a Track into the player. Catalog Match passes a RemoteSong into the confirmation controller, then sends the linked metadata back to update the local Track.”

### Where is typecasting used?

“The network code casts URLResponse to HTTPURLResponse, and the artwork picker casts the loaded object to UIImage.”

## Do Not Mix These Up

- NANOS does not stream from iTunes, MusicBrainz, Apple Music, or Spotify.
- The APIs provide metadata; the imported file provides the sound.
- UserDefaults stores Track and Playlist metadata, not the audio file.
- The audio file lives in the app's Documents folder.
- It is UIKit, not SwiftUI.
- The system Lock Screen is not a custom NANOS screen.

## If Something Goes Wrong Live

- If the internet is slow, show the already-linked backup song and use the recorded video for the live API request.
- If Xcode disconnects, use the installed phone build; do not reinstall during the presentation.
- If the phone has no sound, check the NANOS slider, then the iPhone system volume.
- If a build error appears before class, copy the first red error exactly. Later errors are often caused by the first one.
