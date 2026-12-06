# The screen helper: no black bars (optional, Mac only)

> **Experimental, and not in the released app.** The FoldDesk you download from Releases has this feature switched
> off: there is no menu entry for it and it never contacts a helper. This page is for developers who build the app
> themselves with `kLaptopScreenHelper = true` (in `flutter/lib/mobile/widgets/laptop_deck.dart`). It may become a
> normal feature later.

A Mac's screen is wide. The space FoldDesk has for it on a phone is usually not, so the picture is shown with
black bars. The **screen helper** is a small program on the Mac that changes the shape of the Mac's screen to
match the phone while you are connected, and puts it back afterwards. The whole desktop then fills the space.

You do not need it. FoldDesk works without it.

## Is it for you?

| Your set-up | Helper works? |
|---|---|
| Phone and Mac on the **same Wi-Fi or home network** | Yes |
| Phone and Mac joined by a **private network** (Tailscale, WireGuard, ZeroTier, a VPN into your home) | Yes |
| Phone on mobile data or another network, connecting **by RustDesk ID only** | **No.** The phone cannot reach the helper. Laptop mode still works, with bars. |
| Windows or Linux computer | Not yet. |

## What it does to the Mac

- **A Mac with no monitor** (a Mac mini used as a server): its stand-in 1920 × 1080 screen is replaced by a
  virtual one of the same size. Nothing looks different until the phone connects.
- **A Mac with a monitor or a MacBook:** a second, virtual screen is added next to your real one. macOS may move
  some windows to it. To see it from the phone, choose it in FoldDesk's `…` → Display settings.
  **This case has not been tested yet**: the helper was built and tested on a Mac mini with no monitor. Expect
  rough edges, and please report what you find.
- **While the phone is connected in laptop mode**, the virtual screen takes the shape of the phone's picture area
  (about a million pixels, for example 1290 × 774). macOS rearranges open windows each time the shape changes:
  when you connect, fold or unfold, turn the phone, or disconnect. The screen blinks for a moment each time.
- **Afterwards** it returns to 1920 × 1080, at once when you disconnect, or after 90 seconds if the phone simply
  vanishes.
- It is built from source on your Mac, runs as you (never as an administrator), and starts when you log in.

It uses an unofficial part of macOS (`CGVirtualDisplay`), the same one other virtual-display apps use. A macOS
update could stop it working. If it stops, your Mac's normal screen comes back by itself.

## Install

1. On the Mac, run
   `curl -fsSL https://raw.githubusercontent.com/Terry7788/FoldDesk/folddesk/folddesk/install/mac.sh | bash`
   and answer **y** when it offers the screen helper. (The script also installs RustDesk if it is missing.)
2. It prints something like:

   ```
   Screen helper is running.
     Address (same Wi-Fi):  192.168.1.20
     Key:                   k7m2p9qx
   ```

3. On the phone, connect to the Mac in FoldDesk, tap `…` → **Fit computer screen to phone**, type the address and
   the key, switch it on, and tap OK. FoldDesk remembers them for that computer.

The address is the Mac's address on the network you share with the phone. On Tailscale, use the Mac's Tailscale
address instead (the installer prints it too if Tailscale is running). If your router gives the Mac a new address
now and then, give it a fixed one in the router's settings, or use its name, for example `my-mac.local`.

To see the key again later: `cat ~/Library/Application\ Support/folddesk-vdisplay/key`

## Remove

```
curl -fsSL https://raw.githubusercontent.com/Terry7788/FoldDesk/folddesk/folddesk/install/mac.sh | bash -s -- --remove-helper
```

The screen blinks once and the Mac is exactly as it was.

## Safety, in short

- The helper can do one thing: change the size of the virtual screen. It cannot see the screen, type, or read
  files.
- It only answers addresses on private networks (your home network, Tailscale and similar) and ignores the
  internet. **Never forward port 21120 on your router.**
- Every request needs the key. After five wrong keys it stops listening to keys for a minute.
- Requests are not encrypted. Someone already on your network who can watch its traffic could learn the key and
  resize your screen. On a network you do not trust, leave the helper off.

The full list of risks is in [SECURITY.md](../../SECURITY.md).

## For developers: the requests

Plain HTTP on TCP port 21120.

| Request | Does |
|---|---|
| `GET /size?w=1290&h=774&k=KEY` | Make the screen this size (even numbers, 800–2560 × 600–1600). Also the phone's "still here". |
| `GET /home?k=KEY` | Back to 1920 × 1080. |
| `GET /?k=KEY` | Report the current size. |

Answers are `200` with a body like `1290x774`, `400` for a bad request, `403` for a wrong or missing key. The phone
repeats `/size` every 30 seconds; after 90 seconds without one the helper goes home by itself. A helper for
another system only has to answer these three requests the same way.
