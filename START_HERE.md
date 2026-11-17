# Test This Build

Do not open one of the older NANOS folders.

1. Close every older NANOS Xcode window.
2. Extract the newest NANOS ZIP into a new folder.
3. Open `Nanos/NANOS.xcodeproj` from that extracted folder.
4. In Xcode choose **Product → Clean Build Folder** or press **Shift-Command-K**.
5. Under **Signing & Capabilities**, keep **Automatically manage signing** on and select your Personal Team.
6. Select the connected iPhone as the run destination.
7. Press **Command-R** and keep the phone unlocked while Xcode installs the build.

The first screen should visibly contain:

- A navigation title that says NANOS
- A white menu display
- Songs, Playlists, Now Playing, Import Song, Appearance, and About
- A large circular click wheel
- Player and Library tabs at the bottom

If that exact screen does not appear, press **Shift-Command-Y** to open Xcode's debug area. Copy the first red error or send one screenshot that includes the iPhone and the debug area. Do not edit the code before sending it.

After the first screen works, import a short song, start playback, and lock the iPhone. The song should keep playing, and the Lock Screen should show its title, artist, artwork, progress, previous, play/pause, and next controls.

Before recording, also open Songs from the wheel menu and confirm it stays inside the nano display. Create one playlist, add two songs from the Library's right-swipe action, relaunch NANOS, and confirm the playlist is still there.

Open Edit Song, tap the Genre field, and confirm it moves above the keyboard. Press Done or tap the background and confirm the editor returns to its normal position.
