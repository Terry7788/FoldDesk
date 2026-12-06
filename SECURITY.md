# Security

FoldDesk is remote-control software. Anyone who has a computer's RustDesk ID and password can see and control
that computer. This page lists every security-relevant fact and risk we know of, so you can decide what to
install and how to set it up.

## Reporting a problem

Please report vulnerabilities **privately**: on this repository's **Security** tab choose **Report a
vulnerability**. Do not open a public issue for a security problem, and never post your RustDesk ID, password or
screen-helper key anywhere.

- A problem in **laptop mode, the screen helper, the install scripts or FoldDesk's builds** belongs here.
- A problem that also exists in **RustDesk itself** should go to the RustDesk project (see their security policy
  at https://github.com/rustdesk/rustdesk). Tell us too, so the fix reaches FoldDesk.

This is a volunteer project with no bug bounty and no guaranteed response time.

## What FoldDesk is, and is not

- FoldDesk is the RustDesk **Android client** plus laptop-mode screens. Connections, encryption, login and file
  transfer are RustDesk's code, unchanged.
- FoldDesk adds **no accounts, no analytics, no ads and no servers of its own**. It contacts only what RustDesk
  contacts (RustDesk's rendezvous and relay servers, or your own).
- RustDesk's "new version" banner is hidden in FoldDesk, because it leads to RustDesk's app, not this one. FoldDesk
  does not check for its own updates: use the Releases page or Obtainium.
- The computer side is the **official RustDesk**, installed from RustDesk. FoldDesk does not ship or modify it.

## Known risks, most important first

### 1. Weak or reused RustDesk passwords

The permanent password is the only thing between the internet and your computer when you connect by ID.
Use a long, unique password. In RustDesk on the computer, also consider Settings → Security → *IP whitelisting*
or *2FA*. Turn RustDesk off on computers you do not need to reach.

### 2. FoldDesk follows RustDesk, with a delay

FoldDesk is based on **RustDesk 1.5.3**. Security fixes made in RustDesk after that reach FoldDesk only when this
fork is updated to a newer RustDesk. The readme always states which RustDesk version a release is based on. If
RustDesk announces a serious client-side vulnerability, use the official RustDesk app until FoldDesk catches up.

### 3. Installing an app from outside the Play Store

The APK is not reviewed by Google. You are trusting this repository and its maintainer. To limit that trust:

- Download only from this repository's Releases page.
- **Check the signature** (below). Android also refuses an update signed by anyone else.
- Releases are currently built on the maintainer's own computer, not by a public, reproducible build. The source
  for each release is the commit the release tag points to; you can build it yourself.

### 4. Connecting by ID uses RustDesk's public servers

By default the two devices find each other through RustDesk's public rendezvous server and may send traffic
through its relay. RustDesk encrypts the session end to end, so those servers should not be able to read it, but
they do learn that your devices are connecting, and you depend on them being up and honest. To avoid them, connect
by IP address on your own network, or run your own RustDesk server.

### 5. The screen helper (experimental, not in the released app)

The released app has this switched off and never contacts a helper. It is only relevant if you build the app
yourself with it enabled and install the helper. See [SCREEN-HELPER.md](folddesk/docs/SCREEN-HELPER.md).

- **What it can do:** change the size of one virtual screen on the Mac. It cannot capture the screen, send input,
  read files or run commands.
- **Who can reach it:** it listens on TCP port 21120 on every network interface and **drops** any client whose
  address is not private (10.0.0.0/8, 172.16.0.0/12, 192.168.0.0/16, 169.254.0.0/16, 100.64.0.0/10 which Tailscale
  uses, and the Mac itself). It does not listen on IPv6.
- **Authentication:** every request must carry the key made at install time (8 characters from a 31-character
  alphabet, about 40 bits). After five wrong keys it rejects all keys for 60 seconds, which limits guessing to
  roughly five tries a minute.
- **No encryption:** requests are plain HTTP. Anyone who can observe traffic between the phone and the Mac (a
  hostile device on the same Wi-Fi doing ARP spoofing, a compromised router) can read the key and then resize
  your screen, or replay requests. They gain nothing else. On a private overlay network such as Tailscale the
  traffic is encrypted by that network.
- **Nuisance, not takeover:** someone with the key can make the screen flicker and windows rearrange. That is the
  worst case.
- **Never expose port 21120 to the internet** (no router port forwarding). The address check would refuse
  internet clients, but a forwarding router can make them look local.
- **Private API:** it uses Apple's undocumented `CGVirtualDisplay`. It may break, or behave differently, after a
  macOS update.
- **Runs as you**, as a per-user launch agent. No administrator rights, no system files changed.
- **The phone side:** when "Fit computer screen to phone" is on, FoldDesk sends the wanted size and the key to the
  address you entered, every 30 seconds while connected in laptop mode. It is **off by default** and sends
  nothing until you enter an address. Entering the wrong address sends the key to that device.

### 6. Installing RustDesk on the computer

The readme links straight to RustDesk's own installers on RustDesk's GitHub releases. FoldDesk puts nothing on the
computer. You are trusting RustDesk, exactly as if you had installed it from rustdesk.com.

- The links point at the RustDesk version this FoldDesk release is based on. Newer RustDesk versions work too.
- One script remains, [`folddesk/install/mac.sh`](folddesk/install/mac.sh), used only for the experimental screen
  helper. `curl … | bash` runs code from the internet as it is at that moment: read it first. It never uses
  `sudo`, refuses to run as root, and installs RustDesk only if `codesign` verifies the app (it does not pin
  RustDesk's developer identity).

### 7. Permissions RustDesk needs on the computer

On a Mac, RustDesk needs Screen Recording and Accessibility; on Windows its service runs with system rights.
These are powerful and are what make remote control possible. They are RustDesk's, not FoldDesk's, but they are
part of what you are installing.

### 8. On the phone

- "Remember password" stores the computer's password on the phone (RustDesk's storage). Anyone who can unlock the
  phone and open FoldDesk can then control the computer. Use a screen lock.
- Laptop mode keeps modifier keys (Ctrl, Alt, …) latched until used. A latched key is shown highlighted; check it
  before typing a password.
- The on-screen keyboard is drawn by FoldDesk, so the phone's own keyboard app (and any keyboard-based password
  manager or clipboard history) is not involved in what you type to the computer.
- FoldDesk asks for the same Android permissions as RustDesk, **minus accessibility access**. RustDesk uses that
  to let someone else control the phone; FoldDesk leaves it out, so nobody can control your phone through
  FoldDesk. (Google Play Protect also refuses to install downloaded apps that can ask for it.) Sharing the
  phone's screen, view only, is still there and asks for its permissions only if you start it.

### 9. Unknown devices

FoldDesk has been used on one Galaxy Z Fold and an emulator. Layout bugs on other devices are likely; they are not
known to be security problems.

## Checking a download

Every FoldDesk release is signed with the same key. Its SHA-256 certificate fingerprint is:

```
b0a1883e8ea97a35cd9242187b35662a05445cf916ee41ccff7aa9fcfc53c637
```

With Android's SDK tools on a computer:

```
apksigner verify --print-certs FoldDesk.apk
```

The "certificate SHA-256 digest" line must match. If it does not, do not install the file, and please report it.

## Supported versions

Only the latest release is supported. Update before reporting a problem.
