# NANOS Final Xcode Testing Checklist

Do this once, in order, before recording.

## 1. Build and Launch

- [ ] Open `NANOS.xcodeproj`, not the ZIP.
- [ ] Select the `NANOS` scheme and an iPhone simulator.
- [ ] Press Command-B and confirm **Build Succeeded**.
- [ ] Press Command-R.
- [ ] Confirm the app does not stay on a black or white screen.
- [ ] Confirm the main screen shows the menu, display, click wheel, and Player / Discover tabs.
- [ ] Confirm the NANOS app icon appears on the simulator Home Screen.

## 2. Storyboard Navigation

- [ ] Tap the Player and Discover tabs.
- [ ] Open Songs and use the navigation Back button.
- [ ] Open Now Playing and confirm it replaces only the upper nano display.
- [ ] Press MENU and confirm the upper display returns to the main menu.
- [ ] Search in Discover, open a result, and use Back.
- [ ] Confirm no screen crashes because of a missing Storyboard outlet.

## 3. Click Wheel

- [ ] Drag clockwise and confirm the menu highlight moves down.
- [ ] Drag counterclockwise and confirm the highlight moves up.
- [ ] Press the center circle and confirm it opens the highlighted item.
- [ ] Press the wheel's previous, play/pause, and next buttons after a song is loaded.

## 4. Local Import and Persistence

- [ ] Add at least one short MP3 or M4A file to Files in the simulator.
- [ ] Choose Import Song and select the file.
- [ ] Confirm the import success message appears.
- [ ] Open Songs and confirm the file appears.
- [ ] Close NANOS completely and relaunch it.
- [ ] Confirm the imported Track still appears.

## 5. Playback

- [ ] Select the imported song.
- [ ] Confirm real audio starts.
- [ ] Confirm title, artist, album, artwork placeholder, and time appear.
- [ ] Pause and resume.
- [ ] Confirm the progress bar moves while the song plays.
- [ ] Rotate the wheel on Now Playing and confirm the volume percentage changes.
- [ ] With two songs imported, test previous and next.

## 6. Editing

- [ ] Return to Songs and swipe a row.
- [ ] Tap Edit.
- [ ] Change the title, artist, and album.
- [ ] Choose a cover image.
- [ ] Save and confirm the row updates.
- [ ] Swipe again and test Favorite.
- [ ] Delete only a spare test song, not the one needed for the video.

## 7. UserDefaults

- [ ] Change Appearance from Graphite to another color.
- [ ] Close and relaunch the app.
- [ ] Confirm the color is still selected.
- [ ] Confirm the edited Track information still appears.

## 8. Public API

- [ ] Open Discover.
- [ ] Confirm the default search returns results.
- [ ] Search for a different artist.
- [ ] Confirm the table updates with song names and artists.
- [ ] Open a result.
- [ ] Confirm title, artist, album, and genre appear.
- [ ] Turn off internet once and confirm a readable error appears instead of a crash.

## 9. Layout

- [ ] Test the iPhone simulator you will use for the demo.
- [ ] Confirm the display and wheel do not overlap.
- [ ] Confirm the embedded Now Playing display and wheel fit on screen together.
- [ ] Confirm long names truncate or wrap without breaking the layout.
- [ ] Rotate is not required; the app is intentionally portrait on iPhone.

## 10. Finish

- [ ] Fix every repeatable crash or build error.
- [ ] Record the new video.
- [ ] Put the new link above the old Unit 8 link in `README.md`.
- [ ] Commit and push to GitHub.
- [ ] Verify the GitHub repository includes the Xcode project, source, Storyboard, asset catalog, README, brainstorming, and wireframes.
