# NANOS

Submitted by: **Jackson S. Calloway**

## What is NANOS?

NANOS is basically an iPod-style app for local music files. The phone itself becomes the player, so it is not a picture of a little iPod sitting inside the screen. The display is at the top and the click wheel is at the bottom.

The main reason I wanted to make this is because I have demos, unreleased songs, and other audio files that are not on streaming. I wanted a simple place to keep them that also looks more interesting than a normal Files folder.

This app will not connect to Apple Music, Spotify, or any other streaming service. It also will not record, trim, mix, or edit audio. The only editing will be basic information such as the song name, artist, album, and cover image.

## App Evaluation

- **Category:** Music / Entertainment
- **Mobile:** The wheel depends on touch gestures and eventually haptics. The app will also use the iOS Files picker and local storage.
- **Story:** Demos usually end up sitting in random folders. This gives them one place to live while making the phone feel like an old music player.
- **Market:** This could be useful for musicians, producers, people with unreleased music, or anybody who likes older music players.
- **Habit:** I could use it whenever I want to check a demo or listen to files that are not on streaming.
- **Scope:** The app is realistic for the capstone because it is local. There are no accounts, servers, subscriptions, or streaming APIs.

## Product Spec

### User Stories

#### Working Right Now

- [x] User can see the full-screen NANOS interface.
- [x] User can rotate the virtual wheel to move through a menu.
- [x] User can press the center button to select something.
- [x] User can press Menu to go back.
- [x] User can open the Music menu.
- [x] User can open a basic Now Playing screen.
- [x] User can use the previous, next, and play/pause buttons with placeholder tracks.
- [x] User can rotate the wheel on Now Playing to change the displayed volume.
- [x] User can change the player between Graphite, Silver, Blue, Purple, and Pink.
- [x] The selected player color stays saved after relaunching the app.

#### Planned Required Features

- [ ] User can import an MP3, M4A, or supported WAV file from Files.
- [ ] Imported audio is copied into NANOS's local folder.
- [ ] User can edit the displayed title, artist, album, and artwork.
- [ ] User can browse imported files under Songs, Artists, and Albums.
- [ ] User can play, pause, skip, restart, and scrub through real audio.
- [ ] User can see accurate artwork and progress on Now Playing.
- [ ] Imported songs stay saved after the app is closed.

#### Optional Features

- [ ] User can create playlists.
- [ ] User can favorite songs.
- [ ] User can shuffle or repeat music.
- [ ] Audio can continue playing in the background.
- [ ] Lock-screen controls are available.
- [ ] The wheel can use haptics or a click sound.
- [ ] User can search a larger library.

## Screens

### Main Menu

The main menu will eventually include Music, Now Playing, Import Song, Settings, and About.

### Music

The Music section will include Playlists, Artists, Albums, Songs, Recently Added, Favorites, and Shuffle Songs.

### Songs, Artists, and Albums

These screens will organize the files the user imported. Selecting a song will open Now Playing.

### Import Song

This will open the Files picker. After choosing a file, the user will be able to check or change the song information before saving it.

### Now Playing

This screen will show the cover, song title, artist, progress, and playback state. The wheel buttons will control the song.

### Settings and Appearance

This will control the player color, highlight color, haptics, click sound, and other appearance settings.

### About

This will explain what NANOS is and show the app version.

## Navigation

NANOS does not use a normal tab bar. The wheel and nested menus are the navigation.

- Main Menu
  - Music
  - Now Playing
  - Import Song
  - Settings
  - About
- Music
  - Playlists
  - Artists
  - Albums
  - Songs
  - Recently Added
  - Favorites
- Import Song
  - File picker
  - Song information
  - Music library
- Settings
  - Appearance
  - Wheel feedback
  - About

## Wireframes

I made 23 screens and states in Figma. They cover the main menus, music lists, playback screens, settings, importing, editing song information, and empty/error states.

![NANOS wireframes](wireframes/NANOS_Wireframes.png)

[Open the full NANOS Figma file](https://www.figma.com/design/QN8o3vfTcL8NwbtO96TbFs/Untitled?node-id=0-1&p=f&t=Q44QyHb3ywjYFNi2-0)

## Sprint Plan

### Sprint 1 — Unit 8

**Goal:** Finish the planning files and get a basic version of the interface running before the Unit 8 deadline.

- [x] Pick the final app idea.
- [x] Decide what is and is not part of the app.
- [x] Finish brainstorming.md.
- [x] Finish the product spec.
- [x] Make the Figma wireframes.
- [x] Create the Xcode project.
- [x] Build the player body and display.
- [x] Build the virtual click wheel.
- [x] Make the wheel move through menus.
- [x] Add Menu and center-button navigation.
- [x] Add the basic Now Playing screen.
- [x] Add color choices and save the selected color.
- [x] Run the app in the iPhone simulator.
- [x] Add the Unit 8 video link.
- [ ] Push the final folder to GitHub.

### What I Have So Far

The planning part is finished and the app has a working starting point. The interface runs in the simulator and the wheel can move through the current menus. The center button, Menu button, track buttons, volume display, and color choices also work.

The songs are still placeholders. The app does not import or play real audio yet.

### Problems I Had to Think About

- Making the circular wheel feel normal on a touchscreen.
- Fitting the screen and wheel on different iPhones.
- Making the app feel familiar without copying Apple names or graphics.
- Keeping the first milestone small instead of pretending the entire app is already finished.

### Sprint 2 — Unit 9

**Goal:** Import a real audio file, save it locally, and show it inside the Songs menu.

- [ ] Add the Files picker.
- [ ] Create the local NANOS folder.
- [ ] Copy imported files into the app.
- [ ] Create the real Track model.
- [ ] Save title, artist, album, and artwork.
- [ ] Display imported files under Songs.
- [ ] Group them under Artists and Albums.
- [ ] Test that everything stays after relaunching.

### Sprint 3 — Unit 10

**Goal:** Play imported audio and finish the Now Playing experience.

- [ ] Add real play and pause.
- [ ] Add previous and next for imported tracks.
- [ ] Add real progress and scrubbing.
- [ ] Connect playback to the wheel.
- [ ] Finish Now Playing.
- [ ] Add haptics.
- [ ] Test different screen sizes and audio formats.
- [ ] Record the final video.

## Data I Plan to Store

### Track

| Property | Type | What it stores |
| --- | --- | --- |
| id | UUID | A unique ID for the song |
| title | String | Song title shown in the app |
| artist | String | Artist name shown in the app |
| album | String | Album name shown in the app |
| audioFileName | String | Name of the local audio file |
| artworkFileName | String? | Name of the optional cover image |
| duration | Double | Length of the song |
| dateAdded | Date | When the file was imported |
| isFavorite | Bool | Whether the song is favorited |

### Playlist

| Property | Type | What it stores |
| --- | --- | --- |
| id | UUID | A unique ID for the playlist |
| name | String | Playlist name |
| dateCreated | Date | When it was created |
| trackIDs | [UUID] | Songs inside the playlist |

### Appearance Settings

| Property | Type | What it stores |
| --- | --- | --- |
| playerColor | String | The selected NANOS body color |
| highlightColor | String | The selected menu highlight |
| hapticsEnabled | Bool | Whether wheel haptics are on |
| clickSoundEnabled | Bool | Whether the wheel sound is on |

## Networking

NANOS does not need networking. The music comes from files the user chooses. There are no accounts, streaming services, or backend servers.

## Current Build Video

[Watch the Unit 8 build video on Google Drive](https://drive.google.com/file/d/1zc4b_Ftd0xQJTPOhs5NxzxqbXBjzEl8M/view?usp=sharing)

The video will show:

1. NANOS opening in the simulator.
2. Moving through the Main Menu with the wheel.
3. Opening Music with the center button.
4. Opening Now Playing.
5. Using previous, next, and play/pause.
6. Changing the volume with the wheel.
7. Returning with Menu.
8. Changing the player color in Appearance.

## Notes

- The current songs are placeholders used to show that the interface works.
- Real importing and playback are planned for the next sprints.
- NANOS is inspired by old click-wheel players, but it does not use the iPod name, Apple logo, or copied Apple artwork.
