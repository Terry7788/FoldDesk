# Contributing to FoldDesk

Thanks for helping. FoldDesk is a small fork that tries to stay close to RustDesk, so that new RustDesk versions
can be merged in easily.

- **Bug reports:** say which phone (model, Android version, folded or unfolded, which way up), which computer
  (system and RustDesk version), what you did, what you expected and what happened. A screenshot helps. Never
  include your RustDesk ID, password or screen-helper key.
- **Other foldables:** reports and screenshots from devices other than the Galaxy Z Fold are especially welcome.
- **Code:** keep changes inside the laptop-mode files where you can
  (`flutter/lib/mobile/widgets/laptop_deck.dart`, the laptop parts of `flutter/lib/mobile/pages/remote_page.dart`,
  `folddesk/`). Changes to the rest of RustDesk belong upstream at https://github.com/rustdesk/rustdesk.
  Run `flutter analyze` on the files you touch, match the surrounding style, and describe how you tested.
- **Security problems:** not in public issues. See [SECURITY.md](../../SECURITY.md).
- **Licence:** contributions are accepted under the AGPL v3, the same licence as the project.
