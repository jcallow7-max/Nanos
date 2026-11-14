# NANOS Xcode Testing Checklist

Do this before recording the Unit 9 video.

## First Run

- [ ] Open `NANOS.xcodeproj` in Xcode.
- [ ] Choose an iPhone simulator.
- [ ] Make sure the scheme beside the Run button says `NANOS`.
- [ ] Press Command-B and make sure the project builds.
- [ ] Press Run and make sure NANOS opens without a crash.
- [ ] Confirm there is no SwiftUI file in the project.
- [ ] Open `Main.storyboard` and confirm its view controller uses `NanosViewController`.

## Wheel and Menus

- [ ] Rotate clockwise and confirm the highlight moves down.
- [ ] Rotate counterclockwise and confirm it moves up.
- [ ] Press the center button and confirm it opens the highlighted item.
- [ ] Press Menu and confirm it goes back one screen.
- [ ] Check Music, Now Playing, Import Song, Appearance, and About.

## Import and Storage

- [ ] Add at least two short MP3 or M4A files to the simulator's Files app.
- [ ] Import the first song.
- [ ] Confirm the success message appears.
- [ ] Open Music → Songs and confirm the song appears.
- [ ] Import the second song.
- [ ] Close NANOS completely and reopen it.
- [ ] Confirm both songs are still under Songs.

## Playback

- [ ] Select a song and confirm real audio plays.
- [ ] Confirm the title and artist appear on Now Playing.
- [ ] Press play/pause twice.
- [ ] Press next and previous.
- [ ] Rotate the wheel in Volume mode.
- [ ] Press the center button to switch to Scrub mode.
- [ ] Rotate the wheel and confirm the playback time moves.
- [ ] Let a short song finish and confirm the next one begins.

## Editing and Organization

- [ ] Hold the center button on Now Playing or on a highlighted song.
- [ ] Open Edit Info & Artwork.
- [ ] Change the title, artist, and album.
- [ ] Choose a cover image.
- [ ] Save and confirm Now Playing updates.
- [ ] Confirm the song appears under its new Artist and Album.
- [ ] Add the song to Favorites and confirm it appears there.

## Appearance and Errors

- [ ] Change the player color.
- [ ] Close and reopen the app and confirm the color stays saved.
- [ ] Cancel the Files picker and make sure nothing breaks.
- [ ] Try an unsupported file if one is available and confirm NANOS shows an error instead of crashing.
- [ ] Delete a spare song and confirm it disappears.

## Screen Sizes

- [ ] Test one standard or large iPhone simulator.
- [ ] Test one smaller iPhone simulator.
- [ ] Confirm the display and wheel do not overlap.
- [ ] Confirm long song names truncate instead of breaking the layout.

## After Testing

- [ ] Fix any build error before recording.
- [ ] Update the README checkboxes for tests that passed.
- [ ] Record the new video.
- [ ] Put the new video link above the Unit 8 link in README.md.
- [ ] Commit and push the updated project to GitHub.
