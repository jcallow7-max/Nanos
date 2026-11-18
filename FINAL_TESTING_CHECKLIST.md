# NANOS Final Xcode Testing Checklist

Do this once, in order, before recording.

## 1. Build and Launch

- [ ] Open `NANOS.xcodeproj`, not the ZIP.
- [ ] Select the `NANOS` scheme and an iPhone simulator.
- [ ] Press Command-B and confirm **Build Succeeded**.
- [ ] Press Command-R.
- [ ] Confirm the app does not stay on a black or white screen.
- [ ] Confirm the main screen shows the menu, display, click wheel, and Player / Library tabs.
- [ ] Confirm the NANOS app icon appears on the simulator Home Screen.

## 2. Storyboard Navigation

- [ ] Tap the Player and Library tabs.
- [ ] Choose Songs on the wheel menu and confirm the song list replaces only the nano's upper display.
- [ ] Confirm the click wheel stays visible and the app does not switch to the Library tab.
- [ ] Choose Playlists and confirm it also opens inside the nano display.
- [ ] Open Now Playing and confirm it replaces only the upper nano display.
- [ ] Open Appearance and confirm its colors appear inside the upper display instead of an action sheet.
- [ ] Choose a color with the wheel and center button, then press MENU to return.
- [ ] Open About and confirm its information appears inside the upper display instead of an alert.
- [ ] Press MENU from About and confirm it returns to the main menu.
- [ ] Press MENU and confirm the upper display returns to the main menu.
- [ ] Open Catalog Match from an imported song, open a result, and use Back.
- [ ] Confirm no screen crashes because of a missing Storyboard outlet.

## 3. Click Wheel

- [ ] Drag clockwise and confirm the menu highlight moves down.
- [ ] Drag counterclockwise and confirm the highlight moves up.
- [ ] Press the center circle and confirm it opens the highlighted item.
- [ ] Tap a row in the upper display and confirm it does not open; only the center button activates it.
- [ ] Press the wheel's previous, play/pause, and next buttons after a song is loaded.

## 4. Local Import and Persistence

- [ ] Add at least one short MP3 or M4A file to Files in the simulator.
- [ ] Choose Import Song and select the file.
- [ ] Confirm the Original Track / Existing Released Song choice appears.
- [ ] Choose Original Track and save title, artist, album, genre, and artwork.
- [ ] Open Library and confirm the file appears.
- [ ] Close NANOS completely and relaunch it.
- [ ] Confirm the imported Track still appears.

## 5. Embedded Songs and Playlists

- [ ] Import at least two songs before this section.
- [ ] Open Songs, rotate the wheel, and confirm the highlight moves through the local files.
- [ ] Press the center button and confirm the highlighted song plays in embedded Now Playing.
- [ ] Press MENU and confirm it returns to the same Songs list and highlighted row.
- [ ] Open Playlists and select New Playlist with the center button.
- [ ] Create a playlist and confirm it appears inside the nano display.
- [ ] Open Add / Remove Songs, use the wheel to highlight two songs, and press the center button to check them.
- [ ] Press MENU and confirm both songs now appear inside the playlist.
- [ ] In the Library tab, swipe right on another song and confirm that is also a working playlist shortcut.
- [ ] Return to Player, open the playlist, and confirm both songs appear inside the nano display.
- [ ] Play one and confirm previous / next stay inside that playlist queue.
- [ ] Swipe a playlist to test Rename, then swipe one playlist song to test Remove.
- [ ] Delete only a spare playlist and confirm it disappears immediately without leaving the screen.
- [ ] Confirm the deleted playlist's audio files remain in Songs and Library.
- [ ] Close and relaunch NANOS and confirm the playlist and membership return.

## 6. Playback

- [ ] Select the imported song.
- [ ] Confirm real audio starts.
- [ ] Confirm title, artist, album, artwork placeholder, and time appear.
- [ ] Pause and resume.
- [ ] Confirm the progress bar moves while the song plays.
- [ ] Rotate the wheel on Now Playing and confirm the volume percentage changes.
- [ ] Confirm the on-screen volume slider moves with the wheel and the audio level changes immediately.
- [ ] Tap or drag the volume indicator and confirm it does not replace wheel control.
- [ ] Relaunch NANOS and confirm it remembers the last app volume.
- [ ] With two songs imported, test previous and next.

## 7. Background Audio and Lock Screen

Do this section on the physical iPhone. The simulator is not enough for the final check.

- [ ] Start a song, press the side button, and confirm the audio continues while the phone is locked.
- [ ] Wake the Lock Screen and confirm it shows the NANOS song title, artist, album artwork, progress, and duration.
- [ ] Pause and resume from the Lock Screen.
- [ ] With two songs imported, use previous and next from the Lock Screen.
- [ ] Drag the Lock Screen playback position and confirm NANOS seeks to the same time.
- [ ] Unlock the phone and confirm the embedded Now Playing display is still synchronized.
- [ ] Switch to another app for at least 15 seconds and confirm audio continues.
- [ ] If headphones are available, disconnect them during playback and confirm NANOS pauses instead of playing through the speaker.

## 8. Editing

- [ ] Return to Library and swipe a row.
- [ ] Tap Edit.
- [ ] Change the title, artist, album, and genre.
- [ ] Tap Genre and confirm the editor moves it above the keyboard instead of covering it.
- [ ] Use Next through the fields and confirm each active field stays visible.
- [ ] Tap outside the fields or press Done and confirm the editor returns to its normal position.
- [ ] Choose a cover image.
- [ ] Save and confirm the row updates.
- [ ] Swipe again and test Favorite.
- [ ] Delete only a spare test song, not the one needed for the video.

## 9. UserDefaults

- [ ] Change Appearance from Graphite to another color using the wheel and center button.
- [ ] Close and relaunch the app.
- [ ] Confirm the color is still selected.
- [ ] Confirm the edited Track information still appears.
- [ ] Confirm the saved playlist and its songs still appear.

## 10. Catalog Match / Public API

- [ ] Import a second test file and choose Existing Released Song.
- [ ] Confirm Catalog Match searches using the imported filename.
- [ ] Search for the correct artist and song if needed.
- [ ] Confirm the table updates with song names and artists.
- [ ] Confirm result rows identify either iTunes or MusicBrainz as their source.
- [ ] Search `Che` and confirm MusicBrainz returns underground-artist results even when iTunes does not.
- [ ] Open a result.
- [ ] Confirm title, artist, album, genre, and artwork appear.
- [ ] Tap Link Song Information.
- [ ] Confirm the Library row now uses the linked metadata and artwork.
- [ ] Play it and confirm the imported local file is still the audio source.
- [ ] Relaunch and confirm the linked information is still there.
- [ ] Confirm a MusicBrainz result still links when Cover Art Archive has no image; manual artwork should remain available.
- [ ] Turn off internet once and confirm a readable error appears instead of a crash.

## 11. Layout

- [ ] Test the iPhone simulator you will use for the demo.
- [ ] Confirm the display and wheel do not overlap.
- [ ] Confirm the embedded Now Playing display and wheel fit on screen together.
- [ ] Confirm Songs, Playlists, and playlist songs scroll inside the upper display without covering the wheel.
- [ ] Confirm long names truncate or wrap without breaking the layout.
- [ ] Rotate is not required; the app is intentionally portrait on iPhone.

## 12. Finish

- [ ] Fix every repeatable crash or build error.
- [ ] Record the new video.
- [ ] Put the new link above the old Unit 8 link in `README.md`.
- [ ] Commit and push to GitHub.
- [ ] Verify the GitHub repository includes the Xcode project, source, Storyboard, asset catalog, README, brainstorming, and wireframes.
