<p align="center">
  <img src="folddesk/readme/hero.png" width="100%" alt="FoldDesk. Remote desktop for foldables: your computer's screen on top, a real keyboard and trackpad below. Open source, designed for Galaxy Z Fold 8, works on any Android device.">
</p>

**Open source. Designed for Galaxy Z Fold 8 users, works on any Android device.**

FoldDesk is remote desktop with a **laptop mode**. It is a fork of the open-source
[RustDesk](https://github.com/rustdesk/rustdesk) Android app: everything RustDesk does still works, and FoldDesk
adds the laptop layouts.

<p align="center">
  <img src="folddesk/readme/layouts.png" width="100%" alt="Three layouts, picked automatically. Opened like a book: full PC keyboard with the trackpad beside it. Turned on its side: screen above, keys below. Cover screen, or any phone: phone-style keys.">
</p>

FoldDesk is an independent community project. It is not made, endorsed or supported by the RustDesk team. Report
FoldDesk problems [here](../../issues), not to RustDesk.

## Install in three steps

<p align="center">
  <img src="folddesk/readme/steps.svg" width="100%" alt="1. Phone: download FoldDesk, open the file, tap Install. 2. Computer: install RustDesk, set a password, note the ID. 3. Connect: type the ID; laptop mode starts by itself.">
</p>

You need two things: FoldDesk on the phone, and the normal RustDesk on the computer you want to control.
No account, no sign-up, no Tailscale or VPN needed.

### 1. On the phone

<img src="folddesk/qr-apk.png" width="150" align="right" alt="QR code for the FoldDesk download">

**[Download FoldDesk.apk](../../releases/latest/download/FoldDesk.apk)** (or scan the code with the phone's
camera), open the downloaded file, and tap **Install**. The first time, Android asks you to allow installs from
your browser: allow it, go back, tap Install again.

### 2. On the computer

Download the official RustDesk and run it. These links go straight to RustDesk's own installers, signed by
RustDesk; FoldDesk puts nothing on your computer.

| Computer | Download |
|---|---|
| **Windows** | **[RustDesk for Windows](https://github.com/rustdesk/rustdesk/releases/download/1.5.3/rustdesk-1.5.3-x86_64.exe)** |
| **Mac** (Apple chip: M1 or newer) | **[RustDesk for Mac](https://github.com/rustdesk/rustdesk/releases/download/1.5.3/rustdesk-1.5.3-aarch64.dmg)** |
| **Mac** (Intel) | **[RustDesk for Intel Mac](https://github.com/rustdesk/rustdesk/releases/download/1.5.3/rustdesk-1.5.3-x86_64.dmg)** |
| **Linux**, or a newer version | [All RustDesk downloads](https://github.com/rustdesk/rustdesk/releases/latest) |

Then, in RustDesk on the computer:

1. **Set a password:** Settings → Security → unlock → *Set permanent password*. Make it long.
2. **Mac only:** allow *Screen Recording* and *Accessibility* when RustDesk asks.
3. Note the **ID** on RustDesk's main window (nine or so digits).

### 3. Connect

Open FoldDesk on the phone, type the computer's **ID**, tap Connect, type the **password**. Laptop mode appears by
itself.

Stuck? The **[step-by-step guide](folddesk/docs/INSTALL.md)** describes every prompt you will see and fixes for
common problems.

## What laptop mode does

- **Three layouts, picked automatically:**
  - Unfolded, opened like a book: the picture on top, a low keyboard with the trackpad beside it.
  - Unfolded, turned on its side or half folded like a small laptop: the picture above, keyboard and trackpad below.
  - Cover screen, or any ordinary phone held upright: the picture on top, a phone-style keyboard and a trackpad.
- **A full PC keyboard** when unfolded: number row, Tab, Caps, arrows, Del, and Ctrl / Win / Alt (Ctrl / Opt / Cmd
  when the computer is a Mac). Tap a modifier once for the next key, twice to lock it, or hold it.
- **Shortcut strip:** Esc, Copy, Paste, Undo, Switch app, Search, Screenshot, sending the right keys for Windows,
  macOS and Linux.
- **Fn** turns the number row into F1 to F12.
- **Trackpad:** one finger moves the pointer, tap to click, two-finger tap to right-click, two fingers to scroll,
  three-finger tap for the middle button, tap then drag to drag.
- **Trackpad position:** right of the keys, left of the keys, or below them.
- **The `…` key** opens the menu: disconnect, display settings, hide the keys, picture only, trackpad position,
  and when laptop mode shows (always, only when half folded, or never).

The picture keeps the computer's own shape, so on most computers there are black bars beside or above it. (The
pictures at the top were taken on a foldable emulator, with a test computer whose screen was sized to fit.) (An experimental way to
remove them exists in this repository but is not part of the released app: see
[SCREEN-HELPER.md](folddesk/docs/SCREEN-HELPER.md).)

Tablets and phones turned sideways get RustDesk's normal layout.

## How the connection works (no Tailscale needed)

FoldDesk connects the way RustDesk does. You have three choices and can mix them:

| Way | What you type in FoldDesk | Needs | Notes |
|---|---|---|---|
| **By ID** (default) | The computer's RustDesk ID | Internet on both | Works from anywhere. RustDesk's public servers introduce the two devices; the session is end-to-end encrypted by RustDesk. |
| **Same Wi-Fi** | The computer's local address, e.g. `192.168.1.20` | RustDesk → Settings → Security → *Enable direct IP access* | Nothing leaves your home network. |
| **Private network (Tailscale, WireGuard, …)** | The computer's address on that network | The same setting as above | Private, and works away from home. |

You can also [run your own RustDesk server](https://rustdesk.com/docs/en/self-host/). FoldDesk has the same server
settings as RustDesk.

## Updates

Install [Obtainium](https://github.com/ImranR98/Obtainium), add this page's address, and it will offer each new
release. Or download the new APK from [Releases](../../releases) and open it: it updates in place.

## Security

Remote desktop software gives whoever has the ID and password full control of the computer. Please read
**[SECURITY.md](SECURITY.md)**: it lists every risk we know of in FoldDesk, how to check that a download is
genuine, and how to report a problem privately.

## Build it yourself

FoldDesk builds like RustDesk's Android app: see [README-RUSTDESK.md](README-RUSTDESK.md) and
`flutter/build_android.sh`. The laptop mode code is in
[`flutter/lib/mobile/widgets/laptop_deck.dart`](flutter/lib/mobile/widgets/laptop_deck.dart) and the laptop parts of
[`flutter/lib/mobile/pages/remote_page.dart`](flutter/lib/mobile/pages/remote_page.dart). This branch is based on
RustDesk 1.5.3. Contributions: see [CONTRIBUTING.md](folddesk/docs/CONTRIBUTING.md).

## Licence and credits

FoldDesk is free software under the [GNU AGPL v3](LICENCE), the same licence as RustDesk. All of RustDesk's code
and copyright notices are kept. "RustDesk" is a trademark of its owners and is used here only to say what FoldDesk
is based on and works with. "Galaxy Z Fold" is a trademark of Samsung; FoldDesk is not affiliated with Samsung.

Thanks to the RustDesk team and contributors for the software this is built on.
