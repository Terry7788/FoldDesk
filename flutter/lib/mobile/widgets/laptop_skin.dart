// Skins for laptop mode: how the keyboard, the trackpad and the frame around
// the picture look. "Plain" is laptop mode as it always was; the others dress
// the phone up as a small laptop (a bezel round the screen, keys set into a
// tray, a touchpad on a palm rest).

import 'package:flutter/material.dart';

import '../../models/platform_model.dart';

const String kOptionLaptopSkin = 'laptop-skin';

class LaptopSkin {
  final String id;
  final String name;
  final String blurb;

  /// The original look: no bezel, no tray, a full-width trackpad.
  final bool plain;

  // The body.
  final Color lid, bezel, hinge, hingeDot, deck, tray;

  // Keys: letters and numbers, then everything else, then Esc and Enter.
  final Color key, keyText, mod, modText, stripText, pressed;
  final Color? accent, accentText, returnKey, returnText;

  /// The darker line under each key that makes it look raised, if any.
  final Color? edge;
  final Color cornerText, lockBorder;

  /// A latched modifier. Null uses the app's own accent colour.
  final Color? active, activeText;
  final double keyRadius;
  final FontWeight weight;

  // The touchpad.
  final Color pad, padTouched, padEdge;

  /// Left and right click buttons along the touchpad's bottom edge.
  final bool buttons;

  /// The touchpad's share of the deck's width when it sits under the keys.
  final double padWidth;

  /// "delete" and "return" spelled out instead of drawn, labels in lower case.
  final bool words;

  /// A small name and lights on the palm rest.
  final bool mark;
  final Color markText, led;

  const LaptopSkin({
    required this.id,
    required this.name,
    required this.blurb,
    this.plain = false,
    required this.lid,
    required this.bezel,
    required this.hinge,
    required this.hingeDot,
    required this.deck,
    required this.tray,
    required this.key,
    required this.keyText,
    required this.mod,
    required this.modText,
    required this.stripText,
    required this.pressed,
    this.accent,
    this.accentText,
    this.returnKey,
    this.returnText,
    this.edge,
    required this.cornerText,
    required this.lockBorder,
    this.active,
    this.activeText,
    this.keyRadius = 7,
    this.weight = FontWeight.w500,
    required this.pad,
    required this.padTouched,
    required this.padEdge,
    this.buttons = false,
    this.padWidth = 1,
    this.words = false,
    this.mark = false,
    this.markText = const Color(0x00000000),
    this.led = const Color(0x00000000),
  });
}

const kLaptopSkinPlain = LaptopSkin(
  id: 'none',
  name: 'No skin',
  blurb: 'Laptop mode as it was: plain keys, full-width trackpad.',
  plain: true,
  lid: Color(0xFF000000),
  bezel: Color(0xFF000000),
  hinge: Color(0xFF101216),
  hingeDot: Color(0xFF101216),
  deck: Color(0xFF101216),
  tray: Color(0xFF101216),
  key: Color(0xFF2A2E36),
  keyText: Color(0xFFE8EAEE),
  mod: Color(0xFF1D2026),
  modText: Color(0xFFE8EAEE),
  stripText: Color(0xFF8D93A0),
  pressed: Color(0xFF4A5060),
  cornerText: Color(0xFF9AA1AE),
  lockBorder: Color(0xFFFFFFFF),
  pad: Color(0xFF1B1E24),
  padTouched: Color(0xFF23262D),
  padEdge: Color(0xFF30343D),
);

const kLaptopSkinGraphite = LaptopSkin(
  id: 'graphite',
  name: 'Graphite',
  blurb: 'Dark metal, black keys, blue Esc and Enter.',
  lid: Color(0xFF1B1D22),
  bezel: Color(0xFF050608),
  hinge: Color(0xFF0E0F12),
  hingeDot: Color(0xFF2C3038),
  deck: Color(0xFF24272D),
  tray: Color(0xFF121418),
  key: Color(0xFF2E323A),
  keyText: Color(0xFFF2F4F7),
  mod: Color(0xFF23262C),
  modText: Color(0xFFB9BFCA),
  stripText: Color(0xFFB9BFCA),
  pressed: Color(0xFF4A5060),
  accent: Color(0xFF5B9DFF),
  accentText: Color(0xFF0B1220),
  edge: Color(0xFF0A0B0D),
  cornerText: Color(0xFF9AA1AE),
  lockBorder: Color(0xFFFFFFFF),
  active: Color(0xFF5B9DFF),
  activeText: Color(0xFF0B1220),
  keyRadius: 6,
  weight: FontWeight.w600,
  pad: Color(0xFF1C1F24),
  padTouched: Color(0xFF262A31),
  padEdge: Color(0xFF3A3F49),
  buttons: true,
  padWidth: 0.4,
  words: false,
  mark: true,
  markText: Color(0xFF9AA1AE),
  led: Color(0xFF4FD1A5),
);

const kLaptopSkinChalk = LaptopSkin(
  id: 'chalk',
  name: 'Chalk',
  blurb: 'Warm off-white, cream keys, orange Esc and Enter.',
  lid: Color(0xFFE9E6DF),
  bezel: Color(0xFF17181B),
  hinge: Color(0xFFCFCBC2),
  hingeDot: Color(0xFFA9A498),
  deck: Color(0xFFF2EFE8),
  tray: Color(0xFFD8D4CA),
  key: Color(0xFFFBFAF7),
  keyText: Color(0xFF22242A),
  mod: Color(0xFFE6E2D9),
  modText: Color(0xFF45484F),
  stripText: Color(0xFF45484F),
  pressed: Color(0xFFC9C4B8),
  accent: Color(0xFFFF6B35),
  accentText: Color(0xFF2A1206),
  edge: Color(0xFFB5B0A4),
  cornerText: Color(0xFF6B6E76),
  lockBorder: Color(0xFF22242A),
  active: Color(0xFFFF6B35),
  activeText: Color(0xFF2A1206),
  keyRadius: 6,
  weight: FontWeight.w600,
  pad: Color(0xFFE7E3DA),
  padTouched: Color(0xFFDCD7CC),
  padEdge: Color(0xFFBDB8AC),
  buttons: true,
  padWidth: 0.4,
  mark: true,
  markText: Color(0xFF6B6E76),
  led: Color(0xFFFF6B35),
);

const kLaptopSkinAluminium = LaptopSkin(
  id: 'aluminium',
  name: 'Aluminium',
  blurb: 'Silver body, phone-style white keys, one large trackpad.',
  lid: Color(0xFFC9CBCF),
  bezel: Color(0xFF0A0A0B),
  hinge: Color(0xFF1C1C1E),
  hingeDot: Color(0xFF1C1C1E),
  deck: Color(0xFFD5D7DB),
  tray: Color(0xFFD1D3D9),
  key: Color(0xFFFFFFFF),
  keyText: Color(0xFF000000),
  mod: Color(0xFFABB0BA),
  modText: Color(0xFF000000),
  stripText: Color(0xFF000000),
  pressed: Color(0xFF8E939E),
  returnKey: Color(0xFF0A6FE8),
  returnText: Color(0xFFFFFFFF),
  edge: Color(0xFF898A8D),
  cornerText: Color(0xFF5A5D66),
  lockBorder: Color(0xFF000000),
  active: Color(0xFF0A6FE8),
  activeText: Color(0xFFFFFFFF),
  keyRadius: 6,
  weight: FontWeight.w400,
  pad: Color(0xFFCBCDD2),
  padTouched: Color(0xFFBFC1C7),
  padEdge: Color(0xFFAFB2B8),
  padWidth: 0.54,
  words: true,
);

const List<LaptopSkin> kLaptopSkins = [
  kLaptopSkinPlain,
  kLaptopSkinGraphite,
  kLaptopSkinChalk,
  kLaptopSkinAluminium,
];

LaptopSkin laptopSkinById(String id) =>
    kLaptopSkins.firstWhere((s) => s.id == id, orElse: () => kLaptopSkinPlain);

LaptopSkin getLaptopSkin() =>
    laptopSkinById(bind.mainGetLocalOption(key: kOptionLaptopSkin));

Future<void> setLaptopSkin(LaptopSkin skin) =>
    bind.mainSetLocalOption(key: kOptionLaptopSkin, value: skin.id);

/// The frame a skin puts round the remote picture: the lid, then a dark bezel
/// with rounded corners. The plain skin adds nothing.
class LaptopBezel extends StatelessWidget {
  final LaptopSkin skin;
  final Widget child;

  const LaptopBezel({Key? key, required this.skin, required this.child})
      : super(key: key);

  /// How much smaller than its box the picture is, across and down.
  static Size inset(LaptopSkin skin) =>
      skin.plain ? Size.zero : const Size(34, 32);

  @override
  Widget build(BuildContext context) {
    if (skin.plain) return child;
    return Container(
      color: skin.lid,
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 8),
      child: Container(
        padding: const EdgeInsets.all(7),
        decoration: BoxDecoration(
          color: skin.bezel,
          borderRadius: BorderRadius.circular(16),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: child,
        ),
      ),
    );
  }
}

/// The strip where a laptop's hinge would be, drawn at the crease.
class LaptopHinge extends StatelessWidget {
  final LaptopSkin skin;

  const LaptopHinge({Key? key, required this.skin}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 14,
      color: skin.hinge,
      alignment: Alignment.center,
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        for (var i = 0; i < 18; i++)
          Container(
            width: 4,
            height: 4,
            margin: const EdgeInsets.symmetric(horizontal: 2.5),
            decoration:
                BoxDecoration(color: skin.hingeDot, shape: BoxShape.circle),
          ),
      ]),
    );
  }
}

/// A small drawing of a skin on a half-folded phone, for the skins page.
class LaptopSkinPreview extends StatelessWidget {
  final LaptopSkin skin;

  const LaptopSkinPreview({Key? key, required this.skin}) : super(key: key);

  // One row of keys: wider first and last keys, and the Enter key coloured.
  Widget _row(int keys,
      {double first = 1, double last = 1, bool enter = false}) {
    return Expanded(
      child: Row(children: [
        for (var i = 0; i < keys; i++)
          Expanded(
            flex: ((i == 0 ? first : (i == keys - 1 ? last : 1)) * 10).round(),
            child: Container(
              margin: const EdgeInsets.all(1.5),
              decoration: BoxDecoration(
                color: i == keys - 1 && enter
                    ? (skin.returnKey ?? skin.accent ?? skin.mod)
                    : ((i == 0 && first > 1) || (i == keys - 1 && last > 1)
                        ? skin.mod
                        : skin.key),
                borderRadius: BorderRadius.circular(skin.plain ? 3 : 2.5),
                boxShadow: skin.edge == null
                    ? null
                    : [
                        BoxShadow(color: skin.edge!, offset: const Offset(0, 1))
                      ],
              ),
            ),
          ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screen = Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1B2A6B), Color(0xFF5B4BC4), Color(0xFFF08A5D)],
        ),
      ),
      child: Stack(children: [
        Positioned(
          left: 22,
          top: 26,
          width: 120,
          height: 84,
          child: Container(
              decoration: BoxDecoration(
                  color: Colors.white, borderRadius: BorderRadius.circular(5))),
        ),
        Positioned(
          right: 22,
          bottom: 30,
          width: 110,
          height: 78,
          child: Container(
              decoration: BoxDecoration(
                  color: Colors.white, borderRadius: BorderRadius.circular(5))),
        ),
      ]),
    );
    final keys = Column(children: [
      _row(13, last: 2),
      _row(13, first: 1.5, last: 1.5),
      _row(12, first: 1.8, last: 2.2, enter: true),
      _row(12, first: 2.2, last: 1.6),
    ]);
    final pad = Container(
      decoration: BoxDecoration(
        color: skin.pad,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: skin.padEdge),
      ),
    );
    return FittedBox(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: SizedBox(
          width: 330,
          height: 415,
          child: Column(children: [
            SizedBox(
                height: 207, child: LaptopBezel(skin: skin, child: screen)),
            if (!skin.plain)
              SizedBox(height: 8, child: Container(color: skin.hinge)),
            Expanded(
              child: Container(
                color: skin.deck,
                padding: const EdgeInsets.fromLTRB(9, 8, 9, 9),
                child: Column(children: [
                  Expanded(
                    flex: 62,
                    child: Container(
                      padding: EdgeInsets.all(skin.plain ? 0 : 4),
                      decoration: BoxDecoration(
                        color: skin.tray,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: keys,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Expanded(
                    flex: 38,
                    child: FractionallySizedBox(
                        widthFactor: skin.padWidth, child: pad),
                  ),
                ]),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

/// The skins page: every skin as a small half-folded phone. Tap one to see it
/// larger and choose it. Pops with the chosen skin, or null.
class LaptopSkinPage extends StatelessWidget {
  final LaptopSkin current;

  const LaptopSkinPage({Key? key, required this.current}) : super(key: key);

  Future<void> _open(BuildContext context, LaptopSkin skin) async {
    final use = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1B1D22),
        title: Text(skin.name, style: const TextStyle(color: Colors.white)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 320),
            child: LaptopSkinPreview(skin: skin),
          ),
          const SizedBox(height: 14),
          Text(skin.blurb,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFFB9BFCA), fontSize: 14)),
        ]),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: const Text('Back')),
          TextButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(skin.plain ? 'Use no skin' : 'Use this skin')),
        ],
      ),
    );
    if (use == true && context.mounted) Navigator.of(context).pop(skin);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF101216),
      appBar: AppBar(
        backgroundColor: const Color(0xFF101216),
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text('Skins'),
      ),
      body: SafeArea(
        child: GridView.extent(
          maxCrossAxisExtent: 230,
          padding: const EdgeInsets.all(16),
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: 0.66,
          children: [
            for (final skin in kLaptopSkins)
              InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => _open(context, skin),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1B1D22),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                        color: skin.id == current.id
                            ? const Color(0xFF5B9DFF)
                            : const Color(0xFF30343D),
                        width: skin.id == current.id ? 2 : 1),
                  ),
                  child: Column(children: [
                    Expanded(child: LaptopSkinPreview(skin: skin)),
                    const SizedBox(height: 8),
                    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      if (skin.id == current.id)
                        const Padding(
                          padding: EdgeInsets.only(right: 6),
                          child: Icon(Icons.check_circle,
                              size: 16, color: Color(0xFF5B9DFF)),
                        ),
                      Text(skin.name,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w600)),
                    ]),
                  ]),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
