# Installing FoldDesk, step by step

Two parts: **FoldDesk on the phone**, and the normal **RustDesk on the computer** you want to control. Allow ten
minutes the first time. Nothing here needs an account, Tailscale or a VPN.

- [Phone](#phone)
- [Windows computer](#windows-computer)
- [Mac](#mac)
- [Linux computer](#linux-computer)
- [Connecting](#connecting)
- [Problems and fixes](#problems-and-fixes)
- [Removing everything](#removing-everything)

## Phone

1. On the phone, open **https://github.com/Terry7788/FoldDesk** and tap **Download FoldDesk.apk** (or scan the QR
   code on that page from another screen).
2. Your browser may warn that the file "might be harmful". This appears for every app downloaded outside the Play
   Store. Tap **Download anyway**.
3. Open the downloaded file (tap the download notification, or find it in the Files app under Downloads).
4. The first time, Android says your browser is "not allowed to install unknown apps". Tap **Settings**, switch on
   **Allow from this source**, go back, and tap **Install**.
5. Play Protect may ask to scan the app, or say it does not recognise the developer. Scanning is fine. If it
   offers **Install anyway**, tap it.
6. Open FoldDesk. It asks for no permissions to control another computer. (It only asks for more if you later
   choose to share the phone's own screen, which is a RustDesk feature.)

FoldDesk installs next to the official RustDesk app and does not replace it. It needs a 64-bit ARM phone, which is
every Galaxy Z Fold and nearly every Android phone sold since 2017.

Want to be sure the file is genuine? See "Checking a download" in [SECURITY.md](../../SECURITY.md).

## Windows computer

**Easy way:** download
[FoldDesk-Windows-Setup.bat](https://github.com/Terry7788/FoldDesk/releases/latest/download/FoldDesk-Windows-Setup.bat)
and double-click it.

- Windows may show "Windows protected your PC". Click **More info**, then **Run anyway**. (The file is a three-line
  script, not a signed program. You can open it in Notepad to read it first.)
- A window opens and installs the official RustDesk using winget, Microsoft's own installer tool. Windows asks
  "Do you want to allow this app to make changes?": click **Yes**.
- RustDesk opens when it is done.

**By hand instead:** download RustDesk from [rustdesk.com](https://rustdesk.com) and run its installer. The result
is identical.

Then in RustDesk:

1. Click the **⋮** menu → **Settings** → **Security** → **Unlock security settings**.
2. Under Password, choose **Set permanent password** and type a long password.
3. Go back to the main window and note the **ID**.

## Mac

1. Open **Terminal** (press ⌘ Space, type `Terminal`, press Return).
2. Paste this line and press Return:

   ```
   curl -fsSL https://raw.githubusercontent.com/Terry7788/FoldDesk/folddesk/folddesk/install/mac.sh | bash
   ```

3. It downloads the official RustDesk from RustDesk's own releases, checks its signature, puts it in Applications
   and opens it. It does not ask for your Mac password.
4. It then offers an optional extra, the screen helper. Answer **n** unless you have read
   [SCREEN-HELPER.md](SCREEN-HELPER.md). You can add it later by running the same line again.

**By hand instead:** download RustDesk from [rustdesk.com](https://rustdesk.com) and drag it to Applications.

Then in RustDesk:

1. RustDesk shows two warnings, **Screen Recording** and **Accessibility**. Click **Configure** on each. System
   Settings opens: switch RustDesk on in the list (you will need your Mac password or Touch ID), then let RustDesk
   restart when it asks. Without Screen Recording the phone shows a black picture; without Accessibility the
   keyboard and trackpad do nothing.
2. **Settings** → **Security** → **Unlock security settings** → **Set permanent password**. Type a long password.
3. If you want to reach the Mac when nobody is logged in or after a restart, click **Install** on RustDesk's main
   window when it offers to install its service.
4. Note the **ID** on the main window.

## Linux computer

Install RustDesk from [rustdesk.com](https://rustdesk.com) or your distribution, set a permanent password in
Settings → Security, and note the ID. On Wayland, RustDesk's own limits apply (see RustDesk's documentation).

## Connecting

1. Open FoldDesk on the phone.
2. Type the computer's **ID** in the box at the top and tap the arrow.
3. Type the **password** you set. Tick "Remember password" if the phone is yours alone.
4. Laptop mode appears. Unfold the phone for the full keyboard.

Useful to know:

- **The `…` key** on the keyboard's top strip is the menu.
- **Laptop mode not wanted for a moment?** `…` → *Picture only*. The laptop icon in the blue bar brings it back.
- **Connecting without the internet:** on the same Wi-Fi, type the computer's local address (for example
  `192.168.1.20`) instead of the ID, after switching on *Enable direct IP access* in RustDesk → Settings →
  Security on the computer.

## Problems and fixes

| What you see | Fix |
|---|---|
| "App not installed" on the phone | An app with the same name but a different signature is already there (for example a build you made yourself). Uninstall it, then install again. |
| The download will not open | Open the **Files** app → Downloads → tap `FoldDesk.apk`. |
| "ID does not exist" | Check the digits. The computer must be on, awake and online, with RustDesk running. |
| "Wrong password" | It is the *permanent password* you set in RustDesk on the computer, not your computer login. |
| Black picture (Mac) | Screen Recording is not allowed for RustDesk: System Settings → Privacy & Security → Screen & System Audio Recording. Quit and reopen RustDesk after changing it. |
| Picture shows but keys and trackpad do nothing (Mac) | Accessibility is not allowed for RustDesk: System Settings → Privacy & Security → Accessibility. |
| Keys do nothing (Windows) on a "Run as administrator" window or the login screen | Install RustDesk's service: on RustDesk's main window click **Install**. |
| No laptop mode | `…` or the laptop icon in the blue bar → *Laptop mode: always*. A phone turned sideways, and tablets, use RustDesk's normal layout. |
| Keyboard is the wrong size after folding | Fold or unfold fully and wait a second; the layout follows what Android reports about the hinge. |
| Black bars around the picture | Normal: the computer's screen is a different shape from the space on the phone. [SCREEN-HELPER.md](SCREEN-HELPER.md) removes them on a Mac. |
| Connection is slow or blurry | `…` → *Display settings* → Image quality. On the same Wi-Fi, connect by local address instead of ID. |

Still stuck? [Open an issue](https://github.com/Terry7788/FoldDesk/issues) and say which phone, which computer and
what you see. Never post your RustDesk ID or password.

## Removing everything

- **Phone:** long-press the FoldDesk icon → Uninstall.
- **Windows:** Settings → Apps → RustDesk → Uninstall.
- **Mac:** quit RustDesk, drag it from Applications to the Bin, and remove it from the two Privacy & Security
  lists. If you installed the screen helper:
  `curl -fsSL https://raw.githubusercontent.com/Terry7788/FoldDesk/folddesk/folddesk/install/mac.sh | bash -s -- --remove-helper`
