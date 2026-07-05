# Genshin F Repeater

Tiny Windows utility that repeatedly sends the `F` key while Genshin Impact is the active foreground window.

It is built for one specific annoyance: long dialogue sequences where pressing `F` manually is faster than the built-in Auto-Play Story mode.

![App icon](assets/app-icon-256.png)

## What It Does

- Toggles repeated `F` key presses with `F8`.
- Requires Genshin Impact to be the active foreground window.
- Shows small non-focus-stealing status notifications.
- Requires a double `F9` press to exit, preventing accidental shutdown.
- Does not read memory, patch files, inject code, hook the game process, or interact with the network.

## Important Dialogue Behavior

In Genshin Impact, the `F` key does more than advance dialogue text.

If the game shows dialogue choices, repeated `F` presses can select the first available answer option. This is normal game behavior for the `F` key, not special logic in this tool.

Use the repeater only when you are fine with the first dialogue option being selected automatically. Turn it off with `F8` before a choice if you want to read or pick another answer.

## Download

For normal use, download the latest `GenshinFRepeater.exe` from GitHub Releases.

The compiled `.exe` includes the AutoHotkey runtime. Users do not need to install AutoHotkey to run the release binary.

## Antivirus Note

Some antivirus products may flag AutoHotkey-compiled executables heuristically, even when the source script is harmless. The full source code and build scripts are included so users can inspect the behavior and build the executable themselves.

## Usage

1. Start Genshin Impact.
2. Start `GenshinFRepeater.exe`.
3. Enter a dialogue.
4. Press `F8` to enable repeated `F`.
5. Press `F8` again to pause it.
6. Press `F9` once to arm exit.
7. Press `F9` again within about 2 seconds to close the app.

## Hotkeys

| Hotkey | Action |
| --- | --- |
| `F8` | Toggle repeated `F` on/off |
| `F9` | First press: ask for exit confirmation |
| `F9` again | Exit the app |

## Notifications

The app shows a small notification near the lower-right corner:

- `ON - sending F`
- `OFF - paused`
- `Press F9 again to exit`
- `EXIT - closing`

The notification window is click-through and should not steal focus from the game.

## Safety Model

This tool intentionally stays simple:

- foreground keyboard input only;
- no process injection;
- no memory reading or writing;
- no game file modifications;
- no screen recognition;
- no automation of combat, movement, banners, inventory, or account actions.

See [DISCLAIMER.md](DISCLAIMER.md) before using it.

## Build From Source

Requirements for building:

- Windows
- AutoHotkey v2
- Ahk2Exe compiler

Build:

```powershell
.\build.ps1
```

Output:

```text
GenshinFRepeater.exe
```

The build script automatically uses:

```text
assets\app-icon.ico
```

if it exists.

## Run From Source

If AutoHotkey v2 is installed, you can run the source script directly:

```powershell
AutoHotkey64.exe .\genshin-f-dialogue.ahk
```

## Configure Press Interval

The repeat interval is currently set in `genshin-f-dialogue.ahk`:

```ahk
intervalMs := 180
```

Lower values press `F` more often. Higher values press it less often.

Reasonable examples:

- `120` - faster
- `180` - default
- `250` - calmer

After changing the source, rebuild with:

```powershell
.\build.ps1
```

## Icon Assets

The selected app icon is based on the `05-auto-badge` variant.

Current icon files:

- `assets/app-icon-256.png`
- `assets/app-icon.ico`

Regenerate the selected icon:

```powershell
.\make-icon.ps1
```

Generate preview variants:

```powershell
.\make-icon-variants.ps1
```

Variant previews are written to:

```text
assets\icon-variants
```

## Russian Note

Утилита автоматически нажимает `F` только когда окно Genshin Impact активно. Важно: в диалогах `F` не только пролистывает реплику, но и выбирает первый вариант ответа, если игра показывает выбор. Отключайте повтор через `F8`, если хотите выбрать другой вариант вручную.

## License

MIT. See [LICENSE](LICENSE).
