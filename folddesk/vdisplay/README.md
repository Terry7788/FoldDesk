# vdisplay: the FoldDesk screen helper (macOS)

One file, [`vdisplay.m`](vdisplay.m). It makes a virtual screen on a Mac and resizes it when FoldDesk asks, so the
picture on the phone has no black bars.

- What it is for, how to install and remove it: [SCREEN-HELPER.md](../docs/SCREEN-HELPER.md)
- Its risks: [SECURITY.md](../../SECURITY.md)
- Installer: [`../install/mac.sh`](../install/mac.sh) builds it and runs it as a per-user launch agent.

Build by hand:

```
clang -fobjc-arc -Wall -O2 -framework Cocoa -framework CoreGraphics -o vdisplay vdisplay.m
./vdisplay --key-file /path/to/file-with-a-key-of-8-or-more-characters
```
