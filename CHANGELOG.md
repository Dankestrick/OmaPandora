# Changelog

## 0.1.6

- Lyrics lookups pass the song on stdin. The artist, title and album no longer
  go in any command line (the helper, `jq` or `curl`), so other users on the
  PC can't read them from the process list.

## 0.1.5

- Works with Omarchy 4.6 and Qt 6.12: every theme color now comes through
  `Commons.Color`, so Qt's own `Color` type can't hide the theme palette.

## 0.1.4

- Lyrics are off until you turn them on with the Lyrics switch in Now Playing
  (saved in `~/.config/omarchy/omapandora-window.json`). Nothing is sent to lrclib.net while it's off. Closing the full player, leaving the
  full player, or turning Lyrics off stops a lookup that's already running.
- The lyric ticker only builds the words around the one being sung, and a song
  is capped when it comes in (400 lines, 24 words a line, 2000 words).
- The full player opened from a keybind or another shell command goes to the
  monitor you're on, not the last one it used.

## 0.1.3

- Lyrics in the full player: songs with synced lyrics on lrclib.net show them
  in Now Playing. The words slide right to left under the album art and the
  word being sung drops down big in the middle, then floats back up. Word
  timing is spread over each line by syllables. The visualizer is shorter
  while lyrics show. Looked up only while the full player is open (see
  Permissions and safety in the README).
- Tile / float button in the full player's header: tile it with your windows
  or float it in the middle. Window moves use Hyprland's Lua dispatch.
- The full player follows Omarchy's window transparency switch: opaque paints
  it solid, transparent and glassy keep the 80% fill.

## 0.1.2

- New look: a faint OMAPANDORA, in the font of the Omarchy logo, repeats
  in diagonal rows behind the full player and the mini player. It uses the
  theme's accent color, so it changes with the theme.
- Fixed: the full player could get stuck open but treated as closed (no big
  album art, flat visualizer, Esc not closing, the bar icon opening the mini
  player on top). Moving the window to another monitor briefly hides it, and
  that hide was taken as a close. The window now moves only when it is on the
  wrong monitor, and a hide during the move no longer closes the player.
- `scripts/install.sh` only replaces a plugin folder it created itself. It no
  longer writes into or deletes files from an `omarchy plugin add` checkout or
  any other folder at the plugin path.
- `scripts/install.sh` also stops if its own folder has a file it did not
  install or a file changed since, so nothing you added there is deleted. It
  records each installed file's SHA-256 in `.omapandora-dev-install` and removes
  only those files from the old copy.
- Pinned stations: if `omapandora-pins.json` exists but can't be read, pinning
  is paused and the player says so, instead of replacing the file.
- `docs/uninstall.md` removes the plugin with `omarchy plugin remove` instead
  of `rm -rf`.
- Pins are saved by the helper as a private (0600) file, and it also refuses
  to replace a pins file it can't read.
- Album art loads only from Pithos's local cache (`file://`), with a size
  limit on every image; the shell never fetches art over the network.
- Pithos is started from `/usr/bin/pithos` instead of the first `pithos` on
  `$PATH`.
- Fixed: opening the player twice while Pithos was still starting could
  record the PID of a second copy that exits at once, so X only paused the
  Pithos OmaPandora had started. The helper no longer starts a second copy
  and records a PID only if that process keeps running.
- `cava-run` gives `pactl` a 3-second time limit, and pipes cava its config
  instead of writing a temp file, so a shell restart can't leave one behind.
- Docs: the command to quit Pithos uses its real bus name,
  `org.mpris.MediaPlayer2.io.github.Pithos`.
- `scripts/uninstall.sh` runs `omarchy plugin remove` once and shows its errors.

## 0.1.1

- The full player opens on the monitor your mouse is on, not always workspace 3.
- Scrolling on the bar icon skips to the next song while the mini player is open.
- README: bar clicks, bar settings, keybind commands, and troubleshooting.

## 0.1.0

- First public layout: `qml/`, `helpers/`, `docs/`, `scripts/`.
- Bar widget, mini player, full player, Pithos backend, cava visualizer.
