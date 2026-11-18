# NANOS Demo Day Final Script

This is the version to rehearse. The words are short on purpose so there is time to actually use the app.

## Prepare These Two Files

1. **Existing released song:** use an MP3 or M4A file you already own. For the safest live search, use a widely cataloged song such as `The Weeknd - Blinding Lights.m4a`. Keep the artist and title in the filename.
2. **Original song:** export 15–30 seconds of one of your own beats or demos from Logic or FL Studio as `Jackson Demo 01.m4a`. This is the file that does not have a public catalog result.

Also prepare one square image in Photos for the original song's artwork. Before class, import both files, make a playlist named **Demo Day**, and link the released song once as a backup. You can still demonstrate the import and lookup flow with a second copy during the recording.

## Before Recording

- Use the newest NANOS build.
- Put the two audio files near the top of Recents in Files.
- Keep the released song, original demo, and Demo Day playlist visible in NANOS.
- Turn on Focus mode and set the NANOS volume around 50%.
- Confirm Wi-Fi works and Catalog Match returns results.
- Close unrelated apps and notifications.
- If iPhone screen recording will not show the Lock Screen, show the Now Playing controls in Control Center instead. Show the real Lock Screen during the live presentation.

## 0:00–0:25 — What NANOS Is

**Show:** Launch NANOS on the Player tab.

**Say:**

“My app is called NANOS. I make music, so I have demos and unreleased songs that usually just sit in Files. NANOS turns those files into a local library with an old click-wheel style interface. It does not connect to a streaming account or edit the original audio.”

## 0:25–1:15 — Main Interface, Songs, and Playlists

**Show:** Rotate the wheel, open Songs, scroll, and play the original demo with the center button. Press MENU, open the Demo Day playlist, briefly open Add / Remove Songs, then return to its song queue. If time allows, briefly open Appearance inside the display and return with MENU.

**Say:**

“The phone itself is the player. Songs, Playlists, Appearance, and About stay inside the upper display instead of opening separate screens or popups. The display rows ignore direct taps, so the wheel highlights them and the center button selects them. Playlists store Track IDs without copying audio and become their own playback queues.”

**Show:** Open Now Playing, pause and resume, change volume, and briefly show Control Center or the Lock Screen.

**Say:**

“Background playback sends the song information, artwork, progress, and controls to the system Now Playing area.”

## 1:15–2:00 — Original Versus Existing Song

**Show:** Open Import Song and select the original demo. Choose Original Track. Show the title, artist, album, genre, and artwork editor. Tap Genre so the keyboard avoidance is visible, then save.

**Say:**

“After importing, I choose Original Track or Existing Released Song. Original tracks are filled out manually, but this only changes what NANOS displays. It never rewrites the audio.”

**Show:** Open Catalog Match for the prepared released song, search, open a result, and show the confirmation page. Use the already-linked backup if the internet is slow.

**Say:**

“Catalog Match uses URLSession to search iTunes and MusicBrainz, with Cover Art Archive for available covers. Codable models decode the JSON, and the selected result is passed into a confirmation controller. The imported local file still provides the sound.”

## 2:00–3:10 — How the Code Works

**Show:** Keep the app visible or briefly show the Xcode file list. Do not scroll through every file.

**Say:**

“The project uses Swift, UIKit, Main.storyboard, and Auto Layout with no SwiftUI. SceneDelegate creates the tab bar and navigation controllers.

ClickWheelView uses a pan gesture and atan2 to turn circular finger movement into stable menu steps.

MusicLibrary copies audio into Documents. The Codable Track and Playlist arrays are encoded with JSONEncoder and stored in UserDefaults. AudioPlayer wraps AVAudioPlayer and handles background playback and remote controls.

MusicSearching is my custom protocol. Its completion closure escapes because URLSession finishes after the search function returns.”

## 3:10–3:50 — Hardest Part and Future Improvements

**Say:**

“The hardest part was making the wheel behave like a real control while the same small display switches between menus, songs, playlists, Appearance, About, and Now Playing.

Next I would add shuffle, repeat, and manual playlist ordering. I would also add non-destructive speed and pitch controls so a user could preview a demo faster, slower, higher, or lower without changing the original file.”

## 3:50–4:00 — Close

**Say:**

“The result meets the course requirements while still feeling like an app I would actually use.”

## Backup Answers

**Why UIKit instead of SwiftUI?**  
“UIKit and Storyboards were required for the project, and they let me demonstrate view controllers, Auto Layout, table views, navigation controllers, and a tab bar controller.”

**Where is typecasting?**  
“The networking code casts URLResponse to HTTPURLResponse, and the photo picker casts its loaded object to UIImage.”

**Where is data passed?**  
“The Library passes a Track into the player. Catalog Match passes a RemoteSong to the confirmation controller, and the confirmed metadata comes back as an updated local Track.”

**Does UserDefaults hold the audio?**  
“No. Audio files live in Documents. UserDefaults stores the encoded Track and Playlist metadata.”

**Does NANOS stream the catalog result?**  
“No. The APIs only provide public metadata and artwork. Playback always uses the imported local file.”
