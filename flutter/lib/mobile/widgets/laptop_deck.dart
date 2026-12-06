// Laptop mode for foldables (FoldDesk, a fork of RustDesk).
//
// When a foldable is held like a small laptop (crease running across the
// screen), the remote picture gets the half above the crease and this deck,
// a PC keyboard plus a trackpad, gets the half below it. Held upright and
// opened flat (crease top to bottom), the picture takes the full width at the
// top and the deck takes the rest. The narrow cover screen (phone shut) gets
// the same upright layout with a phone-sized keyboard.

import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../consts.dart';
import '../../models/input_model.dart';
import '../../models/model.dart';
import '../../models/platform_model.dart';
import 'laptop_skin.dart';

const String kOptionLaptopMode = 'laptop-mode';
const String kLaptopModeAuto = 'auto';
const String kLaptopModeOn = 'on';
const String kLaptopModeOff = 'off';

// Both halves need at least this much room, or the split is not worth it.
const double _kMinHalf = 180;

// Not sent to the host: see _LaptopDeckState._caps.
const String _kCapsKey = 'caps';
// Not sent to the host: swaps the letter rows of the small keyboard for
// symbols.
const String _kSymKey = 'sym';

// Screens narrower than this get the small keyboard (ten keys across).
const double _kCompactWidth = 600;
// Height of the deck on the cover screen: the strip, four key rows and a
// short trackpad.
const double _kCompactDeck = 330;
// The same with the trackpad beside the keys: the strip and four key rows.
const double _kCompactSideDeck = 212;

String getLaptopMode() {
  final v = bind.mainGetLocalOption(key: kOptionLaptopMode);
  // Always, unless something else was picked in the menu.
  return (v == kLaptopModeAuto || v == kLaptopModeOff) ? v : kLaptopModeOn;
}

Future<void> setLaptopMode(String mode) =>
    bind.mainSetLocalOption(key: kOptionLaptopMode, value: mode);

// "Fit computer screen to phone" (LaptopScreenMatch and the helper in
// folddesk/vdisplay) is experimental and switched off in released builds:
// nothing about it is shown and nothing is ever sent. Set this to true to
// build an app that has it.
const bool kLaptopScreenHelper = false;

// Whether to ask the computer to reshape its screen: see LaptopScreenMatch.
const String kOptionLaptopMatchScreen = 'laptop-match-screen';

// Off unless switched on: it sends a request to the computer's port 21120,
// which only means something where the helper is installed.
bool getLaptopMatchScreen() =>
    kLaptopScreenHelper &&
    bind.mainGetLocalOption(key: kOptionLaptopMatchScreen) == 'Y';

Future<void> setLaptopMatchScreen(bool on) => bind.mainSetLocalOption(
    key: kOptionLaptopMatchScreen, value: on ? 'Y' : 'N');

// A deck this wide and no taller than _kSideDeckHeight puts the trackpad
// beside the keys instead of under them, to leave the picture more height.
const double _kSideDeckWidth = 760;
const double _kSideDeckHeight = 300;

/// Height of the deck in the upright layout when it does not follow the
/// remote screen's shape. A wide screen (the Fold 8 opened like a book is
/// wider than tall) gets a low deck, trackpad beside the keys: the strip and
/// five key rows. A narrower one gets the trackpad under the keys.
double laptopFixedDeck(double width, String trackpad) =>
    _trackpadBeside(width, trackpad) ? _kSideDeck : 380;

// The unfolded deck with the trackpad beside the keys: the strip and five
// key rows.
const double _kSideDeck = 236;

/// Whether the upright layout uses that fixed height even before the computer
/// reshapes its screen. A wide screen does (fitted to a 16:9 picture the deck
/// would take half the screen), and so does a chosen trackpad place.
bool laptopUsesFixedDeck(double width, String trackpad) =>
    trackpad != kLaptopTrackpadAuto || width >= _kSideDeckWidth;

bool _trackpadBeside(double width, String trackpad) =>
    trackpad == kLaptopTrackpadLeft ||
    trackpad == kLaptopTrackpadRight ||
    (trackpad == kLaptopTrackpadAuto && width >= _kSideDeckWidth);

// Where the trackpad sits on the unfolded screen. Auto is
// right of the keys when the phone is opened like a book and under them when
// the crease runs across, and under them on the cover screen.
const String kOptionLaptopTrackpad = 'laptop-trackpad';
const String kLaptopTrackpadAuto = 'auto';
const String kLaptopTrackpadRight = 'right';
const String kLaptopTrackpadLeft = 'left';
const String kLaptopTrackpadBelow = 'below';

String getLaptopTrackpad() {
  final v = bind.mainGetLocalOption(key: kOptionLaptopTrackpad);
  return const [kLaptopTrackpadRight, kLaptopTrackpadLeft, kLaptopTrackpadBelow]
          .contains(v)
      ? v
      : kLaptopTrackpadAuto;
}

Future<void> setLaptopTrackpad(String v) =>
    bind.mainSetLocalOption(key: kOptionLaptopTrackpad, value: v);

// Simple keyboard: the cover screen's phone-style keys on the unfolded screen
// too, in place of the full PC keyboard.
const String kOptionLaptopSimpleKeys = 'laptop-simple-keys';

bool getLaptopSimpleKeys() =>
    bind.mainGetLocalOption(key: kOptionLaptopSimpleKeys) == 'Y';

Future<void> setLaptopSimpleKeys(bool on) => bind.mainSetLocalOption(
    key: kOptionLaptopSimpleKeys, value: on ? 'Y' : 'N');

Iterable<ui.DisplayFeature> _folds(MediaQueryData mq) =>
    mq.displayFeatures.where((f) =>
        f.type == ui.DisplayFeatureType.fold ||
        f.type == ui.DisplayFeatureType.hinge);

/// The fold to split the screen along, or null when laptop mode does not
/// apply: [mode] is off, the fold runs top to bottom, or (in auto) the phone
/// is not half folded. Turning the screen is left to Android: large screens
/// ignore an app's own rotation requests.
Rect? laptopFoldRect(MediaQueryData mq, String mode) {
  if (mode == kLaptopModeOff) return null;
  for (final f in _folds(mq)) {
    final b = f.bounds;
    if (b.width <= b.height) continue;
    if (mode == kLaptopModeAuto &&
        f.state != ui.DisplayFeatureState.postureHalfOpened) {
      continue;
    }
    if (b.top < _kMinHalf || mq.size.height - b.bottom < _kMinHalf) continue;
    return b;
  }
  return null;
}

// The deck needs at least this much height in the upright layout.
const double _kMinDeck = 300;

/// Where laptop mode cuts the screen: the picture ends at [top], the deck
/// starts at [deckTop]. [portrait] is the upright layout, which ignores the
/// crease.
class LaptopSplit {
  final double top;
  final double deckTop;
  final bool portrait;

  /// The narrow cover screen: upright, with the small keyboard.
  final bool compact;

  /// The cut is on the phone's crease (a skin draws a hinge there).
  final bool atCrease;
  const LaptopSplit(this.top, this.deckTop, this.portrait,
      {this.compact = false, this.atCrease = false});
}

/// The split for this screen, or null when laptop mode does not apply.
/// [aspect] is the remote screen's width over height.
///
/// With [deck] the upright layout gives the deck that height and the picture
/// the rest, whatever the remote screen's shape: used once the computer
/// reshapes its screen to fit (LaptopScreenMatch).
LaptopSplit? laptopSplit(MediaQueryData mq, String mode,
    {double aspect = 16 / 9,
    double? deck,
    String trackpad = kLaptopTrackpadAuto}) {
  final beside =
      trackpad == kLaptopTrackpadLeft || trackpad == kLaptopTrackpadRight;
  final fold = laptopFoldRect(mq, mode);
  if (fold != null) {
    // Opened flat with the trackpad beside the keys, the deck only needs the
    // height of the keys: give the picture the rest instead of stopping at
    // the crease. Half folded, the crease is a bend and stays the border.
    final bent = _folds(mq)
        .any((f) => f.state == ui.DisplayFeatureState.postureHalfOpened);
    if (beside && !bent) {
      final top = mq.size.height - mq.padding.bottom - _kSideDeck;
      if (top - mq.padding.top >= _kMinHalf) {
        return LaptopSplit(top, top, false);
      }
    }
    return LaptopSplit(fold.top, fold.bottom, false, atCrease: true);
  }
  if (mode != kLaptopModeOn) return null;
  // Upright: the unfolded inner screen, which has an upright crease, or the
  // cover screen, which has no crease and is narrow and tall.
  final compact = _folds(mq).isEmpty &&
      mq.size.width < _kCompactWidth &&
      mq.size.height > mq.size.width;
  if (!compact && !_folds(mq).any((f) => f.bounds.height > f.bounds.width)) {
    return null;
  }
  final usable = mq.size.height - mq.padding.top - mq.padding.bottom;
  if (usable < _kMinHalf + (deck ?? _kMinDeck)) return null;
  final picture =
      ((deck != null && !compact) ? usable - deck : mq.size.width / aspect)
          .clamp(_kMinHalf, usable - (deck ?? _kMinDeck))
          .toDouble();
  var top = mq.padding.top + picture;
  // The cover screen is far taller than the picture needs: keep the deck
  // small at the bottom and leave the rest to the picture.
  if (compact) {
    // With the trackpad beside the keys the deck is only as high as the keys.
    final low = mq.size.height -
        mq.padding.bottom -
        (beside ? _kCompactSideDeck : _kCompactDeck);
    if (low > top) top = low;
  }
  return LaptopSplit(top, top, true, compact: compact);
}

// AccessibilityListener (common.dart) repeats every injected touch as a second
// pointer with size 0.1. The deck must not count those as extra fingers.
bool _isAccessibilityEcho(PointerEvent e) => e.size == 0.1;

enum _Mod { ctrl, alt, shift, command }

enum _Latch { off, once, locked }

class _ModState {
  _Latch latch = _Latch.off;
  int held = 0;
  bool usedWhileHeld = false;
  bool get active => held > 0 || latch != _Latch.off;
}

class _KeyDef {
  final String label;
  final String? shiftLabel;
  // A character key sends [char] (or [shiftChar]); any other key sends [name].
  final String? char;
  final String? shiftChar;
  final String? name;
  final _Mod? mod;
  final double flex;
  final IconData? icon;
  final bool repeat;
  // With Fn on, this key sends the function key of this name (F1...).
  final String? fnLabel;

  const _KeyDef.char(String c, String s, {this.flex = 1, this.fnLabel})
      : label = c,
        shiftLabel = s,
        char = c,
        shiftChar = s,
        name = null,
        mod = null,
        icon = null,
        repeat = true;

  const _KeyDef.named(this.label, String this.name,
      {this.flex = 1, this.icon, this.repeat = true})
      : shiftLabel = null,
        char = null,
        shiftChar = null,
        fnLabel = null,
        mod = null;

  const _KeyDef.mod(this.label, _Mod this.mod, {this.flex = 1})
      : icon = null,
        shiftLabel = null,
        char = null,
        shiftChar = null,
        name = null,
        fnLabel = null,
        repeat = false;
}

// A one-tap key combination on the strip above the keys.
class _Shortcut {
  final String label;
  final String key;
  final bool ctrl, alt, shift, command;
  const _Shortcut(this.label, this.key,
      {this.ctrl = false,
      this.alt = false,
      this.shift = false,
      this.command = false});
}

List<_KeyDef> _chars(String lower, String upper) => [
      for (var i = 0; i < lower.length; i++) _KeyDef.char(lower[i], upper[i]),
    ];

class LaptopDeck extends StatefulWidget {
  final FFI ffi;

  /// Opens the session menu (disconnect, display, laptop mode...).
  final void Function(Offset globalPosition) onMenu;
  final VoidCallback onDisplay;
  final VoidCallback onToggleKeys;
  final bool keysHidden;

  /// Upright layout: Display and hide keys sit on the strip next to the menu.
  /// With the crease across they are in the menu only.
  final bool portrait;

  /// Cover screen: the small keyboard.
  final bool compact;

  /// The phone-style keys on a big screen too (the cover screen always has
  /// them).
  final bool simple;

  /// One of the kLaptopTrackpad values.
  final String trackpad;

  /// How it all looks: see laptop_skin.dart.
  final LaptopSkin skin;

  /// Draw the skin's hinge strip along the top (the deck starts at the crease).
  final bool hinge;

  const LaptopDeck(
      {Key? key,
      required this.ffi,
      required this.onMenu,
      required this.onDisplay,
      required this.onToggleKeys,
      required this.keysHidden,
      required this.portrait,
      this.compact = false,
      this.simple = false,
      this.trackpad = kLaptopTrackpadAuto,
      this.skin = kLaptopSkinPlain,
      this.hinge = false})
      : super(key: key);

  @override
  State<LaptopDeck> createState() => _LaptopDeckState();
}

class _LaptopDeckState extends State<LaptopDeck> {
  LaptopSkin get _skin => widget.skin;
  Color get _bg => _skin.deck;
  Color get _keyColor => _skin.key;
  Color get _keyDark => _skin.mod;
  Color get _keyPressed => _skin.pressed;
  Color get _text => _skin.keyText;
  Color get _textDim => _skin.stripText;

  final _mods = {for (final m in _Mod.values) m: _ModState()};
  // Fn turns the number row into F1 to F12.
  bool _fn = false;
  // Small keyboard only: symbols in place of the letter rows.
  bool _sym = false;
  // Caps Lock lives here, not on the host: a host undoes a Caps Lock key it is
  // sent, to stay in step with the client.
  bool _caps = false;
  Timer? _metaTimer;

  InputModel get inputModel => widget.ffi.inputModel;
  String get _peerPlatform => widget.ffi.ffiModel.pi.platform;
  bool get _peerIsMac => _peerPlatform == kPeerPlatformMacOS;
  bool _on(_Mod m) => _mods[m]!.active;

  @override
  void dispose() {
    _metaTimer?.cancel();
    inputModel.resetModifiers();
    super.dispose();
  }

  // Keep the session's modifier flags equal to the deck's, so that clicks and
  // scrolling from the trackpad carry Ctrl, Shift and friends too.
  void _syncMods({bool? shift}) {
    inputModel.ctrl = _on(_Mod.ctrl);
    inputModel.alt = _on(_Mod.alt);
    inputModel.shift = shift ?? _on(_Mod.shift);
    inputModel.command = _on(_Mod.command);
  }

  // A key or a click used the modifiers: one-shot ones switch off again.
  void _modsUsed() {
    var changed = false;
    for (final s in _mods.values) {
      if (s.held > 0) s.usedWhileHeld = true;
      if (s.latch == _Latch.once) {
        s.latch = _Latch.off;
        changed = true;
      }
    }
    _syncMods();
    if (changed && mounted) setState(() {});
  }

  void _modDown(_Mod m) {
    final s = _mods[m]!;
    if (s.held == 0) s.usedWhileHeld = false;
    s.held++;
    if (m == _Mod.command) {
      // Holding Win/Cmd on its own sends the key itself (Start menu).
      _metaTimer?.cancel();
      _metaTimer = Timer(const Duration(milliseconds: 550), () {
        if (s.held > 0 && !s.usedWhileHeld) {
          s.usedWhileHeld = true;
          s.latch = _Latch.off;
          _tapMeta();
          HapticFeedback.mediumImpact();
          if (mounted) setState(() {});
        }
      });
    }
    _syncMods();
    setState(() {});
  }

  // The Win/Cmd key on its own. Down and up, not a "press": Linux hosts drop
  // the down half of a pressed modifier.
  void _tapMeta() {
    inputModel.resetModifiers();
    inputModel.inputKey('Meta', down: true, press: false);
    Timer(const Duration(milliseconds: 60),
        () => inputModel.inputKey('Meta', down: false, press: false));
  }

  void _runShortcut(_Shortcut s) {
    if (!inputModel.keyboardInputAllowed) return;
    if (s.key == 'Meta') {
      _tapMeta();
      return;
    }
    inputModel.ctrl = s.ctrl;
    inputModel.alt = s.alt;
    inputModel.shift = s.shift;
    inputModel.command = s.command;
    inputModel.inputKey(s.key);
    _syncMods();
  }

  List<_Shortcut> get _shortcuts {
    final mac = _peerIsMac;
    edit(String label, String key) =>
        _Shortcut(label, key, ctrl: !mac, command: mac);
    return [
      edit('Copy', 'c'),
      edit('Paste', 'v'),
      edit('Undo', 'z'),
      _Shortcut('Switch app', 'VK_TAB', command: mac, alt: !mac),
      mac
          ? const _Shortcut('Search', 'VK_SPACE', command: true)
          : const _Shortcut('Search', 'Meta'),
      mac
          ? const _Shortcut('Screenshot', '5', command: true, shift: true)
          : _peerPlatform == kPeerPlatformLinux
              ? const _Shortcut('Screenshot', 'VK_SNAPSHOT')
              : const _Shortcut('Screenshot', 's', command: true, shift: true),
    ];
  }

  void _modUp(_Mod m) {
    final s = _mods[m]!;
    if (s.held > 0) s.held--;
    if (s.held == 0) {
      if (m == _Mod.command) _metaTimer?.cancel();
      if (!s.usedWhileHeld) {
        s.latch = _Latch.values[(s.latch.index + 1) % _Latch.values.length];
      }
    }
    _syncMods();
    setState(() {});
  }

  void _send(_KeyDef k) {
    if (k.name == _kCapsKey) {
      setState(() => _caps = !_caps);
      return;
    }
    if (k.name == _kSymKey) {
      setState(() => _sym = !_sym);
      return;
    }
    if (!inputModel.keyboardInputAllowed) return;
    if (_fn && k.fnLabel != null) {
      _syncMods();
      inputModel.inputKey('VK_${k.fnLabel}');
      _modsUsed();
      return;
    }
    final shift = _on(_Mod.shift);
    final others = _on(_Mod.ctrl) || _on(_Mod.alt) || _on(_Mod.command);
    if (k.char != null) {
      if (!others && (shift != (_caps && _isLetter(k)))) {
        // Plain typing: send the shifted character itself.
        _syncMods(shift: false);
        inputModel.inputKey(k.shiftChar!);
      } else if (!others) {
        _syncMods(shift: false);
        inputModel.inputKey(k.char!);
      } else {
        _syncMods();
        inputModel.inputKey(k.char!);
      }
    } else {
      _syncMods();
      inputModel.inputKey(k.name!);
    }
    _modsUsed();
  }

  static bool _isLetter(_KeyDef k) =>
      k.char != null &&
      k.char != k.shiftChar &&
      k.char!.toUpperCase() == k.shiftChar;

  List<List<_KeyDef>> get _rows {
    final mac = _peerIsMac;
    return [
      [
        const _KeyDef.char('`', '~'),
        for (var i = 0; i < 12; i++)
          _KeyDef.char('1234567890-='[i], '!@#\$%^&*()_+'[i],
              fnLabel: 'F${i + 1}'),
        const _KeyDef.named('', 'VK_BACK',
            flex: 2, icon: Icons.backspace_outlined),
      ],
      [
        const _KeyDef.named('Tab', 'VK_TAB', flex: 1.5),
        ..._chars('qwertyuiop[]', 'QWERTYUIOP{}'),
        const _KeyDef.char('\\', '|', flex: 1.5),
      ],
      [
        const _KeyDef.named('Caps', _kCapsKey, flex: 1.75, repeat: false),
        ..._chars("asdfghjkl;'", 'ASDFGHJKL:"'),
        const _KeyDef.named('', 'VK_RETURN',
            flex: 2.25, icon: Icons.keyboard_return),
      ],
      [
        const _KeyDef.mod('Shift', _Mod.shift, flex: 2),
        ..._chars('zxcvbnm,./', 'ZXCVBNM<>?'),
        const _KeyDef.mod('\u21E7', _Mod.shift),
        const _KeyDef.named('', 'VK_UP', icon: Icons.keyboard_arrow_up),
        const _KeyDef.named('Del', 'VK_DELETE'),
      ],
      [
        const _KeyDef.mod('Ctrl', _Mod.ctrl, flex: 1.5),
        if (mac) ...[
          const _KeyDef.mod('Opt', _Mod.alt, flex: 1.5),
          const _KeyDef.mod('Cmd', _Mod.command, flex: 1.5),
        ] else ...[
          const _KeyDef.mod('Win', _Mod.command, flex: 1.5),
          const _KeyDef.mod('Alt', _Mod.alt, flex: 1.5),
        ],
        const _KeyDef.named('', 'VK_SPACE', flex: 6),
        mac
            ? const _KeyDef.mod('Cmd', _Mod.command, flex: 1.5)
            : const _KeyDef.mod('Alt', _Mod.alt, flex: 1.5),
        const _KeyDef.named('', 'VK_LEFT', icon: Icons.keyboard_arrow_left),
        const _KeyDef.named('', 'VK_DOWN', icon: Icons.keyboard_arrow_down),
        const _KeyDef.named('', 'VK_RIGHT', icon: Icons.keyboard_arrow_right),
      ],
    ];
  }

  // The small keyboard: the main keys only, like a phone keyboard. "123"
  // swaps the letters for numbers, PC symbols (Shift gives their upper halves)
  // and the arrows.
  List<List<_KeyDef>> get _compactRows {
    const back =
        _KeyDef.named('', 'VK_BACK', flex: 1.5, icon: Icons.backspace_outlined);
    const shift = _KeyDef.mod('⇧', _Mod.shift, flex: 1.5);
    return [
      if (_sym) ...[
        _chars('1234567890', '!@#\$%^&*()'),
        _chars("-=[]\\;'`/", '_+{}|:"~?'),
        [
          shift,
          const _KeyDef.named('Tab', 'VK_TAB'),
          const _KeyDef.named('Del', 'VK_DELETE'),
          const _KeyDef.named('', 'VK_LEFT', icon: Icons.keyboard_arrow_left),
          const _KeyDef.named('', 'VK_UP', icon: Icons.keyboard_arrow_up),
          const _KeyDef.named('', 'VK_DOWN', icon: Icons.keyboard_arrow_down),
          const _KeyDef.named('', 'VK_RIGHT', icon: Icons.keyboard_arrow_right),
          back,
        ],
      ] else ...[
        _chars('qwertyuiop', 'QWERTYUIOP'),
        _chars('asdfghjkl', 'ASDFGHJKL'),
        [shift, ..._chars('zxcvbnm', 'ZXCVBNM'), back],
      ],
      [
        _KeyDef.named(_sym ? 'abc' : '123', _kSymKey, flex: 1.5, repeat: false),
        const _KeyDef.char(',', '<'),
        const _KeyDef.named('', 'VK_SPACE', flex: 5),
        const _KeyDef.char('.', '>'),
        const _KeyDef.named('', 'VK_RETURN',
            flex: 1.5, icon: Icons.keyboard_return),
      ],
    ];
  }

  static const _esc = _KeyDef.named('Esc', 'VK_ESCAPE', repeat: false);

  Widget _key(_KeyDef k, {bool small = false}) {
    final mod = k.mod;
    final s = mod == null ? null : _mods[mod]!;
    final shifted = _on(_Mod.shift) != (_caps && _isLetter(k));
    final fnKey = k.fnLabel != null;
    final label = (_fn && fnKey)
        ? k.fnLabel!
        : (shifted && k.shiftLabel != null)
            ? k.shiftLabel!
            : k.label;
    final skin = _skin;
    // Letters and numbers, and in a skin the space bar too.
    final plainKey = mod == null &&
        (k.char != null || (!skin.plain && k.name == 'VK_SPACE'));
    // A skin may colour Esc and Enter, spell out delete and return, and
    // write its labels in lower case.
    final isReturn = k.name == 'VK_RETURN';
    final special = (isReturn ? skin.returnKey : null) ??
        ((isReturn || k.name == 'VK_ESCAPE') ? skin.accent : null);
    final specialText = (isReturn ? skin.returnText : null) ?? skin.accentText;
    var shown = label;
    var icon = k.icon;
    if (skin.words && (isReturn || k.name == 'VK_BACK')) {
      shown = isReturn ? 'return' : 'delete';
      icon = null;
    }
    if (!skin.plain && shown.length > 1 && !(_fn && fnKey)) {
      shown = shown.toLowerCase();
    }
    return Expanded(
      flex: (k.flex * 100).round(),
      child: _DeckKey(
        label: shown,
        corner: (!_fn && fnKey) ? k.fnLabel : null,
        icon: icon,
        small: small || shown.length > 1,
        color: special ?? (plainKey ? _keyColor : _keyDark),
        pressedColor: _keyPressed,
        textColor: special != null
            ? (specialText ?? _text)
            : (plainKey ? _text : skin.modText),
        active: s?.active ??
            ((k.name == _kCapsKey && _caps) || (k.name == _kSymKey && _sym)),
        locked: s?.latch == _Latch.locked,
        repeat: k.repeat,
        skin: skin,
        onDown: mod != null ? () => _modDown(mod) : () => _send(k),
        onRepeat: mod != null ? null : () => _send(k),
        onUp: mod != null ? () => _modUp(mod) : null,
      ),
    );
  }

  Widget _stripKey(String label, int flex, VoidCallback onDown,
      {bool active = false}) {
    return Expanded(
      flex: flex,
      child: _DeckKey(
        label: label,
        icon: null,
        small: true,
        color: _keyDark,
        pressedColor: _keyPressed,
        textColor: active ? _skin.modText : _textDim,
        active: active,
        locked: false,
        repeat: false,
        skin: _skin,
        onDown: onDown,
      ),
    );
  }

  Widget _toolKey(IconData icon, void Function(Offset pos) onTap,
      {bool active = false}) {
    return Expanded(
      flex: 100,
      child: _DeckKey(
        label: '',
        icon: icon,
        small: true,
        color: _keyDark,
        pressedColor: _keyPressed,
        textColor: _textDim,
        active: active,
        locked: false,
        repeat: false,
        skin: _skin,
        onDown: () {},
        onTapUp: onTap,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final compact = widget.compact;
    final shortcuts = _shortcuts;
    chip(_Shortcut s) =>
        _stripKey(s.label, (s.label.length + 4) * 22, () => _runShortcut(s));
    // The small keyboard keeps the strip to what a phone keyboard lacks: Esc
    // and the modifiers. No shortcuts and no Fn there.
    final mac = _peerIsMac;
    // The phone-style keys: always on the cover screen, by choice elsewhere.
    final phoneKeys = compact || widget.simple;
    final strip = Row(children: [
      _key(_esc, small: true),
      if (phoneKeys) ...[
        _key(const _KeyDef.mod('Ctrl', _Mod.ctrl)),
        _key(_KeyDef.mod(mac ? 'Opt' : 'Win', mac ? _Mod.alt : _Mod.command)),
        _key(_KeyDef.mod(mac ? 'Cmd' : 'Alt', mac ? _Mod.command : _Mod.alt)),
      ] else ...[
        for (final s in shortcuts) chip(s),
        _stripKey('Fn', 100, () => setState(() => _fn = !_fn), active: _fn),
      ],
      // The full strip with the crease across is too crowded for the display
      // key; hiding the keys for a bigger trackpad is offered everywhere.
      if (widget.portrait || phoneKeys)
        _toolKey(Icons.monitor_outlined, (_) => widget.onDisplay()),
      _toolKey(
          widget.keysHidden ? Icons.keyboard : Icons.keyboard_hide_outlined,
          (_) => widget.onToggleKeys(),
          active: widget.keysHidden),
      _toolKey(Icons.more_horiz, widget.onMenu),
    ]);
    final skin = _skin;
    final trackpad = Padding(
      padding:
          skin.plain ? const EdgeInsets.fromLTRB(3, 3, 3, 0) : EdgeInsets.zero,
      child: _Trackpad(
        ffi: widget.ffi,
        skin: skin,
        beforeClick: _syncMods,
        afterClick: _modsUsed,
      ),
    );
    // A skin sets the keys into a tray.
    Widget tray(Widget child) => skin.plain
        ? child
        : Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: skin.tray,
              borderRadius: BorderRadius.circular(13),
            ),
            child: child,
          );
    final body = LayoutBuilder(builder: (context, c) {
      // What a skin's tray and the gap under it take from the height.
      final extra = skin.plain ? 0.0 : 18.0;
      // Keys are at most 44 high, and the trackpad keeps at least 35%.
      final rowH = phoneKeys
          ? ((c.maxHeight - extra) * 0.65 / 4.85)
              .clamp(28.0, compact ? 40.0 : 48.0)
          : ((c.maxHeight - extra) * 0.65 / 5.7).clamp(26.0, 44.0);
      final stripH = (rowH * 0.85).clamp(30.0, 38.0);
      final place = widget.trackpad;
      final beside = place == kLaptopTrackpadLeft ||
          place == kLaptopTrackpadRight ||
          // Auto: beside the keys when the deck is low and wide.
          (place == kLaptopTrackpadAuto &&
              !compact &&
              c.maxWidth >= _kSideDeckWidth - 10 &&
              c.maxHeight <= _kSideDeckHeight);
      if (!widget.keysHidden && beside) {
        // The keys fill the height, the trackpad stands beside them.
        final left = place == kLaptopTrackpadLeft;
        final keys = Expanded(
          child: tray(Column(children: [
            SizedBox(height: skin.plain ? 32 : 26, child: strip),
            for (final row in phoneKeys ? _compactRows : _rows)
              Expanded(child: Row(children: [for (final k in row) _key(k)])),
          ])),
        );
        final pad = SizedBox(
            width: compact
                ? (c.maxWidth * 0.27).clamp(96.0, 130.0)
                : (c.maxWidth * 0.26).clamp(150.0, 260.0),
            child: Padding(
                padding: skin.plain
                    ? const EdgeInsets.only(bottom: 2)
                    : EdgeInsets.only(left: left ? 0 : 8, right: left ? 8 : 0),
                child: trackpad));
        return Row(children: left ? [pad, keys] : [keys, pad]);
      }
      final rows = [
        SizedBox(height: stripH, child: strip),
        if (!widget.keysHidden)
          for (final row in phoneKeys ? _compactRows : _rows)
            SizedBox(
                height: rowH,
                child: Row(children: [for (final k in row) _key(k)])),
      ];
      if (skin.plain) {
        return Column(children: [...rows, Expanded(child: trackpad)]);
      }
      // A skin: the tray of keys, then a palm rest with the touchpad in the
      // middle of it. The cover screen is too narrow for a palm rest: the
      // touchpad takes the full width there.
      final padWidth = (c.maxWidth * (compact ? 1.0 : skin.padWidth))
          .clamp(150.0, c.maxWidth)
          .toDouble();
      final showMark = skin.mark && c.maxWidth >= 520;
      return Column(children: [
        tray(Column(mainAxisSize: MainAxisSize.min, children: rows)),
        const SizedBox(height: 8),
        Expanded(
          child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Expanded(
              child: showMark
                  ? Align(
                      alignment: Alignment.bottomLeft,
                      child: Text('FOLDDESK',
                          style: TextStyle(
                              color: skin.markText,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.5)))
                  : const SizedBox(),
            ),
            SizedBox(width: padWidth, child: trackpad),
            Expanded(
              child: showMark
                  ? Align(
                      alignment: Alignment.bottomRight,
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        for (final on in const [true, false, false])
                          Container(
                            width: 7,
                            height: 7,
                            margin: const EdgeInsets.only(left: 6),
                            decoration: BoxDecoration(
                                color: on ? skin.led : skin.padEdge,
                                shape: BoxShape.circle),
                          ),
                      ]))
                  : const SizedBox(),
            ),
          ]),
        ),
      ]);
    });
    return Container(
      color: _bg,
      child: Column(children: [
        if (widget.hinge && !skin.plain) LaptopHinge(skin: skin),
        Expanded(
          child: Padding(
            padding: skin.plain
                ? const EdgeInsets.fromLTRB(3, 4, 3, 4)
                : const EdgeInsets.fromLTRB(10, 8, 10, 10),
            child: body,
          ),
        ),
      ]),
    );
  }
}

class _DeckKey extends StatefulWidget {
  final String label;
  // A small second legend in the top left corner.
  final String? corner;
  final IconData? icon;
  final bool small;
  final Color color;
  final Color pressedColor;
  final Color textColor;
  final bool active;
  final bool locked;
  final bool repeat;
  final LaptopSkin skin;
  final VoidCallback onDown;
  final VoidCallback? onRepeat;
  final VoidCallback? onUp;
  final void Function(Offset globalPosition)? onTapUp;

  const _DeckKey({
    required this.label,
    this.corner,
    required this.icon,
    required this.small,
    required this.color,
    required this.pressedColor,
    required this.textColor,
    required this.active,
    required this.locked,
    required this.repeat,
    this.skin = kLaptopSkinPlain,
    required this.onDown,
    this.onRepeat,
    this.onUp,
    this.onTapUp,
  });

  @override
  State<_DeckKey> createState() => _DeckKeyState();
}

class _DeckKeyState extends State<_DeckKey> {
  int? _pointer;
  Timer? _repeatTimer;

  void _stop() {
    _repeatTimer?.cancel();
    _repeatTimer = null;
  }

  void _down(PointerDownEvent e) {
    if (_pointer != null || _isAccessibilityEcho(e)) return;
    _pointer = e.pointer;
    HapticFeedback.selectionClick();
    widget.onDown();
    if (widget.repeat && widget.onRepeat != null) {
      _repeatTimer = Timer(const Duration(milliseconds: 420), () {
        _repeatTimer = Timer.periodic(const Duration(milliseconds: 45), (_) {
          widget.onRepeat?.call();
        });
      });
    }
    setState(() {});
  }

  void _up(PointerEvent e, {bool cancelled = false}) {
    if (_pointer != e.pointer) return;
    _pointer = null;
    _stop();
    widget.onUp?.call();
    if (!cancelled) widget.onTapUp?.call(e.position);
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _stop();
    if (_pointer != null) widget.onUp?.call();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pressed = _pointer != null;
    final skin = widget.skin;
    final lit = widget.active && !pressed;
    final bg = pressed
        ? widget.pressedColor
        : (widget.active
            ? (skin.active ??
                Theme.of(context).colorScheme.primary.withOpacity(0.85))
            : widget.color);
    final fg = lit ? (skin.activeText ?? widget.textColor) : widget.textColor;
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: _down,
      onPointerUp: _up,
      onPointerCancel: (e) => _up(e, cancelled: true),
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: Container(
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(skin.keyRadius),
            border: widget.locked
                ? Border.all(color: skin.lockBorder, width: 1.5)
                : null,
            // A raised key, which sinks while it is pressed.
            boxShadow: skin.edge == null || pressed
                ? null
                : [BoxShadow(color: skin.edge!, offset: const Offset(0, 2))],
          ),
          // The small corner legend only where the key has room for it.
          child: LayoutBuilder(
            builder: (context, box) => Stack(children: [
              if (widget.corner != null &&
                  box.maxHeight >= 32 &&
                  box.maxWidth >= 30)
                Positioned(
                  left: 5,
                  top: 4,
                  child: Text(widget.corner!,
                      style: TextStyle(
                          color: skin.cornerText, fontSize: 9, height: 1.0)),
                ),
              Center(child: _legend(fg)),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _legend(Color fg) {
    return Container(
      child: widget.icon != null
          ? Icon(widget.icon, size: 18, color: fg)
          : FittedBox(
              fit: BoxFit.scaleDown,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Text(
                  widget.label,
                  maxLines: 1,
                  style: TextStyle(
                    color: fg,
                    fontSize: widget.small ? 12 : 17,
                    fontWeight: widget.skin.weight,
                    height: 1.0,
                  ),
                ),
              ),
            ),
    );
  }
}

/// A laptop-style trackpad. One finger moves the pointer, a tap clicks, a
/// two-finger tap right-clicks, two fingers scroll, a three-finger tap is the
/// middle button, and tap-then-hold drags.
class _Trackpad extends StatefulWidget {
  final FFI ffi;
  final LaptopSkin skin;
  final VoidCallback beforeClick;
  final VoidCallback afterClick;

  const _Trackpad(
      {required this.ffi,
      this.skin = kLaptopSkinPlain,
      required this.beforeClick,
      required this.afterClick});

  @override
  State<_Trackpad> createState() => _TrackpadState();
}

class _TrackpadState extends State<_Trackpad> {
  static const _tapSlop = 8.0;
  static const _tapMs = 300;
  static const _doubleTapMs = 300;
  static const _scrollStep = 14.0;

  final Map<int, Offset> _pointers = {};
  int _maxPointers = 0;
  double _travel = 0;
  int _downAt = 0;
  int _lastMoveAt = 0;
  int _lastTapAt = 0;
  bool _dragging = false;
  double _scrollAcc = 0;

  InputModel get inputModel => widget.ffi.inputModel;
  int get _now => DateTime.now().millisecondsSinceEpoch;

  @override
  void dispose() {
    if (_dragging) inputModel.sendMouse('up', MouseButtons.left);
    super.dispose();
  }

  void _down(PointerDownEvent e) {
    if (_isAccessibilityEcho(e)) return;
    if (_pointers.isEmpty) {
      _maxPointers = 0;
      _travel = 0;
      _scrollAcc = 0;
      _downAt = _now;
      _lastMoveAt = _downAt;
      // A second touch straight after a tap holds the left button down:
      // lifting at once makes a double click, moving makes a drag.
      if (_downAt - _lastTapAt < _doubleTapMs) {
        _dragging = true;
        widget.beforeClick();
        inputModel.sendMouse('down', MouseButtons.left);
      }
    }
    _pointers[e.pointer] = e.position;
    if (_pointers.length > _maxPointers) _maxPointers = _pointers.length;
    // A second finger means a scroll or a right-click, not a drag: let go of
    // the button that the touch after a tap pressed.
    if (_dragging && _pointers.length > 1) {
      _dragging = false;
      inputModel.sendMouse('up', MouseButtons.left);
    }
    setState(() {});
  }

  void _move(PointerMoveEvent e) {
    final last = _pointers[e.pointer];
    if (last == null) return;
    _pointers[e.pointer] = e.position;
    final delta = e.position - last;
    _travel += delta.distance;
    if (_pointers.length == 1) {
      if (_travel < _tapSlop && !_dragging) return;
      // Faster swipes travel further, like a laptop trackpad.
      final now = _now;
      final dt = (now - _lastMoveAt).clamp(1, 50);
      _lastMoveAt = now;
      final speed = delta.distance / dt; // px per ms
      final gain = 1.0 + (speed * 1.4).clamp(0.0, 2.2);
      widget.ffi.cursorModel.updatePan(delta * gain, e.localPosition, false);
    } else if (_pointers.length == 2) {
      // Each finger reports its own move, so halve it.
      _scrollAcc += delta.dy / 2 / _scrollStep;
      while (_scrollAcc >= 1) {
        inputModel.scroll(1);
        _scrollAcc -= 1;
      }
      while (_scrollAcc <= -1) {
        inputModel.scroll(-1);
        _scrollAcc += 1;
      }
    }
  }

  Future<void> _up(PointerEvent e) async {
    if (_pointers.remove(e.pointer) == null) return;
    if (mounted) setState(() {});
    if (_pointers.isNotEmpty) return;
    final now = _now;
    final wasTap = _travel < _tapSlop * _maxPointers && now - _downAt < _tapMs;
    if (_dragging) {
      _dragging = false;
      await inputModel.sendMouse('up', MouseButtons.left);
      if (mounted) widget.afterClick();
      return;
    }
    if (!wasTap) return;
    widget.beforeClick();
    if (_maxPointers == 1) {
      _lastTapAt = now;
      await inputModel.tap(MouseButtons.left);
    } else if (_maxPointers == 2) {
      await inputModel.tap(MouseButtons.right);
    } else if (_maxPointers == 3) {
      await inputModel.tap(MouseButtons.wheel);
    }
    // Not after the deck has gone: it has already cleared the modifiers.
    if (mounted) widget.afterClick();
  }

  @override
  Widget build(BuildContext context) {
    final touched = _pointers.isNotEmpty;
    final skin = widget.skin;
    final surface = Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: _down,
      onPointerMove: _move,
      onPointerUp: _up,
      onPointerCancel: _up,
      child: Container(
        color: touched ? skin.padTouched : skin.pad,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: skin.plain
            ? const FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                    'Tap to click \u00B7 two fingers to scroll or right-click',
                    maxLines: 1,
                    style: TextStyle(color: Color(0xFF8D93A0), fontSize: 11)),
              )
            : null,
      ),
    );
    final radius = BorderRadius.circular(skin.plain ? 12 : 14);
    return Container(
      foregroundDecoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(color: skin.padEdge, width: skin.plain ? 1 : 1.5),
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Column(children: [
          Expanded(child: surface),
          // A skin's click buttons: hold one and move a finger on the pad
          // above to drag.
          if (skin.buttons)
            SizedBox(
              height: 28,
              child: Row(children: [
                _button(MouseButtons.left, divider: true),
                _button(MouseButtons.right),
              ]),
            ),
        ]),
      ),
    );
  }

  Widget _button(MouseButtons button, {bool divider = false}) {
    return Expanded(
      child: _PadButton(
        skin: widget.skin,
        divider: divider,
        onDown: () {
          widget.beforeClick();
          inputModel.sendMouse('down', button);
        },
        onUp: () async {
          await inputModel.sendMouse('up', button);
          if (mounted) widget.afterClick();
        },
      ),
    );
  }
}

class _PadButton extends StatefulWidget {
  final LaptopSkin skin;
  final bool divider;
  final VoidCallback onDown;
  final VoidCallback onUp;

  const _PadButton(
      {required this.skin,
      required this.divider,
      required this.onDown,
      required this.onUp});

  @override
  State<_PadButton> createState() => _PadButtonState();
}

class _PadButtonState extends State<_PadButton> {
  int? _pointer;

  void _release(PointerEvent e) {
    if (_pointer != e.pointer) return;
    _pointer = null;
    widget.onUp();
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    // Never leave a mouse button held down on the computer.
    if (_pointer != null) widget.onUp();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final skin = widget.skin;
    final edge = BorderSide(color: skin.padEdge, width: 1.5);
    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (e) {
        if (_pointer != null || _isAccessibilityEcho(e)) return;
        _pointer = e.pointer;
        HapticFeedback.selectionClick();
        widget.onDown();
        setState(() {});
      },
      onPointerUp: _release,
      onPointerCancel: _release,
      child: Container(
        decoration: BoxDecoration(
          color: _pointer != null ? skin.padTouched : skin.pad,
          border:
              Border(top: edge, right: widget.divider ? edge : BorderSide.none),
        ),
      ),
    );
  }
}

/// Asks the computer to give its screen the shape of the space the phone has
/// for the picture, so the whole desktop fills it with no bars.
///
/// This needs the `vdisplay` helper on the computer (folddesk/vdisplay in this
/// repo), which listens on port 21120 on a private network. The helper's
/// address and key are entered once per computer; without them, and with a
/// session opened by RustDesk ID, nothing is sent. The request is
/// repeated every 30 seconds; the helper puts the computer's own size back
/// when they stop.
class LaptopScreenMatch {
  static const _port = 21120;

  /// The RustDesk ID or address the session was opened with.
  final String id;

  /// Where the helper is, and its key. Saved per computer. Without a saved
  /// address, a session opened by IP address uses that address and no key.
  String? host;
  String key = '';

  /// The helper answered: the computer's screen follows the phone.
  bool ok = false;

  /// The computer's screen is about to change shape or is changing: the
  /// picture is covered until the new shape arrives (or five seconds pass).
  bool resizing = false;
  VoidCallback? onChange;

  Size? _area;
  String? _sent;
  int _failures = 0;
  Timer? _debounce;
  Timer? _beat;
  // The cover's five-second limit, and the short wait once the new shape has
  // been seen.
  Timer? _cover;
  Timer? _lift;

  LaptopScreenMatch(this.id) {
    _load();
  }

  String get _hostOption => 'laptop-helper-host:$id';
  String get _keyOption => 'laptop-helper-key:$id';

  void _load() {
    final saved = bind.mainGetLocalOption(key: _hostOption);
    host = validHost(saved) ? saved : _hostOf(id);
    final k = bind.mainGetLocalOption(key: _keyOption);
    key = validKey(k) ? k : '';
  }

  /// A host name or IPv4 address and nothing else: it goes into a URL.
  static bool validHost(String h) =>
      h.length <= 253 &&
      RegExp(r'^[A-Za-z0-9]([A-Za-z0-9.-]*[A-Za-z0-9])?$').hasMatch(h);

  static bool validKey(String k) => RegExp(r'^[a-z0-9]{0,64}$').hasMatch(k);

  /// Remember where this computer's helper is. An empty [newHost] forgets it.
  Future<void> save(String newHost, String newKey) async {
    home();
    await bind.mainSetLocalOption(
        key: _hostOption, value: validHost(newHost) ? newHost : '');
    await bind.mainSetLocalOption(
        key: _keyOption, value: validKey(newKey) ? newKey : '');
    _load();
  }

  static String? _hostOf(String id) {
    final h = id.split('/').first.split(':').first;
    return RegExp(r'^\d{1,3}(\.\d{1,3}){3}$').hasMatch(h) ? h : null;
  }

  // A desktop of about a million pixels in the area's shape, so that text
  // stays readable on the phone, and never under 1024 wide or 680 high.
  static Map<String, String> _query(Size area) {
    final a = area.width / area.height;
    var w = math.sqrt(1.0e6 * a), h = math.sqrt(1.0e6 / a);
    if (h < 680) {
      h = 680;
      w = h * a;
    }
    if (w < 1024) {
      w = 1024;
      h = w / a;
    }
    even(double v, int lo, int hi) =>
        (v / 2).round().clamp(lo ~/ 2, hi ~/ 2) * 2;
    return {'w': '${even(w, 800, 2560)}', 'h': '${even(h, 600, 1600)}'};
  }

  /// The picture has this much room (in dp). Safe to call on every build.
  void want(Size area) {
    if (host == null || area.width < 100 || area.height < 100) return;
    final old = _area;
    if (old != null &&
        (old.width - area.width).abs() < 2 &&
        (old.height - area.height).abs() < 2) return;
    _area = area;
    // No onChange here: this runs during a build, which reads [resizing]
    // straight after.
    resizing = true;
    _lift?.cancel();
    _lift = null;
    _cover?.cancel();
    _cover = Timer(const Duration(seconds: 5), _uncover);
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 700), _send);
  }

  void _uncover() {
    _cover?.cancel();
    _lift?.cancel();
    _lift = null;
    if (!resizing) return;
    resizing = false;
    onChange?.call();
  }

  /// The remote screen now has this shape (width over height). Lifts the
  /// cover once it is the shape that was asked for.
  void seen(double aspect) {
    final area = _area;
    if (!resizing || _sent == null || area == null) return;
    if ((aspect / (area.width / area.height) - 1).abs() < 0.03) {
      // A moment for the first picture of the new size to be drawn. Started
      // once: this runs on every build, and restarting it each time kept the
      // cover up for good while the page was rebuilding often.
      _lift ??= Timer(const Duration(milliseconds: 400), _uncover);
    }
  }

  Future<bool> _get(String path, [Map<String, String> query = const {}]) async {
    final h = host;
    if (h == null) return false;
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 3);
    try {
      final uri = Uri(
          scheme: 'http',
          host: h,
          port: _port,
          path: path,
          queryParameters: {...query, if (key.isNotEmpty) 'k': key});
      final req = await client.getUrl(uri);
      final res = await req.close().timeout(const Duration(seconds: 4));
      await res.drain();
      return res.statusCode == 200;
    } catch (_) {
      return false;
    } finally {
      client.close(force: true);
    }
  }

  Future<void> _send() async {
    final area = _area;
    if (area == null) return;
    final query = _query(area);
    final size = '${query['w']}x${query['h']}';
    final same = size == _sent;
    final good = await _get('/size', query);
    if (_area == null) return; // home() was called meanwhile
    _beat?.cancel();
    if (good) {
      _failures = 0;
      _sent = size;
      _beat = Timer(const Duration(seconds: 30), _send);
    } else if (ok && ++_failures < 3) {
      // One lost request must not end it: the helper would go back to its own
      // size after 90 seconds and nothing here would ask again.
      _beat = Timer(const Duration(seconds: 5), _send);
      return;
    } else {
      // No helper there (or the wrong key): do not keep knocking.
      _sent = null;
    }
    // Nothing will change on the computer: no helper, or already this size.
    if (!good || same) _uncover();
    if (good != ok) {
      ok = good;
      onChange?.call();
    }
  }

  /// Laptop mode is not showing: the computer gets its own size back.
  void home() {
    _debounce?.cancel();
    _beat?.cancel();
    _cover?.cancel();
    _lift?.cancel();
    _lift = null;
    resizing = false;
    _area = null;
    _failures = 0;
    if (_sent != null) {
      _sent = null;
      _get('/home');
    }
    ok = false;
  }

  void dispose() => home();
}
