# FoldDesk

**Open source. Designed for Galaxy Z Fold 8 users, works on any Android device.**

Remote desktop with a **laptop mode**: your computer's screen on top, a real keyboard and a trackpad below.
FoldDesk is a fork of the open-source [RustDesk](https://github.com/rustdesk/rustdesk) Android app. Everything
RustDesk does still works; FoldDesk adds the laptop layouts.

| Unfolded, opened like a book | Unfolded, turned on its side | Cover screen, or any phone |
|---|---|---|
| ![Unfolded, opened like a book](folddesk/screenshots/unfolded-book.png) | ![Unfolded, crease across](folddesk/screenshots/unfolded-crease-across.png) | ![Cover screen](folddesk/screenshots/cover-screen.png) |

FoldDesk is an independent community project. It is not made, endorsed or supported by the RustDesk team. Report
FoldDesk problems [here](../../issues), not to RustDesk.

## Install in three steps

You need two things: FoldDesk on the phone, and the normal RustDesk on the computer you want to control.
No account, no sign-up, no Tailscale or VPN needed.

### 1. On the phone

<img src="folddesk/qr-apk.png" width="150" align="right" alt="QR code for the FoldDesk download">

**[Download FoldDesk.apk](../../releases/latest/download/FoldDesk.apk)** (or scan the code with the phone's
camera), open the downloaded file, and tap **Install**. The first time, Android asks you to allow installs from
your browser: allow it, go back, tap Install again.

### 2. On the computer

Pick yours. Each one installs the official RustDesk and opens it.

| Computer | One step |
|---|---|
| **Windows** | Download **[FoldDesk-Windows-Setup.bat](../../releases/latest/download/FoldDesk-Windows-Setup.bat)** and double-click it. |
| **Mac** | Open the **Terminal** app, paste this line, press Return:<br>`curl -fsSL https://raw.githubusercontent.com/Terry7788/FoldDesk/folddesk/folddesk/install/mac.sh \| bash` |
| **Linux** | Install RustDesk from [rustdesk.com](https://rustdesk.com). |

Then, in RustDesk on the computer:

1. **Set a password:** Settings → Security → unlock → *Set permanent password*. Make it long.
2. **Mac only:** allow *Screen Recording* and *Accessibility* when RustDesk asks.
3. Note the **ID** on RustDesk's main window (nine or so digits).

Prefer to do it by hand? Installing RustDesk yourself from [rustdesk.com](https://rustdesk.com) gives exactly the
same result. The scripts are short: read them in [`folddesk/install`](folddesk/install) before running them.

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

## Optional: no black bars

A computer's screen is rarely the shape of the space the phone has for it, so the picture gets black bars.
FoldDesk can ask the computer to **reshape its screen to fit the phone**. This needs a small helper on the
computer and is optional.

| | |
|---|---|
| Works on | **Mac** today. Not Windows or Linux yet. |
| Works over | The same Wi-Fi, or a private network such as Tailscale. **Not** over the open internet. |
| Set-up | Answer **y** when the Mac set-up line above offers it. It prints an **address** and a **key**. In FoldDesk: `…` → *Fit computer screen to phone* → type them in. |

Read **[the screen helper guide](folddesk/docs/SCREEN-HELPER.md)** first: it explains what it changes on the Mac
and its risks.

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
