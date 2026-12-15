<p align="center">
  <img src="assets/icon.svg" width="128" height="128" alt="FastQR icon">
</p>

<h1 align="center">FastQR</h1>

<p align="center">
  <b>QR codes on a keyboard shortcut for macOS and Windows.</b><br>
  Text or a link on the clipboard turns into a QR code, and a second shortcut reads a code from the screen.
</p>

<p align="center">
  <a href="https://github.com/SmileyyPK/FastQR/releases/latest"><img src="https://img.shields.io/github/v/release/SmileyyPK/FastQR?label=release&color=ff2a3d" alt="Latest release"></a>
  <img src="https://img.shields.io/badge/macOS-14%2B-111?logo=apple" alt="macOS 14+">
  <img src="https://img.shields.io/badge/Windows-10%20%7C%2011-0078D6?logo=windows&logoColor=white" alt="Windows 10 and 11">
  <img src="https://img.shields.io/badge/Swift-5-F05138?logo=swift&logoColor=white" alt="Swift">
  <img src="https://img.shields.io/badge/Python-3.12-3776AB?logo=python&logoColor=white" alt="Python">
  <img src="https://img.shields.io/badge/Apple%20Silicon%20%2B%20Intel-universal-333" alt="Apple Silicon and Intel">
  <img src="https://img.shields.io/badge/internet-not%20needed-2ea043" alt="Works offline">
  <a href="https://github.com/SmileyyPK/FastQR/actions/workflows/tests.yml"><img src="https://github.com/SmileyyPK/FastQR/actions/workflows/tests.yml/badge.svg" alt="Tests"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-blue" alt="MIT license"></a>
</p>

<p align="center">
  <a href="https://smileyypk.github.io/"><b>smileyypk.github.io</b></a> · all my apps in one place<br>
  <sub>Formerly “QR w sekundę”.</sub>
</p>

---

## At a glance

| macOS | Windows | What happens |
|:---:|:---:|---|
| **⌃⌥Q** | **Ctrl+Alt+Q** | Text or a link on the clipboard **instantly** becomes a QR code in a small window in the middle of the screen. Copy it as an image or save it as PNG. |
| **⌃⌥S** | **Ctrl+Alt+W** | The app **looks for a QR code on the screen** and reads it. The text goes to the clipboard, and a link opens with one click. |

On a Mac the app lives in the menu bar, on Windows in the system tray next to the clock. It creates
and reads codes without internet and collects no data. Both versions look and work the same; the
differences are listed in [Windows version](#-windows-version). The interface is in English by default,
Polish is one click away in Settings.

## Table of contents

- [Features](#-features)
- [Download](#-download)
- [First launch](#first-launch)
- [Windows version](#-windows-version)
- [How to use](#how-to-use)
  - [Creating a code from the clipboard](#creating-a-code-from-the-clipboard)
  - [Scanning a code on the screen](#scanning-a-code-on-the-screen)
  - [Menu bar menu](#menu-bar-menu)
- [Keyboard shortcuts](#keyboard-shortcuts)
- [Settings](#settings)
- [How much text fits in a QR code](#how-much-text-fits-in-a-qr-code)
- [Privacy and security](#privacy-and-security)
- [Troubleshooting](#troubleshooting)
- [Build from source](#build-from-source)
- [Architecture](#architecture)
- [Releasing a new version](#releasing-a-new-version)
- [Uninstall](#uninstall)
- [License](#license)

## ✨ Features

**Creating codes**

- ⚡ **One shortcut, a ready code.** Copy a link, press ⌃⌥Q and the code is on the screen.
- ✏️ **Live editing.** Fix the text in the window and the code changes with every letter.
- ⌨️ **Code from typed text.** When the clipboard is empty, type the text right in the window.
- 📋 **Copy Image.** A PNG of about 1000 × 1000 px with sharp edges (no blur), ready to paste
  into Messages, Mail, Keynote, Canva or Word.
- 💾 **Save PNG…** to a folder of your choice.
- 🖱️ **Drag and drop.** Drag the code into Finder, Mail or a chat and it becomes a `qr-code.png` file.
- 🔤 **Any characters and emoji** work, including Polish letters (the code stores text as UTF-8).
- 🛡️ **Selectable error correction** (L, M, Q, H), so the code can be read even when partly covered.

**Scanning codes**

- 🔍 **The whole screen at once.** Finds codes on every monitor, at full resolution.
- 🔬 **Small codes too.** On large screens (e.g. 5K) it also searches four parts of the screen.
- 🧾 **Several codes at once.** Shows all of them, without duplicates, from the top of the screen.
- 🧠 **Recognizes the content:** link, e-mail, phone, Wi-Fi network or plain text.
- 📶 **Wi-Fi:** shows the network name, password and security; the password has its own copy button.
- 📋 **Automatic copy.** When there is exactly one code on the screen, its text goes straight to the clipboard.

**Comfort**

- 🪟 **A window like Spotlight.** It doesn't steal focus from the app you work in. Esc or a click outside closes it.
- 🎛️ **Custom shortcuts**, recorded with a single key press.
- 🚀 **Launch at login** with one switch.
- 🌐 **English or Polish.** English by default; switch to Polski in **Settings → System → Language**.
  The change applies immediately.
- 🔔 **Update notice.** At launch and once a day it checks GitHub for a new version and shows a
  window with an **Update now** button: FastQR downloads it, checks it, replaces itself and opens again.
  Manually: **Check for Updates…** in the menu.
- 🌑 **Black-and-red look** like the website [smileyypk.github.io](https://smileyypk.github.io).

## 📥 Download

The ready app (no Xcode needed) is in [Releases](https://github.com/SmileyyPK/FastQR/releases/latest)
and on [smileyypk.github.io](https://smileyypk.github.io):

| System | File |
|---|---|
| macOS 14 Sonoma or newer (Apple Silicon and Intel) | [FastQR-macOS.zip](https://github.com/SmileyyPK/FastQR/releases/latest/download/FastQR-macOS.zip) |
| Windows 10 and 11 (64-bit) | [FastQR-Windows.exe](https://github.com/SmileyyPK/FastQR/releases/latest/download/FastQR-Windows.exe) |

**macOS:**

1. Download and unzip `FastQR-macOS.zip`.
2. Drag `FastQR.app` to the **Applications** folder.
3. Launch the app (see below for what to do on first launch).

**Windows:** download `FastQR-Windows.exe` and run it. It is a single file with no installer. You can
move it anywhere, e.g. to `Documents\Programs`, and turn on starting with Windows in Settings.

## First launch

On a Mac (Windows: see [Windows version](#-windows-version)):

1. **macOS warning.** The app is not signed with a paid Apple certificate, so the first time macOS
   won't open it. Go to **System Settings → Privacy & Security**, scroll down and click **Open Anyway**.
2. **Welcome.** A window with the two shortcuts appears in the middle of the screen. A QR code icon
   shows up in the menu bar next to the clock.
3. **Screen recording permission** (only for scanning). On the first ⌃⌥S macOS asks for permission,
   and the app shows an **Open Settings** button that leads straight to the right list:
   **Privacy & Security → Screen & System Audio Recording**. Turn on **FastQR** there,
   then click **Relaunch** in the app's window. macOS sees the new permission only after a relaunch.

> Creating codes from the clipboard (⌃⌥Q) works right away and needs no permissions.

## 🪟 Windows version

The same app, written in Python (folder [`windows/`](windows)), with the same look, windows and
Settings as on the Mac.

**First launch.** The program is not signed with a paid certificate, so Windows may show a blue
**“Windows protected your PC”** window. Click **More info → Run anyway**.
Then the welcome window appears and the FastQR icon goes to the system tray next to the clock (sometimes
hidden under the **^** arrow; drag it onto the taskbar to keep it always visible).

| Action | Shortcut | Where |
|---|---|---|
| QR code from clipboard | **Ctrl+Alt+Q** | everywhere |
| Scan screen | **Ctrl+Alt+W** | everywhere |
| Close the window | **Esc** | in the window |

**Why Ctrl+Alt+W and not S like on the Mac?** On a Polish keyboard Ctrl+Alt works like the right Alt,
so Ctrl+Alt+S types “ś”. A shortcut on that letter would take a Polish character away. For the same
reason, when recording a shortcut FastQR refuses Ctrl+Alt + A, C, E, L, N, O, S, X, Z and tells you what to do.

**How it differs from the Mac version:**

| | macOS | Windows |
|---|---|---|
| Where the icon is | menu bar | system tray (next to the clock) |
| Screenshot permission | must be turned on in System Settings | not needed |
| Dragging the code into another app | ✓ | – (use “Copy image” and “Save PNG…”) |
| Reading codes | Vision (Apple) | [zxing-cpp](https://github.com/zxing-cpp/zxing-cpp) |
| Autostart | Login Items | `Run` key in the user registry |
| Settings | `UserDefaults` | `%APPDATA%\FastQR\settings.json` |

A copied code goes to the clipboard both as an image (Paint, Word, messengers) and as PNG
(browsers), so you can paste it practically anywhere. Only one copy of the program can run at a time.

## How to use

### Creating a code from the clipboard

1. Copy text or a link (⌘C), e.g. a page address from the browser.
2. Press **⌃⌥Q**.
3. A window with the code appears in the middle of the screen. Below the code is a text field, and
   below it a line saying what is in the code, e.g. `Link · 28 characters · correction M`.
4. Choose what's next:

| Action | What it does |
|---|---|
| **Copy Image** | Copies the code to the clipboard as PNG (and TIFF for older apps). Paste it with ⌘V. |
| **Save PNG…** | Opens a save dialog; the default name is `qr-code.png`. |
| **Dragging the code** | Drops a `qr-code.png` file wherever you release it. |
| **Editing the text** | The code updates as you type. |
| **Esc / click outside / ✕** | Closes the window. |

Note: **Copy Image** replaces the clipboard contents with the code image.

What if…

- **there is no text on the clipboard** (e.g. an image or a file)? The window opens with an empty field
  and a hint to type the text.
- **the text is too long?** Instead of a code you see how many bytes the text has and how many fit.
  Shorten the text or pick a lower correction in Settings (see [How much text fits in a QR code](#how-much-text-fits-in-a-qr-code)).
- **the clipboard holds a file from Finder?** The file path is not turned into a code, because it would
  be useless on another device anyway.

Spaces and new lines at the start and end of the copied text are removed.

In Polish the file name is `kod-qr.png`.

### Scanning a code on the screen

1. Make the QR code visible on the screen: on a web page, in a PDF, a photo, a message,
   a presentation or an app.
2. Press **⌃⌥S**.
3. The window shows every code found. When there is exactly one, its text is already on the clipboard
   (the label **Copied to clipboard ✓**).

What the app recognizes and which buttons it offers:

| Kind | Example content | Buttons |
|---|---|---|
| **Link** | `https://github.com/SmileyyPK` | **Open Link**, **Copy** |
| **E-mail** | `mailto:someone@example.com?subject=Hi` | **Write E-mail**, **Copy** |
| **Phone** | `tel:+48123456789` | **Call**, **Copy** |
| **Wi-Fi** | `WIFI:S:Home;T:WPA;P:secret123;;` | **Copy Password**, **Copy All** |
| **Text** | anything else | **Copy** |

- For Wi-Fi the window shows the **network**, **password**, the **security** type and whether the network is hidden.
- You can also select text in the window with the mouse and copy just a part.
- When there is no code, you get a hint and a **Scan Again** button.
- The app reads **QR** and **Micro QR** codes.

### Menu bar menu

Click the QR code icon next to the clock:

| Item | What it does |
|---|---|
| **QR Code from Clipboard** | same as ⌃⌥Q |
| **QR Code from Typed Text…** | an empty window where you type the text |
| **Scan QR Code on Screen** | same as ⌃⌥S |
| **Settings…** | the settings window (⌘, while the menu is open) |
| **Check for Updates…** | asks GitHub for a new version; when there is one, the item becomes **Update to … now** |
| **Quit** | quits the app |

## Keyboard shortcuts

| Action | Default | Where it works |
|---|:---:|---|
| QR code from clipboard | **⌃⌥Q** (Control + Option + Q) | everywhere |
| Scan QR code on screen | **⌃⌥S** (Control + Option + S) | everywhere |
| Close the window | **Esc** | in the app's window |
| Close Settings | **⌘W** | in the Settings window |

**Changing a shortcut:** Settings → **Shortcuts** → click the shortcut field → press a new combination.
Esc cancels recording, **✕** turns the shortcut off, and **Defaults** restores ⌃⌥Q and ⌃⌥S.

Rules:

- A shortcut needs **at least two modifier keys**, including ⌃, ⌥ or ⌘, e.g. ⌃⌥, ⇧⌘, ⌃⇧.
  This way it doesn't block normal typing: on a Polish keyboard ⌥A is “ą”, and ⇧A is a capital “A”.
- **F1–F20** keys can be used alone, without modifiers.
- The two actions can't share a shortcut.
- When another app or the system already uses a shortcut, Settings show it in red below the field.

Shortcuts work in every app and **don't need** Accessibility or Input Monitoring permissions.

## Settings

Open them from the menu bar menu: **Settings…**. Changes are saved instantly.

| Section | Setting | Default | Description |
|---|---|:---:|---|
| 01 Shortcuts | QR Code from Clipboard | ⌃⌥Q | any combination following the rules above, or none |
| 01 Shortcuts | Scan QR Code on Screen | ⌃⌥S | as above |
| 02 Creating codes | Error correction | M · 15% | L, M, Q or H (see the table below) |
| 03 Screen scanning | Copy the read text to the clipboard | on | when there is exactly one code on the screen |
| 03 Screen scanning | Screen recording permission | — | shows whether permission is on; if not, gives a button to System Settings |
| 04 System | Language | English | **English** or **Polski**; applies immediately to the menu, windows and messages |
| 04 System | Launch at login | off | the app starts by itself after you log in |

On Windows the System section has **Start with Windows** instead of launch at login, and there is no
permission row (Windows doesn't need one). The language is stored as `"language": "en"` or `"pl"`
in `settings.json`; on a Mac in `UserDefaults` under the `language` key. Without a saved choice
the app is in English.

**Started from [SmileyyHub](https://github.com/SmileyyPK/SmileyyHub).** The hub passes `--language en|pl`
(saved like the **Language** switch) and, for **Open full settings**, `--settings`: the Settings window opens
right after start. The same on macOS and Windows.

## How much text fits in a QR code

The higher the error correction, the larger the part of the code that may be covered, e.g. by a logo or
a paper fold, but the less text fits. Limits for the largest QR code (version 40):

| Correction | Recovers up to | Max bytes | When to pick |
|:---:|:---:|:---:|---|
| **L** | 7% of the code | 2953 | very long text, code only on screen |
| **M** (default) | 15% of the code | 2331 | almost always |
| **Q** | 25% of the code | 1663 | code for print |
| **H** | 30% of the code | 1273 | code on a sticker, poster, in rough conditions |

Plain letters, digits and link characters take **1 byte** each, Polish letters (ą, ę, ż…)
**2 bytes**, and emoji usually **4 bytes**.

In practice shorter text means a smaller, simpler code that is easier to read from a distance.
Short addresses work best for links.

## Privacy and security

- 🌐 **The only connection: the update check.** One request to `api.github.com` for the latest
  release, without any of your data. Creating and scanning codes works fully offline.
  Turn off automatic checks with the environment variable `SMILEYY_NO_UPDATE_CHECK=1`.
- 📸 **Screenshot only in memory.** It exists just while looking for the code, is not saved to disk
  and not sent anywhere. The app's own windows and the cursor are left out.
- 🔗 **Nothing opens by itself.** A link from a code opens only when you click the button, and only
  if it is `http`, `https`, `mailto` or `tel`. Other addresses (e.g. `file:` or addresses that launch apps)
  can only be copied.
- 🔐 **Minimal permissions.** No Accessibility and no Input Monitoring. Screen recording permission
  is needed only for scanning.
- 📂 **Settings** are stored locally: on a Mac in `UserDefaults` (`pl.smileyy.FastQR`),
  on Windows in `%APPDATA%\FastQR\settings.json`.

## Troubleshooting

<details>
<summary><b>The shortcut does nothing</b></summary>

- Check that the app is running: there should be a QR code icon in the menu bar.
- Open **Settings → Shortcuts**. If another app uses the shortcut, you'll see a red message there.
  Pick a different combination.
- Make sure the shortcut is not turned off (the field shows “none”).
</details>

<details>
<summary><b>“Screen recording permission needed” although the permission is on</b></summary>

- macOS sees a new permission only after the app is relaunched. Click **Relaunch**.
- The app is signed locally (ad hoc), so after installing a newer version macOS may not recognize it.
  Go to **Privacy & Security → Screen & System Audio Recording**, remove **FastQR** from the list
  (the “−” button), then turn the permission on again.
</details>

<details>
<summary><b>“No QR code on the screen”</b></summary>

- The code must be **fully visible** and not covered, also not by other windows.
- Zoom in on a very small or blurry code (⌘+ in the browser, zoom in Preview) and try again.
- A code on another desktop (Spaces) or in a minimized window is not on the screen, so it won't be found.
- QR and Micro QR codes are read. Other codes (e.g. barcodes, Data Matrix, Aztec) are skipped.
</details>

<details>
<summary><b>“Text too long”</b></summary>

A QR code has a length limit (see the [table](#how-much-text-fits-in-a-qr-code)). Shorten the text or pick
correction **L** in Settings.
</details>

<details>
<summary><b>I want the app in Polish (or back in English)</b></summary>

**Settings → 04 System → Language** → **Polski** or **English**. The menu, windows and messages
switch immediately; nothing needs a restart.
</details>

<details>
<summary><b>The app doesn't open after downloading</b></summary>

On the first launch go to **System Settings → Privacy & Security** and click **Open Anyway**.
If that doesn't help, remove the quarantine flag in Terminal:

```bash
xattr -dr com.apple.quarantine /Applications/FastQR.app
```
</details>

<details>
<summary><b>Error “resource fork, Finder information, or similar detritus not allowed” when building</b></summary>

The project folder is in iCloud Drive (Desktop or Documents) and the build output goes inside the
project. Use `./scripts/install.sh`, which builds in a temporary folder, or the default DerivedData.
</details>

<details>
<summary><b>“xcodebuild: error: tool 'xcodebuild' requires Xcode”</b></summary>

```bash
sudo xcode-select -s /Applications/Xcode.app
```
</details>

## Build from source

### macOS

**Requirements:** macOS 14+, **Xcode 15** or newer (tested on Xcode 26.1). No external
dependencies, no developer account.

**One command (recommended):**

```bash
git clone https://github.com/SmileyyPK/FastQR.git
cd FastQR
./scripts/install.sh
```

The script builds the Release version in a temporary folder, quits the running version, copies
`FastQR.app` to **Applications** (or to `~/Applications` without permissions) and launches it.

**In Xcode:** open `FastQR.xcodeproj`, choose the **FastQR** scheme and press **⌘R**.

**From the terminal:**

```bash
xcodebuild -project FastQR.xcodeproj -scheme FastQR -configuration Release build
```

**Tests** (⌘U in Xcode, or):

```bash
xcodebuild -project FastQR.xcodeproj -scheme FastQR -destination 'platform=macOS' test
```

The tests check:

- **generator:** finder patterns in the three right corners, capacity for each correction (the last byte
  fits, the next one doesn't), Polish letters counted as 2 bytes, white margin and sharp modules in the PNG;
- **scanner:** a code made by the generator read back by Vision (links, Polish characters and emoji, Wi-Fi,
  long text with correction H), a small code on a fake 5K screen, several codes at once without duplicates;
- **content recognition:** links, e-mail, phone, Wi-Fi with `\;` and `\:`, rejecting
  unsafe addresses (`file:`, `javascript:` and the like);
- **clipboard:** trimming spaces, skipping files from disk, copying PNG;
- **shortcuts:** recording rules, key names, saving in settings (also a disabled shortcut);
- **translations:** English by default, every key in both languages, matching `{placeholders}`,
  Polish plural forms, the language setting saved and applied immediately.

### Windows version

**Requirements:** Python 3.12. The code and logic tests also run on a Mac, but global shortcuts, the tray,
the image clipboard and autostart are Windows-only.

```powershell
cd windows
py -3.12 -m venv .venv
.venv\Scripts\activate
pip install -r requirements-dev.txt
python -m fastqr            # run
python -m pytest            # tests
pip install pyinstaller
python packaging\build.py   # dist\upload\FastQR-Windows.exe
```

The Python tests check content recognition (the same cases as in Swift), creating codes and reading
them with the scanner (Polish characters, emoji, Wi-Fi, several codes on one “screen”), shortcut
recording rules (including Polish characters under Ctrl+Alt), saving settings, the translations
(every key in English and Polish, matching placeholders, language switch and its saved setting)
and opening every window. Building the `.exe` ends with a test of the packaged program: it reads a code
it made itself and checks that it has the fonts.

### Common

**The Xcode project** is generated from `project.yml` with [XcodeGen](https://github.com/yonaskolb/XcodeGen).
After adding new files: `xcodegen generate`.

**The icon** is made by a script (PNG for the app and SVG for the website):

```bash
swift scripts/make_icon.swift FastQR/Assets.xcassets/AppIcon.appiconset assets/icon.svg
```

## Architecture

```
FastQR/
├── App/
│   ├── FastQRApp.swift         // @main, MenuBarExtra (the menu bar menu)
│   └── AppModel.swift          // both actions, Settings, shortcut recording, welcome, screen permission
├── QR/
│   ├── QRGenerator.swift       // text → module grid → sharp PNG with margin
│   ├── QRDetector.swift        // Vision: finding codes in an image (+ four parts of the screen)
│   ├── ScreenScanner.swift     // ScreenCaptureKit: in-memory capture of every monitor
│   ├── Payload.swift           // link, e-mail, phone, Wi-Fi or text
│   └── Clipboard.swift         // reading text, writing text or PNG
├── Hotkeys/
│   ├── HotKeyCenter.swift      // global shortcuts (Carbon RegisterEventHotKey)
│   └── Shortcut.swift          // shortcut model, key names, recording rules
├── Panels/
│   ├── PanelController.swift   // floating window like Spotlight (NSPanel)
│   ├── GeneratorView.swift     // the code window
│   └── ScanResultView.swift    // scan result and messages
├── Settings/
│   ├── SettingsStore.swift     // settings in UserDefaults (including the language)
│   ├── SettingsView.swift      // the Settings window
│   └── ShortcutRecorder.swift  // field for recording a shortcut
├── Support/                    // theme, website-style controls, L10n (English/Polish texts),
│                               // UpdateChecker (updates from GitHub), SelfUpdater (one-click update)
└── Resources/Fonts/            // Space Grotesk and JetBrains Mono (OFL)
```

**Creating a code.** `CIQRCodeGenerator` (Core Image) gets the text as UTF-8 and the chosen correction.
Its output (1 pixel = 1 module) is turned into a module grid and then redrawn with a whole number of
pixels per module and a 4-module margin, as the standard requires. That's why the code is sharp at any
size and readers find it easily. The length is checked before generating, so text that is too long gives
a clear message instead of an empty image.

**Scanning.** `SCScreenshotManager` (ScreenCaptureKit) captures every monitor at full resolution
(the one with the cursor first), without the cursor and without the app's own windows.
`VNDetectBarcodesRequest` (Vision) looks for QR and Micro QR codes. When it finds nothing on the whole
screen, it also searches four overlapping parts, because shrinking an image from a 5K monitor could make
a small code disappear. Results have no duplicates and are ordered from the top of the screen.

**Shortcuts.** `RegisterEventHotKey` (Carbon) works in every app and needs no Accessibility
permission. While a new shortcut is being recorded, the old ones are briefly off, so the same shortcut
can be recorded again. Recording works only in the Settings window and ends when it closes.

**Windows.** `NSPanel` with `.nonactivatingPanel`, like Spotlight: it takes the keyboard but doesn't
activate the app, so after closing, focus goes straight back to the previous app. It appears on the
monitor with the cursor.

**Translations.** Every UI text has a key in `L10n.swift` (Swift) and `i18n.py` (Python), with the
same keys in English and Polish. The current language is observable, so SwiftUI views redraw as soon
as it changes; on Windows the Settings window is rebuilt and the tray menu reads its labels anew.

**The Windows version** (`windows/fastqr/`) has the same parts in Python:

```
windows/
├── fastqr/
│   ├── app.py              // both actions, windows, background scanning, welcome, language switch
│   ├── qr.py               // segno: text → module grid → sharp PNG with margin
│   ├── scanner.py          // mss: in-memory capture of every monitor; zxing-cpp: finding codes
│   ├── payload.py          // link, e-mail, phone, Wi-Fi or text
│   ├── shortcut.py         // shortcut model (RegisterHotKey), key names, recording rules
│   ├── winsys.py           // WinAPI: global shortcuts, clipboard, autostart, single instance
│   ├── panels.py           // floating windows (customtkinter)
│   ├── settings_window.py  // the Settings window
│   ├── settings.py         // settings in JSON
│   ├── i18n.py             // English/Polish texts, t() and the current language
│   ├── tray.py             // tray icon (pystray)
│   ├── theme.py, fonts.py  // black-and-red theme and the website fonts
│   └── assets/             // icon and fonts
├── tests/                  // pytest
└── packaging/              // PyInstaller → FastQR-Windows.exe
```

Shortcuts use `RegisterHotKey` in their own thread with a message loop, and tray clicks and scan
results reach the windows through a queue, because Tk works in a single thread only.
The code window draws the image directly at the target pixel size, with a whole number of pixels
per module, so the code stays sharp at 125% or 150% display scaling.

**Content recognition.** `Payload` checks the start of the text (`http(s)://`, `mailto:`, `tel:`,
`WIFI:`). The Wi-Fi format is parsed with support for `\`-escaped characters (`\;`, `\:`, `\\`).

## Releasing a new version

The [`release.yml`](.github/workflows/release.yml) workflow in GitHub Actions runs the tests, builds a
**universal** Mac app (Apple Silicon + Intel) and the Windows `.exe`, and publishes
`FastQR-macOS.zip` and `FastQR-Windows.exe` in Releases:

```bash
git tag v1.0.1
git push --tags
```

The app's version number comes from the tag. A manual run (**Actions → release → Run workflow**)
only builds, without publishing.

## Uninstall

**macOS:**

1. Menu bar menu → **Quit**.
2. Delete `FastQR.app` from **Applications**.
3. Delete the settings:

   ```bash
   defaults delete pl.smileyy.FastQR
   ```

4. Optionally remove the app from **Privacy & Security → Screen & System Audio Recording**.

**Windows:**

1. Tray icon → **Quit** (if autostart was on, turn it off in Settings first).
2. Delete `FastQR-Windows.exe`.
3. Delete the settings folder: type `%APPDATA%\FastQR` in the Explorer address bar and delete the folder.

## License

[MIT](LICENSE): you may use, change and distribute this code as long as you keep the author notice.

The fonts [Space Grotesk](https://github.com/floriankarsten/space-grotesk) and
[JetBrains Mono](https://github.com/JetBrains/JetBrainsMono) are under the SIL Open Font License
(license files in `FastQR/Resources/Fonts` and `windows/fastqr/assets/fonts`).

---

<p align="center">Made by <a href="https://smileyypk.github.io">Smileyy</a> · more apps at <a href="https://smileyypk.github.io">smileyypk.github.io</a></p>
