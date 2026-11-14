# Test This Build

Do not open one of the older NANOS folders.

1. Delete the currently installed NANOS app from the simulator.
2. Close the old NANOS Xcode window.
3. Extract `NANOS_Final_Launch_Rebuild.zip` into a new folder.
4. Open `Nanos/NANOS.xcodeproj` from that extracted folder.
5. In Xcode choose **Product → Clean Build Folder** or press **Shift-Command-K**.
6. Select an iPhone simulator.
7. Press **Command-R**.

The first screen should visibly contain:

- A navigation title that says NANOS
- A white menu display
- Songs, Now Playing, Import Song, Appearance, and About
- A large circular click wheel
- Player and Discover tabs at the bottom

If that exact screen does not appear, press **Shift-Command-Y** to open Xcode's debug area. Copy the first red error or send one screenshot that includes the simulator and the debug area. Do not edit the code before sending it.
