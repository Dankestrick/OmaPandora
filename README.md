# OmaPandora

**Pandora in the Omarchy bar — not a browser tab.**

OmaPandora is a Quickshell plugin: a music-note on the bar, a mini player, and
a floating window for stations and Now Playing. It follows your Omarchy theme.
Playback goes through [Pithos](https://github.com/pithos/pithos) because
Pandora has no public hobby OAuth for a bar plugin.

![OmaPandora main window with My list, Your stations, Now Playing, visualizer, and sound bar](docs/screenshots/Main.png)

Plugin id: `io.github.dankestrick.omapandora`

## Lyrics

Lyrics are **off** until you turn them on. Nothing is sent to lrclib.net before
that.

Turn them on with the **Lyrics** switch in the full player's Now Playing pane.
Flip it again to turn them off. Your choice is saved in
`~/.config/omarchy/omapandora-window.json` with the tile/float choice.
Closing the full player stops a lookup that was already going. Open it again
with Lyrics on and that song is looked up again.

While Lyrics is on and the full player is open, a song that has synced lyrics
on [lrclib.net](https://lrclib.net) shows them in Now Playing: the words slide
right to left under the album art, and the word being sung drops down big in
the middle, then floats back up into the line. lrclib times whole lines, so
each word's timing is spread over its line by syllables. No lyrics for a song,
nothing shows and the visualizer takes the space back. The lookup sends that
song's artist, title, album and length, and nothing else.

## Themes

Switch your Omarchy theme and both players follow it. Behind everything, a
faint OMAPANDORA in the font of the Omarchy logo repeats in diagonal rows, in
the theme's accent color, so it changes with the theme too. Each row is the
same theme, full player on the left and mini player on the right.

| Full player | Mini player |
| --- | --- |
| ![Full player, theme 1](docs/screenshots/ThemeChange1.png) | ![Mini player, theme 1](docs/screenshots/MiniTheme1.png) |
| ![Full player, theme 2](docs/screenshots/ThemeChange2.png) | ![Mini player, theme 2](docs/screenshots/MiniTheme2.png) |
| ![Full player, theme 3](docs/screenshots/ThemeChange3.png) | ![Mini player, theme 3](docs/screenshots/MiniTheme3.png) |
| ![Full player, theme 4](docs/screenshots/ThemeChange4.png) | ![Mini player, theme 4](docs/screenshots/MiniTheme4.png) |

## Install

You need [Omarchy](https://omarchy.org) 4, a Pandora account, and two programs:

- [**Pithos**](https://github.com/pithos/pithos) ([website](https://pithos.github.io/)):
  the Pandora player that logs in and plays the music.
- [**cava**](https://github.com/karlstav/cava): the audio visualizer behind the
  bouncing bars in Now Playing.

```bash
omarchy pkg add cava
omarchy pkg aur add pithos
```

Pithos is only in the AUR, not the official Arch repos, so it installs with
`omarchy pkg aur add`. Both commands skip anything already installed.

Then add the plugin:

```bash
omarchy plugin add https://github.com/Dankestrick/OmaPandora.git --enable
```

That clones into `~/.config/omarchy/plugins/io.github.dankestrick.omapandora/`
and places the widget on the **left** of the bar (after workspaces). To move
it:

```bash
omarchy bar move io.github.dankestrick.omapandora --section left
```

Do not symlink this git checkout into the plugins folder. Omarchy rejects a
plugin tree that is a symlink. Full walkthrough: [docs/install.md](docs/install.md).

## First run

1. Click the music-note on the bar.
2. If nothing is connected, open **Pithos** from the plugin (Settings / Open
   Pithos) and sign in with your Pandora account once. The password stays in
   the desktop keyring.
3. After that, control everything from OmaPandora. Pithos stays in the
   background while you listen.

Pithos is not started at login. It starts when you open OmaPandora.

If the Pithos window keeps popping up, add the window rule in
[docs/install.md](docs/install.md#4-optional-window-rules) to keep it out of sight.

## Use

| Action | What happens |
| --- | --- |
| Left-click the bar icon | Toggle the mini player (or the full player if the mini player is turned off) |
| Right-click the bar icon | Open the full player |
| Middle-click the bar icon | Play or pause |
| Scroll down on the bar icon | Next song |
| **X** on the player | Stop the song and close OmaPandora (quits Pithos only if OmaPandora started it) |
| Bar icon while music is playing | Hide or show the UI; the song keeps going |

The full player opens on the monitor your mouse is on.

The full window has **My list** (pins), **Your stations**, and the big player
(art, cava visualizer, volume). Pandora has no previous-track or seek.

Pinned stations are stored in `~/.config/omarchy/omapandora-pins.json`,
outside the plugin folder, so updates do not wipe them.

## Bar settings

| Setting | Key | Default | What it does |
| --- | --- | --- | --- |
| Open mini-player from bar | `showMiniPlayer` | On | Off makes left-click open the full player |
| Show track title in bar | `showTrackTitle` | On | Song title next to the icon |
| Show artist name in bar | `showArtistName` | Off | Artist next to the title |
| Show paused track in bar | `showPausedTrack` | On | Keep the title up while paused |
| Scroll long bar text | `scrollBarText` | Off | Scroll titles that do not fit |
| Maximum bar text width | `maxBarTextWidth` | 240 | 160 to 560 px, or 0 for unlimited |

Change one from a terminal:

```bash
omarchy bar set io.github.dankestrick.omapandora showArtistName On
```

## Keybinds

OmaPandora answers these commands from anywhere, so you can bind them to keys:

```bash
omarchy-shell io.github.dankestrick.omapandora.player playPause
omarchy-shell io.github.dankestrick.omapandora.player next
omarchy-shell io.github.dankestrick.omapandora.player love              # thumbs up, or undo it
omarchy-shell io.github.dankestrick.omapandora.player toggleMiniPlayer
omarchy-shell io.github.dankestrick.omapandora.player toggleFullPlayer
```

Example for `~/.config/hypr/bindings.lua` (pick any keys that are free):

```lua
o.bind("SUPER + ALT + P", "Pandora play/pause", "omarchy-shell -q io.github.dankestrick.omapandora.player playPause")
o.bind("SUPER + ALT + N", "Pandora next song", "omarchy-shell -q io.github.dankestrick.omapandora.player next")
o.bind("SUPER + ALT + L", "Pandora thumbs up", "omarchy-shell -q io.github.dankestrick.omapandora.player love")
```

## Keyboard

`Ctrl+/` opens the same list inside the player.

| Shortcut | Action |
| --- | --- |
| `Tab` / `F6` | My list → Your stations → big player |
| `↑` / `↓` | Highlight inside the current group (wraps) |
| `Enter` | Play the highlighted station |
| `C` | Pin or unpin |
| `Space` | Play or pause |
| `Ctrl+Right` | Next song |
| `Ctrl+Up` / `Ctrl+Down` | Volume |
| `M` | Mute |
| `/` or `Ctrl+F` | Search stations |
| `Ctrl+/` | Shortcut list |
| `Esc` | Close the window (music keeps going unless you use **X**) |

## Troubleshooting

Something not working? See [docs/troubleshooting.md](docs/troubleshooting.md).

## Permissions and safety

- No sudo or pkexec is required.
- Network: only for lyrics, and only when Lyrics is on (it ships off) and the
  full player is open. Turning Lyrics off or closing the player stops the
  lookup. For each new song while that's on, `helpers/lyrics` makes up to two
  HTTPS requests to lrclib.net with the artist, title, album and song length
  (nothing else, no account, no cookies). Each request has an 8 second limit,
  a 4 MB size limit and no redirects, and at most 200 KB of lyrics comes back
  to the shell. The player keeps at most 400 lines of that, and shows the words
  as plain text. Pithos talks to Pandora and downloads the album art into its
  own cache; OmaPandora only shows those local files.
- Programs it runs: Pithos (`/usr/bin/pithos`, only if it isn't already
  running), cava for the visualizer, curl and jq for the lyrics lookup, and hyprctl to move its own player window
  to the monitor under the mouse. Every helper and hyprctl run has a time
  limit.
- Files it writes: `~/.config/omarchy/omapandora-pins.json` (your pinned
  stations, private to you, mode 0600),
  `~/.config/omarchy/omapandora-window.json` (tile/float and Lyrics on/off)
  and the Pithos PID file in the
  owner-only `$XDG_RUNTIME_DIR/omapandora/`. The visualizer's cava config is
  piped to cava, never written to disk.
- It stops only the cava it started for its own visualizer. A cava you run
  yourself keeps running.
- Close (X) pauses Pandora. It quits Pithos only if OmaPandora started it; a
  Pithos you opened yourself is only paused.
- `scripts/install.sh` and `scripts/uninstall.sh` are optional developer
  scripts; see [Development](#development).

## Remove

```bash
omarchy plugin remove io.github.dankestrick.omapandora --yes
```

That removes the plugin files and the bar widget. It does **not** uninstall
pithos or cava, and it does **not** delete your pins.

```bash
rm -f ~/.config/omarchy/omapandora-pins.json   # optional
rm -f ~/.config/omarchy/omapandora-window.json # optional
gdbus call --session --dest org.mpris.MediaPlayer2.io.github.Pithos --object-path /org/mpris/MediaPlayer2 --method org.mpris.MediaPlayer2.Quit  # quit Pithos if it is still running
omarchy pkg drop pithos cava                    # only if nothing else needs them
```

From a git checkout you can also run `./scripts/uninstall.sh`, which calls
the same `omarchy plugin remove`. Details: [docs/uninstall.md](docs/uninstall.md).

## Development

`scripts/install.sh` copies `manifest.json`, `qml/`, and `helpers/` into the
live plugin directory. Use it while hacking, not as the public install. It only
replaces a folder it created itself that still holds exactly what it put there:
the `.omapandora-dev-install` marker lists each installed file with its SHA-256.
If the folder has any other file, a changed file, or came from
`omarchy plugin add`, it stops without changing anything; run
`omarchy plugin remove io.github.dankestrick.omapandora` first.

```bash
git clone https://github.com/Dankestrick/OmaPandora.git
cd OmaPandora
./scripts/install.sh
omarchy restart shell
./scripts/validate.sh
```

Where new files belong: [LAYOUT.md](LAYOUT.md). More guides: [docs/README.md](docs/README.md).

## Credits

OmaPandora is built on [OmaSpotify](https://github.com/jeremylanger/omaspotify).
Its players, controls, and bar widget were the starting point and a big
inspiration for this project. Thanks to the OmaSpotify contributors for their
great work.

## License

[MIT](LICENSE) © 2026 Dankestrick. Includes code from
[OmaSpotify](https://github.com/jeremylanger/omaspotify), MIT © 2026 OmaSpotify contributors.
