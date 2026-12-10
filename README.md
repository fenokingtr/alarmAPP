<div align="center">
  <h1>alarmAPP <kbd>v2.0</kbd></h1>
  <p><strong>Zero-Runtime Pure Bash CLI Alarm Utility for Termux, Linux &amp; macOS</strong></p>
  <p>
    <img src="https://img.shields.io/badge/Bash-Pure%20Shell-111114?style=for-the-badge&labelColor=17171c&logo=gnubash&logoColor=e11d48" alt="Pure Bash" />
    <img src="https://img.shields.io/badge/Termux-Android-111114?style=for-the-badge&labelColor=17171c&logo=android&logoColor=f4f4f6" alt="Termux" />
    <img src="https://img.shields.io/badge/Linux%20%7C%20macOS-Supported-111114?style=for-the-badge&labelColor=17171c&logo=linux&logoColor=f4f4f6" alt="Linux and macOS" />
    <img src="https://img.shields.io/badge/Audio-MPV-111114?style=for-the-badge&labelColor=17171c&logo=mpv&logoColor=f4f4f6" alt="MPV" />
    <a href="./LICENSE">
      <img src="https://img.shields.io/badge/License-MIT-e11d48?style=for-the-badge&labelColor=111114" alt="MIT License" />
    </a>
  </p>
</div>

---

**alarmAPP v2** is a lightweight, dependency-minimal pure Bash command-line alarm utility engineered for **Termux (Android)**, **Linux**, and **macOS**—featuring recursive multi-format music discovery, live countdowns, snooze, gradual volume fade-in, and a built-in synthetic fallback tone so you never miss an alarm.

---

## Highlights

- **Smart Audio Discovery**:
  - Automatically scans platform default music folders recursively and deduplicates symlinks (Termux: `Music`, `Download`, `Alarms`, `Ringtones`, `Audio`; Linux/macOS: `XDG_MUSIC_DIR`, `~/Music`, `~/Müzik`, `~/Downloads`).
  - Supports `.mp3`, `.m4a`, `.flac`, `.ogg`, `.opus`, `.wav`, `.aac`, `.wma`, `.webm`, `.m4b`, `.aiff`, `.alac`, and `.amr` (case-insensitive).
  - Safely handles filenames containing spaces, apostrophes, and Unicode/Turkish characters.
  - Supports custom folders (`-m`) or specific local files and YouTube/radio stream URLs (`-f`, with `yt-dlp`).
- **Fail-Safe Synthetic Fallback Tone**:
  - If no audio files are found, storage permission is missing, or a file/URL fails at ring time, `alarmAPP` automatically falls back to `mpv`'s built-in synthesized alarm tone (or terminal bell/vibration if `mpv` is unavailable).
- **Flexible Time Formats**:
  - Short clock syntax (`alarm 07:30`, `alarm 8:5`), relative timers (`alarm +30m`, `alarm +1h30m`, `alarm +45s`), and legacy flags (`alarm -s 08 -d 30`).
  - Automatically schedules for **tomorrow** if the target time has already passed today.
- **Modern Playback Controls**:
  - Clean single-line live countdown (`HH:MM:SS`).
  - Loops until dismissed (`--no-loop` optional), interactive **snooze**, **gradual fade-in**, custom volume (`-v`), and live track skip (`n`).
  - Native Termux integration: automatic `termux-wake-lock`, `termux-vibrate`, and `termux-notification`.
- **Persistent Config & Diagnostics**:
  - Save defaults (music directory, volume, snooze duration, fade-in) to `~/.config/alarmapp/config` with `--save-config`.
  - Inspect scanned folders & discovered tracks with `--scan`, or verify playback with `--test-sound`.

---

## Installation

```bash
git clone https://github.com/fenokingtr/alarmAPP.git
cd alarmAPP
./install.sh
```

- **Termux**: Installs `alarm` into `$PREFIX/bin` and automatically installs `mpv` if missing.
- **Linux / macOS**: Installs `alarm` into `~/.local/bin` (override with `./install.sh --prefix /usr/local/bin`).

### Uninstall
```bash
./install.sh --uninstall
```

### Termux Setup Tip
Grant Android shared storage access once so `alarmAPP` can scan `Music`, `Download`, etc.:
```bash
termux-setup-storage
```

Optional Termux API package for wake-lock, vibration, and Android notifications:
```bash
pkg install termux-api
```

---

## Usage Examples

```bash
# Set an alarm for 07:30 (random track, loops until dismissed)
alarm 07:30

# Single-digit hour/minute shorthand (08:05)
alarm 8:5

# Legacy flag syntax (backward compatible)
alarm -s 08 -d 30

# Relative countdown: 30 minutes from now
alarm +30m

# 1h 15m from now, 90% volume with a 10-second fade-in
alarm +1h15m -v 90 --fade 10

# Set a custom music folder and persist as default
alarm -m /storage/emulated/0/Download --save-config

# Play a specific audio file or YouTube/radio stream URL
alarm 08:00 -f ~/Music/favorite.flac
alarm 08:00 -f "https://www.youtube.com/watch?v=..."

# Ring directly with the built-in synthetic alarm tone
alarm 07:00 --tone

# Inspect scanned folders and discovered tracks
alarm --scan

# Run a 5-second audio playback test
alarm --test-sound
```

---

## Live Controls While Ringing

| Key | Action |
| :--- | :--- |
| `s` | Snooze alarm (default 5 min, configurable via `-z`) |
| `n` | Skip to another random track from your library |
| `q` or `Enter` | Dismiss alarm |

---

## Testing

```bash
./tests/test_alarm.sh
```

## License

MIT License — see [LICENSE](./LICENSE) for details.

---

<div align="center">
  <sub>Built by <a href="https://github.com/fenokingtr"><strong>Bedrettin Kökcü (FenoKingTR)</strong></a> · <a href="https://fenokingtr.xyz">fenokingtr.xyz</a></sub>
</div>
