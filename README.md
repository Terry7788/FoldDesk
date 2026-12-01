# FoldDesk

**Remote desktop for foldable phones, with a laptop mode.** The computer's screen on top, a real keyboard and a
trackpad below. FoldDesk is a fork of the open-source [RustDesk](https://github.com/rustdesk/rustdesk) Android app.
Everything RustDesk does still works; FoldDesk adds the laptop layouts.

FoldDesk is an independent community project. It is not made, endorsed or supported by the RustDesk team. Please
report FoldDesk problems [here](../../issues), not to RustDesk.

| Opened like a book | Turned on its side | Cover screen |
|---|---|---|
| ![Unfolded, opened like a book](folddesk/screenshots/unfolded-book.png) | ![Unfolded, crease across](folddesk/screenshots/unfolded-crease-across.png) | ![Cover screen](folddesk/screenshots/cover-screen.png) |

## Install

1. On the phone, download **[FoldDesk.apk](../../releases/latest/download/FoldDesk.apk)** (the latest release).
2. Open the downloaded file. Android asks once to allow installs from your browser or file manager: allow it.
3. On the computer you want to control, install the normal [RustDesk](https://rustdesk.com) and note its ID and
   password. FoldDesk connects to any RustDesk computer, exactly as the RustDesk app does.
4. Open FoldDesk, enter the computer's ID, connect. Laptop mode appears by itself.

It installs next to the official RustDesk app and does not replace it. Android (ARM64) only.

**Updates:** install [Obtainium](https://github.com/ImranR98/Obtainium), add this page's address, and it will offer
each new release. Or download the new APK from [Releases](../../releases) and open it.

## What laptop mode does

- **Three layouts, picked automatically:**
  - Unfolded, opened like a book: the picture on top, a low keyboard with the trackpad beside it.
  - Unfolded, turned on its side or half folded like a small laptop: the picture above the crease, keyboard and
    trackpad below it.
  - Cover screen (phone shut): the picture on top, a phone-style keyboard and a trackpad.
- **A full PC keyboard** when unfolded: number row, Tab, Caps, arrows, Del, and Ctrl / Win / Alt (Ctrl / Opt / Cmd
  when the computer is a Mac). Tap a modifier once for the next key, twice to lock it, or hold it.
- **Shortcut strip:** Esc, Copy, Paste, Undo, Switch app, Search, Screenshot. They send the right keys for
  Windows, macOS and Linux.
- **Fn** turns the number row into F1 to F12.
- **Trackpad:** one finger moves the pointer, tap to click, two-finger tap to right-click, two fingers to scroll,
  three-finger tap for the middle button, tap then drag to drag.
- **Trackpad position:** right of the keys, left of the keys, or below them.
- **The `…` key** on the strip opens the menu: disconnect, display settings, hide the keys, picture only, trackpad
  position, and when laptop mode shows (always, only when half folded, or never).

The cover screen keyboard has letters, and a `123` key for numbers, symbols, Tab, Del and the arrows.

Tested on a Galaxy Z Fold. Other foldables should work (the layouts follow what Android reports about the fold)
but have not been tried. Please open an issue with a screenshot if a layout looks wrong on yours.

## Optional: no black bars (Mac, advanced)

A computer's screen is rarely the shape of the space the phone has for it, so the picture has black bars. FoldDesk
can ask the computer to **reshape its screen to fit the phone**, which removes them. This needs a small helper on
the computer and is for people comfortable with a terminal:

- Helper for macOS: [`folddesk/vdisplay`](folddesk/vdisplay). Run `./install.sh` there.
- It only works when you connect **by IP address** (for example over [Tailscale](https://tailscale.com)), not by
  RustDesk ID.
- The helper has no password. It answers Tailscale addresses only; never expose its port (21120) to the internet.
- Then switch on "Fit computer screen to phone" in FoldDesk's `…` menu.

There is no helper for Windows or Linux yet.

## Build it yourself

FoldDesk builds like RustDesk's Android app: see [README-RUSTDESK.md](README-RUSTDESK.md) and
`flutter/build_android.sh`. The laptop mode code is in
[`flutter/lib/mobile/widgets/laptop_deck.dart`](flutter/lib/mobile/widgets/laptop_deck.dart) and the laptop parts of
[`flutter/lib/mobile/pages/remote_page.dart`](flutter/lib/mobile/pages/remote_page.dart). This branch is based on
RustDesk 1.5.3.

## Licence and credits

FoldDesk is free software under the [GNU AGPL v3](LICENCE), the same licence as RustDesk. All of RustDesk's code
and copyright notices are kept. "RustDesk" is a trademark of its owners and is used here only to say what FoldDesk
is based on and works with.

Thanks to the RustDesk team and contributors for the software this is built on.
