# NANOS Capstone Brainstorming

Submitted by: **Jackson S. Calloway**

## What I Wanted to Make

I knew I wanted my capstone to have something to do with music because that is what I would actually use. I did not want to make another streaming app or something that needed accounts and a server. I wanted something smaller that could still have a strong look.

The idea I kept coming back to was an old click-wheel music player for demos and local songs. A lot of unreleased music just sits in Files with no artwork or organization. NANOS would give those files their own library and make the phone feel like a separate music player.

## Idea 1: NANOS

NANOS is a local music player with an old-school click wheel. The user imports demos, beats, unreleased songs, or any other supported audio file. The app keeps the files locally and organizes them under Songs, Artists, Albums, and Playlists.

The phone itself becomes the player. It is not a small player drawn inside a normal app screen. The upper part is the display and the lower part is the wheel. The user moves around the wheel to scroll and presses the center to select.

I also want the color to be customizable because the old players came in different colors.

### What Works About It

- It connects to music, which is something I care about.
- The interface is different from a normal list app.
- It uses touch gestures and can eventually use haptics.
- It does not need a backend or paid API.
- I can build it in pieces instead of needing every feature at once.

### Possible Problems

- The wheel needs to feel smooth and not annoying.
- Importing and storing audio files has to work correctly.
- It needs to feel inspired by older players without copying Apple branding.

## Idea 2: Sample Shelf

This would be an app for sorting drum samples, loops, vocals, and sound effects into folders and tags.

It could be useful for producers, but it started feeling too much like a regular file manager. It would also get complicated once I added tagging and previews for a lot of short files.

## Idea 3: Daily Music Prompt

This app would give the user one music or beat-making prompt each day. The user could save ideas and mark prompts complete.

It would be easy to finish, but I do not think I would use it as much. It also would not have as strong of an interface.

## Idea 4: Setlist Pocket

This would let musicians put songs in performance order, add notes, and estimate how long a show will be.

It solves a real problem, but it would mostly be another list app. It also is not as connected to the way I use demos and music files now.

## Final Choice

I picked NANOS because it was the idea I was most interested in and it still has a realistic scope.

The app will import, organize, and play local audio. It will not record, trim, mix, master, or edit the actual sound. It will not connect to a Spotify or Apple Music account.

The final class rubric also requires a public API. NANOS searches both the iTunes Search API and MusicBrainz when an imported file is an existing released song. MusicBrainz gives underground and independent artists a better chance of appearing, and Cover Art Archive supplies artwork when it is available. The user can match the local file to a public result and copy over its title, artist, album, genre, and artwork. It does not stream music, access anybody's streaming library, or upload private demos. The audio still comes from the imported local file.

## Main Features

1. Full-screen old-school player interface
2. Circular wheel navigation
3. Importing audio from Files
4. Songs, Artists, Albums, and Playlists
5. Now Playing and playback controls
6. Editing the displayed title, artist, album, and artwork
7. Different player colors
8. Local storage
9. Public music-metadata search for the required URLSession feature

## Why It Makes Sense on an iPhone

The touchscreen can work as the wheel, and haptics can make the scrolling feel more physical. The Files picker can bring in audio without needing a server. Since everything stays local, private demos do not have to be uploaded anywhere.
