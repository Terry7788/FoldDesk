<p align="center">
  <img src="folddesk/readme/hero.png" width="100%" alt="FoldDesk. Remote desktop for foldables: your computer's screen on top, a real keyboard and trackpad below. Open source, designed for Galaxy Z Fold 8, works on any Android device.">
</p>

<p align="center">
  <a href="../../releases/latest/download/FoldDesk.apk"><img src="folddesk/readme/download.png" width="345" alt="Download FoldDesk for Android"></a>
</p>

<p align="center">
  <a href="#install">Install</a> ·
  <a href="folddesk/docs/INSTALL.md">Step-by-step guide</a> ·
  <a href="SECURITY.md">Security</a> ·
  <a href="../../releases">All releases</a>
</p>

**Open source. Designed for Galaxy Z Fold 8 users, works on any Android device.**

FoldDesk is a remote desktop app with a **laptop mode**: the computer you are controlling fills the top of the
screen, and a real keyboard and trackpad sit below it. It is a fork of the open-source
[RustDesk](https://github.com/rustdesk/rustdesk) Android app, so it connects to any computer running RustDesk.

<p align="center">
  <img src="folddesk/readme/layouts.png" width="100%" alt="Three layouts, picked automatically. Opened like a book: full PC keyboard with the trackpad beside it. Turned on its side: screen above, keys below. Cover screen, or any phone: phone-style keys.">
</p>

## Install

<p align="center">
  <img src="folddesk/readme/steps.png" width="100%" alt="1. Phone: download FoldDesk, open the file, tap Install. 2. Computer: install RustDesk, set a password, note the ID. 3. Connect: type the ID; laptop mode starts by itself.">
</p>

No account, no sign-up, no VPN. About ten minutes.

### 1. Phone

<img src="folddesk/qr-apk.png" width="132" align="right" alt="QR code for the FoldDesk download">

**[Download FoldDesk.apk](../../releases/latest/download/FoldDesk.apk)**, or scan the code with the phone's
camera. Open the downloaded file and tap **Install**. The first time, Android asks you to allow installs from your
browser: allow it, go back, and tap Install again.

### 2. Computer

Install the official RustDesk on the computer you want to control. These links go straight to RustDesk's own
signed installers; FoldDesk puts nothing on your computer.

| Windows | Mac, Apple chip | Mac, Intel | Linux |
|:---:|:---:|:---:|:---:|
| **[Download](https://github.com/rustdesk/rustdesk/releases/download/1.5.3/rustdesk-1.5.3-x86_64.exe)** | **[Download](https://github.com/rustdesk/rustdesk/releases/download/1.5.3/rustdesk-1.5.3-aarch64.dmg)** | **[Download](https://github.com/rustdesk/rustdesk/releases/download/1.5.3/rustdesk-1.5.3-x86_64.dmg)** | [All downloads](https://github.com/rustdesk/rustdesk/releases/latest) |

Then, in RustDesk:

1. **Set a password:** Settings → Security → unlock → *Set permanent password*. Make it long.
2. **Mac only:** allow *Screen Recording* and *Accessibility* when RustDesk asks.
3. Note the **ID** on the main window.

### 3. Connect

Open FoldDesk, type the computer's **ID**, then the **password**. Laptop mode starts by itself.

Something not working? The **[step-by-step guide](folddesk/docs/INSTALL.md)** covers every prompt and the common
problems (black picture, keys not responding, wrong password).

## What you get

<p align="center">
  <img src="folddesk/readme/features.png" width="100%" alt="Full PC keyboard. Shortcut strip with Copy, Paste, Undo, Switch app, Search and Screenshot. Fn turns the number row into F1 to F12. A real trackpad: tap to click, two fingers to scroll or right-click, drag. Trackpad right, left or below the keys. One menu for the rest, under the … key.">
</p>

<details>
<summary><b>Every key and gesture</b></summary>

- **Modifiers** (Ctrl, Win/Opt, Alt/Cmd, Shift): tap once for the next key, twice to lock, or hold.
  The labels follow the computer: Ctrl / Opt / Cmd for a Mac, Ctrl / Win / Alt otherwise.
- **Shortcut strip:** Esc, Copy, Paste, Undo, Switch app, Search, Screenshot. Each sends the right keys for
  Windows, macOS or Linux.
- **Fn:** while it is on, the number row sends F1 to F12.
- **Trackpad:** one finger moves the pointer · tap to click · two-finger tap to right-click · two fingers to scroll ·
  three-finger tap for the middle button · tap, then touch again and move, to drag.
- **The `…` key:** disconnect, display settings, hide the keys, picture only, skins, simple keyboard, trackpad position, and when
  laptop mode shows (always, only when half folded, or never).
- **Skins** (`…` → Skins): dress the phone up as a small laptop, with a bezel round the screen, keys set into a
  tray and a touchpad on a palm rest. Graphite (dark), Chalk (off-white) and Aluminium (silver, phone-style keys),
  or no skin for the plain look in the pictures above. Graphite and Chalk add real left and right click buttons.
- **Cover screen keyboard:** letters, plus a `123` key for numbers, symbols, Tab, Del and the arrows.
- **Simple keyboard** (`…` → Simple keyboard): the same big phone-style keys on the unfolded screen, for when the
  full PC keyboard is more than you need. `…` → Full keyboard brings every key back.

</details>

**Good to know**

- The picture keeps the computer's own shape, so on most computers there are black bars beside or above it. The
  pictures on this page were taken on a foldable emulator with a test computer whose screen was sized to fit.
- Tablets, and phones turned sideways, get RustDesk's normal layout.
- Built and tested on a Galaxy Z Fold. Other foldables should work but have not been tried:
  [tell us](../../issues) how yours looks.

## Ways to connect

| | What you type | Needs |
|---|---|---|
| **By ID** (the default) | The computer's RustDesk ID | Internet on both. Works from anywhere; RustDesk's public servers introduce the two devices and RustDesk encrypts the session end to end. |
| **Same Wi-Fi** | The computer's local address, such as `192.168.1.20` | RustDesk → Settings → Security → *Enable direct IP access*. Nothing leaves your network. |
| **Private network** (Tailscale, WireGuard, …) | The computer's address on that network | The same setting. Private, and works away from home. |

You can also [run your own RustDesk server](https://rustdesk.com/docs/en/self-host/).

## Updates

FoldDesk does not update itself. Download the newest file from [Releases](../../releases) and open it, or let
[Obtainium](https://github.com/ImranR98/Obtainium) watch this page for you.

## Security

Remote desktop gives whoever has the ID and password full control of the computer, so use a long password.
**[SECURITY.md](SECURITY.md)** lists every risk we know of, how to check that a download is genuine, and how to
report a problem privately.

## For developers

FoldDesk builds like RustDesk's Android app ([README-RUSTDESK.md](README-RUSTDESK.md),
`flutter/build_android.sh`) and is based on RustDesk 1.5.3. The laptop mode lives in
[`laptop_deck.dart`](flutter/lib/mobile/widgets/laptop_deck.dart) and the laptop parts of
[`remote_page.dart`](flutter/lib/mobile/pages/remote_page.dart). Contributions are welcome:
[CONTRIBUTING.md](folddesk/docs/CONTRIBUTING.md).

## Licence and credits

Free software under the [GNU AGPL v3](LICENCE), the same licence as RustDesk, whose code and copyright notices are
all kept. Thanks to the RustDesk team and contributors.

FoldDesk is an independent community project. It is not made, endorsed or supported by RustDesk or Samsung;
"RustDesk" and "Galaxy Z Fold" are trademarks of their owners, used here only to say what FoldDesk is based on and
built for. Please report FoldDesk problems [here](../../issues), not to RustDesk.
