import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

/// v7 characters FROM ZERO (owner verdict 2026-12-26 18:56: painted
/// sheet crops cannot become Duolingo-alive). Every character is now
/// rig-native: layered vector parts designed for animation — legs,
/// body, arms, head, eyes/pupils, brows, mouth — drawn in code with
/// big readable silhouettes and Persian storybook identity. Blink,
/// eye darts, brow acting, mouth states/visemes, squash-and-stretch,
/// arm gestures and real walk cycles (leg/arm swing, never sliding).
enum ToonState { idle, happy, sad, surprised, celebrate, thinking, laughing }

enum ToonHat { cap, scarf, flatCap, turban, hood, hair, skullcap }

enum ToonBeard { none, mustache, fullWhite, shortGrey, bigMustache }

enum ToonProp {
  none,
  lantern,
  cane,
  hammer,
  book,
  tray,
  tile,
  flower,
  carpet,
  herbs,
  scroll,
  hourglass,
}

class ToonDesign {
  final Color skin;
  final Color hair;
  final Color robe;
  final Color robeShade;
  final Color sash;
  final Color hatColor;
  final ToonHat hat;
  final ToonBeard beard;
  final ToonProp prop;
  final bool glasses;
  final bool apron;
  final bool backpack;
  final bool bird;
  final double bodyW; // 0.9 slim .. 1.18 stout
  final double headScale;
  const ToonDesign({
    required this.skin,
    required this.hair,
    required this.robe,
    required this.robeShade,
    required this.sash,
    required this.hatColor,
    this.hat = ToonHat.hair,
    this.beard = ToonBeard.none,
    this.prop = ToonProp.none,
    this.glasses = false,
    this.apron = false,
    this.backpack = false,
    this.bird = false,
    this.bodyW = 1,
    this.headScale = 1,
  });
}

const _skin1 = Color(0xFFF2B98A);
const _skin2 = Color(0xFFF6C9A0);
const _skin3 = Color(0xFFE8A87C);

const toonRahi = ToonDesign(
  skin: _skin1,
  hair: Color(0xFF3A2418),
  robe: Color(0xFF0E7C86),
  robeShade: Color(0xFF0A5E66),
  sash: Color(0xFFF08A24),
  hatColor: Color(0xFFF08A24),
  hat: ToonHat.cap,
  prop: ToonProp.lantern,
  backpack: true,
);
const toonNaneh = ToonDesign(
  skin: _skin2,
  hair: Color(0xFFF2EDE4),
  robe: Color(0xFF7B3FA0),
  robeShade: Color(0xFF5E2E7D),
  sash: Color(0xFFF6C453),
  hatColor: Color(0xFF9B4D8F),
  hat: ToonHat.scarf,
  prop: ToonProp.cane,
  glasses: true,
  apron: true,
  bodyW: 1.12,
  headScale: 1.04,
);
const toonOsta = ToonDesign(
  skin: _skin3,
  hair: Color(0xFF2E1B10),
  robe: Color(0xFFF3E3C2),
  robeShade: Color(0xFFD9BE8E),
  sash: Color(0xFF8A5A33),
  hatColor: Color(0xFF6B4A2F),
  hat: ToonHat.flatCap,
  beard: ToonBeard.bigMustache,
  prop: ToonProp.hammer,
  apron: true,
  bodyW: 1.16,
);
const toonNarrator = ToonDesign(
  skin: Color(0xFFEFC39B),
  hair: Color(0xFFF7F3EA),
  robe: Color(0xFF12808A),
  robeShade: Color(0xFF0C5F66),
  sash: Color(0xFFF6C453),
  hatColor: Color(0xFFF7F3EA),
  hat: ToonHat.turban,
  beard: ToonBeard.fullWhite,
  prop: ToonProp.book,
  glasses: true,
  bodyW: 1.05,
);
const toonHostTehran = ToonDesign(
  skin: _skin3,
  hair: Color(0xFF241610),
  robe: Color(0xFFB33A3A),
  robeShade: Color(0xFF8E2B2B),
  sash: Color(0xFFF6C453),
  hatColor: Color(0xFF3A2418),
  hat: ToonHat.hair,
  beard: ToonBeard.mustache,
  prop: ToonProp.tray,
  bodyW: 1.14,
);
const toonHostIsfahan = ToonDesign(
  skin: _skin1,
  hair: Color(0xFF2E1B10),
  robe: Color(0xFF1B7F9E),
  robeShade: Color(0xFF13617A),
  sash: Color(0xFF7FD1D9),
  hatColor: Color(0xFF0E5E74),
  hat: ToonHat.skullcap,
  beard: ToonBeard.mustache,
  prop: ToonProp.tile,
);
const toonHostShiraz = ToonDesign(
  skin: _skin2,
  hair: Color(0xFF4A2C17),
  robe: Color(0xFF3E8E4F),
  robeShade: Color(0xFF2E6E3C),
  sash: Color(0xFFF2A7BB),
  hatColor: Color(0xFF4A2C17),
  hat: ToonHat.hair,
  prop: ToonProp.flower,
  bird: true,
  bodyW: 0.94,
);
const toonHostTabriz = ToonDesign(
  skin: _skin3,
  hair: Color(0xFF1E130C),
  robe: Color(0xFF5B3A8E),
  robeShade: Color(0xFF452B6E),
  sash: Color(0xFFD94F4F),
  hatColor: Color(0xFF1E130C),
  hat: ToonHat.hair,
  beard: ToonBeard.mustache,
  prop: ToonProp.carpet,
  bodyW: 1.08,
);
const toonHostMashhad = ToonDesign(
  skin: Color(0xFFEFC39B),
  hair: Color(0xFFCFC8BC),
  robe: Color(0xFF8A5A33),
  robeShade: Color(0xFF6B4426),
  sash: Color(0xFF3E8E4F),
  hatColor: Color(0xFFF7F3EA),
  hat: ToonHat.skullcap,
  beard: ToonBeard.shortGrey,
  prop: ToonProp.herbs,
  glasses: true,
);
const toonHostYazd = ToonDesign(
  skin: _skin1,
  hair: Color(0xFF2E1B10),
  robe: Color(0xFF2E6FB3),
  robeShade: Color(0xFF215482),
  sash: Color(0xFFF6C453),
  hatColor: Color(0xFFF3E3C2),
  hat: ToonHat.skullcap,
  prop: ToonProp.scroll,
  bodyW: 0.96,
);
const toonVillain = ToonDesign(
  skin: Color(0xFF8E9BB5),
  hair: Color(0xFF1B2340),
  robe: Color(0xFF232B52),
  robeShade: Color(0xFF161C38),
  sash: Color(0xFF3EC6C6),
  hatColor: Color(0xFF2A3468),
  hat: ToonHat.hood,
  prop: ToonProp.hourglass,
  bodyW: 0.98,
);

ToonDesign toonForDir(String dir) => switch (dir) {
  'rahi' => toonRahi,
  'naneh' => toonNaneh,
  'osta' => toonOsta,
  'narrator' => toonNarrator,
  'host_tehran' => toonHostTehran,
  'host_isfahan' => toonHostIsfahan,
  'host_shiraz' => toonHostShiraz,
  'host_tabriz' => toonHostTabriz,
  'host_mashhad' => toonHostMashhad,
  'host_yazd' => toonHostYazd,
  'villain' => toonVillain,
  _ => toonRahi,
};

/// Pose parameters computed per frame by the animation driver.
class ToonPose {
  final double bob; // px, negative = up
  final double squash; // scaleY
  final double tilt; // body rad
  final double headTilt;
  final double headBob;
  final double blink; // 0 open .. 1 closed
  final double gazeX; // -1..1
  final double gazeY;
  final double browRaise; // -1 angry .. 1 raised
  final double mouthOpen; // 0..1
  final double mouthRound; // 0..1
  final double smile; // -1 sad .. 1 grin
  final double armL; // rad from hanging down, + = raise outward
  final double armR;
  final double elbowL; // forearm bend rad (hand toward face/body)
  final double elbowR;
  final double legSwing; // walk cycle -1..1, 0 idle
  final bool walking;
  const ToonPose({
    this.bob = 0,
    this.squash = 1,
    this.tilt = 0,
    this.headTilt = 0,
    this.headBob = 0,
    this.blink = 0,
    this.gazeX = 0,
    this.gazeY = 0,
    this.browRaise = 0,
    this.mouthOpen = 0,
    this.mouthRound = 0,
    this.smile = 0.5,
    this.armL = 0.12,
    this.armR = 0.12,
    this.elbowL = 0.25,
    this.elbowR = 0.25,
    this.legSwing = 0,
    this.walking = false,
  });
}

class ToonCharacter extends StatefulWidget {
  final ToonDesign design;
  final ToonState state;
  final double height;
  final bool talking;

  /// 0..1 mouth openness override (viseme timeline); null = auto.
  final double? mouthOpen;
  final double? mouthRound;
  final bool walking;
  final double phase;
  const ToonCharacter({
    super.key,
    required this.design,
    this.state = ToonState.idle,
    required this.height,
    this.talking = false,
    this.mouthOpen,
    this.mouthRound,
    this.walking = false,
    this.phase = 0,
  });

  @override
  State<ToonCharacter> createState() => _ToonCharacterState();
}

class _ToonCharacterState extends State<ToonCharacter>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  Timer? _blinkTimer;
  Timer? _dartTimer;
  Timer? _actTimer;
  bool _blinking = false;
  double _gazeX = 0, _gazeY = 0;
  int _act = 0; // idle acting beat: 0 normal 1 look 2 wave 3 think
  final _rng = math.Random();

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    )..repeat();
    _scheduleBlink();
    _scheduleDart();
    _scheduleAct();
  }

  void _scheduleBlink() {
    _blinkTimer?.cancel();
    _blinkTimer = Timer(Duration(milliseconds: 2200 + _rng.nextInt(2400)), () {
      if (!mounted) return;
      setState(() => _blinking = true);
      _blinkTimer = Timer(const Duration(milliseconds: 140), () {
        if (!mounted) return;
        setState(() => _blinking = false);
        _scheduleBlink();
      });
    });
  }

  void _scheduleDart() {
    _dartTimer?.cancel();
    _dartTimer = Timer(Duration(milliseconds: 1300 + _rng.nextInt(2000)), () {
      if (!mounted) return;
      setState(() {
        _gazeX = (_rng.nextInt(3) - 1).toDouble();
        _gazeY = _rng.nextInt(4) == 0 ? -0.7 : 0;
      });
      _scheduleDart();
    });
  }

  void _scheduleAct() {
    _actTimer?.cancel();
    _actTimer = Timer(Duration(milliseconds: 3600 + _rng.nextInt(3200)), () {
      if (!mounted) return;
      setState(() => _act = _rng.nextInt(4));
      _actTimer = Timer(const Duration(milliseconds: 1900), () {
        if (!mounted) return;
        setState(() => _act = 0);
        _scheduleAct();
      });
    });
  }

  @override
  void dispose() {
    _blinkTimer?.cancel();
    _dartTimer?.cancel();
    _actTimer?.cancel();
    _c.dispose();
    super.dispose();
  }

  ToonPose _pose(double t, double h, bool reduce) {
    final ph = t * math.pi * 2;
    final s = widget.state;
    final celebrate =
        s == ToonState.celebrate || s == ToonState.laughing;
    final sad = s == ToonState.sad;
    final surprised = s == ToonState.surprised;
    final thinking = s == ToonState.thinking || _act == 3;
    final walking = widget.walking && !reduce;
    // Walk: 2 steps per loop; legs scissor, arms counter-swing,
    // body bobs twice, slight forward lean.
    final step = math.sin(ph * 2);
    final bob = walking
        ? -math.sin(ph * 4).abs() * h * 0.022
        : celebrate
        ? -math.sin(ph * 2).abs() * h * 0.09
        : -math.sin(ph).abs() * h * (sad ? 0.006 : 0.02);
    final squash = walking
        ? 1 + math.sin(ph * 4 + 0.7) * 0.03
        : 1 + math.sin(ph * 2 + 0.8) * (celebrate ? 0.055 : 0.03);
    final talkBounce = widget.talking && !reduce
        ? math.sin(ph * 7) * 0.5 + 0.5
        : 0.0;
    double armL = 0.14 + math.sin(ph + 0.5) * 0.10;
    double armR = 0.14 + math.sin(ph + 2.2) * 0.10;
    if (walking) {
      armL = 0.18 + step * 0.55;
      armR = 0.18 - step * 0.55;
    } else if (celebrate) {
      armL = 2.55 + math.sin(ph * 4) * 0.35;
      armR = 2.55 + math.cos(ph * 4) * 0.35;
    } else if (surprised) {
      armL = 1.15;
      armR = 1.15;
    } else if (thinking) {
      armL = 0.25;
      armR = 2.15; // hand to chin
    } else if (_act == 2 && !widget.talking) {
      armR = 2.5 + math.sin(ph * 6) * 0.45; // wave
    } else if (widget.talking) {
      // Speaking gestures (owner priority): beat-driven hand acting —
      // open-palm raises, pointing, counting, both-hands emphasis —
      // synced to the mouth bounce, elbows bending naturally.
      final beat = (t * 7).floor() % 4;
      switch (beat) {
        case 0: // right hand explains, palm up
          armR = 0.85 + talkBounce * 0.35;
          armL = 0.30;
        case 1: // left hand answers
          armL = 0.85 + talkBounce * 0.35;
          armR = 0.30;
        case 2: // both hands open wide (emphasis)
          armL = 1.05 + talkBounce * 0.30;
          armR = 1.05 + talkBounce * 0.30;
        default: // point + count
          armR = 1.45 + talkBounce * 0.22;
          armL = 0.55;
      }
    } else if (sad) {
      armL = 0.04;
      armR = 0.04;
    }
    final mouthAuto = widget.talking && !reduce
        ? (0.25 + 0.75 * (math.sin(ph * 9.3) * 0.5 + 0.5) *
              (math.sin(ph * 2.7) > -0.4 ? 1 : 0.15))
        : celebrate
        ? 0.75
        : surprised
        ? 0.55
        : 0.0;
    return ToonPose(
      bob: bob,
      squash: squash,
      tilt: walking
          ? 0.045 + step * 0.02
          : math.sin(ph + 0.6) * (sad ? 0.012 : 0.03),
      headTilt:
          math.sin(ph * 0.5 + 1.1) * 0.07 +
          (thinking ? 0.16 : 0) +
          (widget.talking ? math.sin(ph * 3.5) * 0.035 : 0) +
          (_act == 1 ? _gazeX * 0.10 : 0),
      headBob:
          math.sin(ph * 2 + 0.4) * h * 0.008 +
          (sad ? h * 0.02 : 0) +
          (surprised ? -h * 0.015 : 0),
      blink: (_blinking || s == ToonState.laughing) ? 1 : 0,
      gazeX: thinking ? 0.8 : _gazeX,
      gazeY: thinking ? -0.8 : (sad ? 0.7 : _gazeY),
      browRaise: surprised || celebrate
          ? 1
          : sad
          ? -0.7
          : thinking
          ? 0.35
          : 0.1,
      mouthOpen: widget.mouthOpen ?? mouthAuto,
      mouthRound: widget.mouthRound ?? (surprised ? 0.9 : 0),
      smile: sad
          ? -0.8
          : celebrate || s == ToonState.happy
          ? 1
          : surprised
          ? 0
          : 0.55,
      armL: armL,
      armR: armR,
      elbowL: thinking
          ? 0.4
          : celebrate
          ? 0.35 + math.sin(ph * 4) * 0.25
          : widget.talking
          ? 0.85 + talkBounce * 0.55
          : walking
          ? 0.35
          : 0.30 + math.sin(ph + 1) * 0.12,
      elbowR: thinking
          ? 2.35
          : celebrate
          ? 0.35 + math.cos(ph * 4) * 0.25
          : widget.talking
          ? 0.85 + (1 - talkBounce) * 0.55
          : walking
          ? 0.35
          : 0.30 + math.cos(ph + 1) * 0.12,
      legSwing: walking ? step : 0,
      walking: walking,
    );
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.of(context).disableAnimations;
    final h = widget.height;
    final w = h * 0.74;
    return RepaintBoundary(
      child: SizedBox(
        width: w,
        height: h,
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            final t = reduce ? 0.18 : (_c.value + widget.phase) % 1.0;
            return CustomPaint(
              size: Size(w, h),
              painter: _ToonPainter(
                design: widget.design,
                pose: _pose(t, h, reduce),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ToonPainter extends CustomPainter {
  final ToonDesign design;
  final ToonPose pose;
  _ToonPainter({required this.design, required this.pose});

  Paint _f(Color c) => Paint()
    ..color = c
    ..isAntiAlias = true;

  // Tidy soft outline (owner: cleaner/neater characters 2026-12-26).
  Paint _grad(Color a, Color b, Rect r) => Paint()
    ..shader = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [a, b],
    ).createShader(r)
    ..isAntiAlias = true;

  Paint _o(Color c, double u) => Paint()
    ..color = c.withValues(alpha: 0.35)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 0.9 * u
    ..strokeJoin = StrokeJoin.round
    ..isAntiAlias = true;

  @override
  void paint(Canvas canvas, Size size) {
    final h = size.height;
    final u = h / 100;
    final cx = size.width / 2;
    final ground = h * 0.99;
    final d = design;
    final p = pose;
    // Contact shadow, shrinks as the character hops.
    final lift = (-p.bob / h).clamp(0.0, 0.12);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, ground - u * 1.2),
        width: u * (52 - lift * 160),
        height: u * 6.5,
      ),
      _f(const Color(0xFF402A12).withValues(alpha: 0.30 - lift * 1.2)),
    );
    canvas.save();
    canvas.translate(cx, ground + p.bob);
    canvas.rotate(p.tilt);
    canvas.scale(2 - p.squash, p.squash);
    // Local space: origin at ground center, y up is negative, unit u.
    if (d.backpack) _backpack(canvas, u);
    _leg(canvas, u, -1, p.legSwing);
    _leg(canvas, u, 1, -p.legSwing);
    _arm(canvas, u, -1, p.armL, back: true);
    _body(canvas, u);
    _arm(canvas, u, 1, p.armR, back: false);
    _head(canvas, u);
    if (d.bird) _bird(canvas, u);
    canvas.restore();
  }

  void _backpack(Canvas c, double u) {
    final r = RRect.fromRectAndRadius(
      Rect.fromLTWH(-27 * u, -56 * u, 15 * u, 30 * u),
      Radius.circular(6 * u),
    );
    c.drawRRect(r, _f(const Color(0xFF9A6B3F)));
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(-27 * u, -56 * u, 15 * u, 11 * u),
        Radius.circular(6 * u),
      ),
      _f(const Color(0xFF7D5530)),
    );
    // Rolled mat on top.
    c.drawOval(
      Rect.fromCenter(
        center: Offset(-19.5 * u, -58 * u),
        width: 13 * u,
        height: 7 * u,
      ),
      _f(const Color(0xFFC94F4F)),
    );
    c.drawCircle(Offset(-19.5 * u, -58 * u), 2.2 * u, _f(const Color(0xFFF3E3C2)));
  }

  void _leg(Canvas c, double u, int side, double swing) {
    final d = design;
    c.save();
    c.translate(side * 7.5 * u * d.bodyW, -17 * u);
    c.rotate(swing * 0.55 * side.sign * -1 * (side > 0 ? 1 : 1));
    // Trouser leg.
    final leg = Path()
      ..moveTo(-4.6 * u, 0)
      ..lineTo(4.6 * u, 0)
      ..lineTo(3.8 * u, 13 * u)
      ..quadraticBezierTo(0, 15 * u, -3.8 * u, 13 * u)
      ..close();
    c.drawPath(leg, _f(d.robeShade));
    // Shoe with toe pointing outward.
    final shoe = Path()
      ..moveTo(-4.4 * u, 12.5 * u)
      ..quadraticBezierTo(side * 8.5 * u, 12.8 * u, side * 8.8 * u, 15.4 * u)
      ..quadraticBezierTo(side * 8.8 * u, 17.2 * u, side * 5 * u, 17.2 * u)
      ..lineTo(-4.4 * u, 17.2 * u)
      ..close();
    c.drawPath(shoe, _f(const Color(0xFF6B4426)));
    c.restore();
  }

  Offset _handPos(double u, int side, double armAngle, double elbow) {
    final sx = side * 16.5 * u * design.bodyW;
    final sy = -50 * u;
    final upper = 14 * u, fore = 12.5 * u;
    final ex = sx + math.sin(armAngle) * side * upper;
    final ey = sy + math.cos(armAngle) * upper;
    final fa = armAngle - elbow; // forearm bends inward/up
    return Offset(
      ex + math.sin(fa) * side * fore,
      ey + math.cos(fa) * fore,
    );
  }

  void _arm(Canvas c, double u, int side, double angle, {required bool back}) {
    final d = design;
    final elbow = side < 0 ? pose.elbowL : pose.elbowR;
    final sx = side * 16.5 * u * d.bodyW;
    c.save();
    c.translate(sx, -50 * u);
    c.rotate(-side * angle);
    // Upper arm sleeve.
    final sleeve = Path()
      ..moveTo(-5.8 * u, -2 * u)
      ..quadraticBezierTo(0, -7.2 * u, 5.8 * u, -2 * u)
      ..quadraticBezierTo(5.6 * u, 6 * u, 4.4 * u, 13 * u)
      ..quadraticBezierTo(0, 16.2 * u, -4.4 * u, 13 * u)
      ..quadraticBezierTo(-5.6 * u, 6 * u, -5.8 * u, -2 * u)
      ..close();
    c.drawPath(sleeve, _f(back ? d.robeShade : d.robe));
    c.drawPath(sleeve, _o(d.robeShade, u));
    // Forearm: bends at the elbow toward the body/face.
    c.save();
    c.translate(0, 13.5 * u);
    c.rotate(side * elbow);
    final fore = Path()
      ..moveTo(-4.2 * u, -1 * u)
      ..quadraticBezierTo(0, -2.6 * u, 4.2 * u, -1 * u)
      ..quadraticBezierTo(4.1 * u, 5 * u, 3.4 * u, 10.5 * u)
      ..quadraticBezierTo(0, 13.2 * u, -3.4 * u, 10.5 * u)
      ..quadraticBezierTo(-4.1 * u, 5 * u, -4.2 * u, -1 * u)
      ..close();
    c.drawPath(fore, _f(back ? d.robeShade : d.robe));
    c.drawPath(fore, _o(d.robeShade, u));
    // Rounded cuff.
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(-3.7 * u, 8.4 * u, 7.4 * u, 3.6 * u),
        Radius.circular(1.8 * u),
      ),
      _f(d.sash),
    );
    // Hand: palm + finger bumps + thumb (gesture-readable).
    c.drawCircle(Offset(0, 15.5 * u), 4.4 * u, _f(d.skin));
    for (var i = -1; i <= 1; i++) {
      c.drawCircle(Offset(i * 2.7 * u, 19.2 * u), 1.65 * u, _f(d.skin));
    }
    c.drawCircle(Offset(-side * 4.3 * u, 15.8 * u), 1.9 * u, _f(d.skin));
    c.restore();
    c.restore();
    if (!back && d.prop != ToonProp.none) {
      _prop(c, u, _handPos(u, side, angle, elbow));
    }
  }

  void _body(Canvas c, double u) {
    final d = design;
    final bw = d.bodyW;
    // Tunic: rounded trapezoid, shoulders narrower than hem.
    final body = Path()
      ..moveTo(-15 * u * bw, -54 * u)
      ..quadraticBezierTo(0, -59 * u, 15 * u * bw, -54 * u)
      ..quadraticBezierTo(20 * u * bw, -34 * u, 19.5 * u * bw, -15 * u)
      ..quadraticBezierTo(0, -10.5 * u, -19.5 * u * bw, -15 * u)
      ..quadraticBezierTo(-20 * u * bw, -34 * u, -15 * u * bw, -54 * u)
      ..close();
    c.drawPath(
      body,
      _grad(
        Color.lerp(d.robe, Colors.white, 0.16)!,
        d.robeShade,
        Rect.fromLTWH(-20 * u * bw, -60 * u, 40 * u * bw, 52 * u),
      ),
    );
    c.drawPath(body, _o(d.robeShade, u));
    // Side shade for roundness.
    c.save();
    c.clipPath(body);
    c.drawRect(
      Rect.fromLTWH(8 * u * bw, -60 * u, 14 * u * bw, 52 * u),
      _f(d.robeShade.withValues(alpha: 0.55)),
    );
    c.drawRect(
      Rect.fromLTWH(-20 * u * bw, -60 * u, 6 * u * bw, 52 * u),
      _f(Colors.white.withValues(alpha: 0.10)),
    );
    // Hem trim diamonds.
    for (var i = -3; i <= 3; i++) {
      final x = i * 5.4 * u * bw;
      final dia = Path()
        ..moveTo(x, -19.5 * u)
        ..lineTo(x + 2.1 * u, -16.8 * u)
        ..lineTo(x, -14.1 * u)
        ..lineTo(x - 2.1 * u, -16.8 * u)
        ..close();
      c.drawPath(dia, _f(d.sash.withValues(alpha: 0.85)));
    }
    c.restore();
    if (d.apron) {
      final apron = Path()
        ..moveTo(-10.5 * u * bw, -47 * u)
        ..lineTo(10.5 * u * bw, -47 * u)
        ..quadraticBezierTo(13 * u * bw, -28 * u, 12 * u * bw, -16 * u)
        ..quadraticBezierTo(0, -12.5 * u, -12 * u * bw, -16 * u)
        ..quadraticBezierTo(-13 * u * bw, -28 * u, -10.5 * u * bw, -47 * u)
        ..close();
      c.drawPath(
        apron,
        _f(d.hat == ToonHat.scarf
            ? const Color(0xFFFFF3DC)
            : const Color(0xFF9A6B3F)),
      );
      // Apron pocket.
      c.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(0, -24 * u),
            width: 11 * u,
            height: 8 * u,
          ),
          Radius.circular(2 * u),
        ),
        _f(const Color(0xFF000000).withValues(alpha: 0.10)),
      );
    }
    // Collar V.
    final collar = Path()
      ..moveTo(-7.5 * u, -56.5 * u)
      ..lineTo(0, -47 * u)
      ..lineTo(7.5 * u, -56.5 * u)
      ..lineTo(4.6 * u, -57.5 * u)
      ..lineTo(0, -50.5 * u)
      ..lineTo(-4.6 * u, -57.5 * u)
      ..close();
    c.drawPath(collar, _f(d.sash));
    // Sash band + knot + tails (follow-through sway).
    c.save();
    c.clipPath(body);
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(-19 * u * bw, -33.2 * u, 38 * u * bw, 6.8 * u),
        Radius.circular(3.4 * u),
      ),
      _f(d.sash),
    );
    c.restore();
    c.drawCircle(Offset(9 * u * bw, -29.8 * u), 3.6 * u, _f(d.sash));
    final sway = math.sin(pose.tilt * 22) * 1.6 * u;
    for (final s in [-1, 1]) {
      final tail = Path()
        ..moveTo((9 + s * 1.8) * u * bw, -27 * u)
        ..quadraticBezierTo(
          (10.5 + s * 3) * u * bw + sway,
          -20 * u,
          (9.5 + s * 2.4) * u * bw + sway,
          -15.5 * u,
        )
        ..lineTo((7.5 + s * 1.2) * u * bw + sway * 0.6, -16.5 * u)
        ..quadraticBezierTo(
          (7.8 + s * 1.4) * u * bw,
          -21 * u,
          (7.6 + s * 1.2) * u * bw,
          -27 * u,
        )
        ..close();
      c.drawPath(tail, _f(d.sash));
    }
  }

  void _head(Canvas c, double u) {
    final d = design;
    final p = pose;
    c.save();
    c.translate(0, -56 * u + p.headBob);
    c.rotate(p.headTilt);
    final hs = d.headScale;
    final hr = 16.5 * u * hs; // head radius
    final cy = -15 * u * hs; // head center rel. neck
    // Beard mass behind jaw.
    if (d.beard == ToonBeard.fullWhite || d.beard == ToonBeard.shortGrey) {
      final len = d.beard == ToonBeard.fullWhite ? 15 * u : 8 * u;
      final beard = Path()
        ..moveTo(-hr * 0.92, cy + hr * 0.05)
        ..quadraticBezierTo(-hr * 0.95, cy + hr + len * 0.6, 0, cy + hr + len)
        ..quadraticBezierTo(hr * 0.95, cy + hr + len * 0.6, hr * 0.92, cy + hr * 0.05)
        ..quadraticBezierTo(0, cy + hr * 0.55, -hr * 0.92, cy + hr * 0.05)
        ..close();
      c.drawPath(beard, _f(d.hair));
    }
    // Scarf drape behind shoulders.
    if (d.hat == ToonHat.scarf) {
      final drape = Path()
        ..moveTo(-hr * 1.02, cy - hr * 0.4)
        ..quadraticBezierTo(-hr * 1.18, cy + hr * 1.15, -hr * 0.72, cy + hr * 1.5)
        ..lineTo(hr * 0.72, cy + hr * 1.5)
        ..quadraticBezierTo(hr * 1.18, cy + hr * 1.15, hr * 1.02, cy - hr * 0.4)
        ..close();
      c.drawPath(drape, _f(d.hatColor));
    }
    // Ears.
    for (final s in [-1, 1]) {
      c.drawCircle(Offset(s * hr * 0.98, cy + hr * 0.08), hr * 0.20, _f(d.skin));
    }
    // Face.
    final faceRect = Rect.fromCenter(
      center: Offset(0, cy),
      width: hr * 2,
      height: hr * 2.08,
    );
    c.drawOval(
      faceRect,
      _grad(
        Color.lerp(d.skin, Colors.white, 0.22)!,
        Color.lerp(d.skin, const Color(0xFFC97E4E), 0.28)!,
        faceRect,
      ),
    );
    c.drawOval(faceRect, _o(const Color(0xFFC97E4E), u));
    // Soft cheek shade + blush.
    for (final s in [-1, 1]) {
      c.drawOval(
        Rect.fromCenter(
          center: Offset(s * hr * 0.58, cy + hr * 0.34),
          width: hr * 0.52,
          height: hr * 0.30,
        ),
        _f(const Color(0xFFF08A6B).withValues(alpha: 0.35)),
      );
    }
    _hairHat(c, u, hr, cy);
    _face(c, u, hr, cy);
    c.restore();
  }

  void _hairHat(Canvas c, double u, double hr, double cy) {
    final d = design;
    switch (d.hat) {
      case ToonHat.cap:
        // Arakchin cap with embroidered band + hair tufts.
        for (final s in [-1, 1]) {
          c.drawOval(
            Rect.fromCenter(
              center: Offset(s * hr * 0.88, cy - hr * 0.28),
              width: hr * 0.42,
              height: hr * 0.72,
            ),
            _f(d.hair),
          );
        }
        final cap = Path()
          ..moveTo(-hr * 0.94, cy - hr * 0.42)
          ..quadraticBezierTo(-hr * 0.9, cy - hr * 1.28, 0, cy - hr * 1.30)
          ..quadraticBezierTo(hr * 0.9, cy - hr * 1.28, hr * 0.94, cy - hr * 0.42)
          ..quadraticBezierTo(0, cy - hr * 0.66, -hr * 0.94, cy - hr * 0.42)
          ..close();
        c.drawPath(cap, _f(d.hatColor));
        c.save();
        c.clipPath(cap);
        c.drawRect(
          Rect.fromLTWH(-hr, cy - hr * 0.72, hr * 2, hr * 0.30),
          _f(const Color(0xFFB35F14)),
        );
        for (var i = -3; i <= 3; i++) {
          final x = i * hr * 0.26;
          final dia = Path()
            ..moveTo(x, cy - hr * 0.70)
            ..lineTo(x + hr * 0.09, cy - hr * 0.57)
            ..lineTo(x, cy - hr * 0.44)
            ..lineTo(x - hr * 0.09, cy - hr * 0.57)
            ..close();
          c.drawPath(dia, _f(const Color(0xFFFFE3B0)));
        }
        c.restore();
      case ToonHat.scarf:
        final scarf = Path()
          ..moveTo(-hr * 1.04, cy + hr * 0.18)
          ..quadraticBezierTo(-hr * 1.10, cy - hr * 1.22, 0, cy - hr * 1.26)
          ..quadraticBezierTo(hr * 1.10, cy - hr * 1.22, hr * 1.04, cy + hr * 0.18)
          ..quadraticBezierTo(hr * 0.55, cy - hr * 0.52, 0, cy - hr * 0.55)
          ..quadraticBezierTo(-hr * 0.55, cy - hr * 0.52, -hr * 1.04, cy + hr * 0.18)
          ..close();
        c.drawPath(scarf, _f(d.hatColor));
        // Floral dots.
        final dots = [
          (-0.62, -0.95), (-0.2, -1.12), (0.28, -1.05), (0.68, -0.85),
          (-0.85, -0.45), (0.88, -0.4), (-0.42, -0.78), (0.5, -0.7),
        ];
        for (final (dx, dy) in dots) {
          c.drawCircle(
            Offset(dx * hr, cy + dy * hr),
            hr * 0.085,
            _f(const Color(0xFFF6C453)),
          );
          c.drawCircle(
            Offset(dx * hr, cy + dy * hr),
            hr * 0.04,
            _f(const Color(0xFFFFF3DC)),
          );
        }
        // Knot under chin.
        c.drawCircle(Offset(0, cy + hr * 0.92), hr * 0.20, _f(d.hatColor));
      case ToonHat.flatCap:
        final cap = Path()
          ..moveTo(-hr * 0.98, cy - hr * 0.52)
          ..quadraticBezierTo(-hr * 0.92, cy - hr * 1.24, 0, cy - hr * 1.26)
          ..quadraticBezierTo(hr * 0.92, cy - hr * 1.24, hr * 0.98, cy - hr * 0.52)
          ..close();
        c.drawPath(cap, _f(d.hatColor));
        c.drawOval(
          Rect.fromCenter(
            center: Offset(0, cy - hr * 0.52),
            width: hr * 2.06,
            height: hr * 0.34,
          ),
          _f(const Color(0xFF553A24)),
        );
      case ToonHat.turban:
        for (var i = 0; i < 3; i++) {
          c.drawOval(
            Rect.fromCenter(
              center: Offset(0, cy - hr * (0.62 + i * 0.30)),
              width: hr * (2.02 - i * 0.22),
              height: hr * 0.52,
            ),
            _f(i.isEven ? d.hatColor : const Color(0xFFE8DFCE)),
          );
        }
        c.drawCircle(
          Offset(0, cy - hr * 0.72),
          hr * 0.13,
          _f(const Color(0xFF12808A)),
        );
      case ToonHat.skullcap:
        final cap = Path()
          ..moveTo(-hr * 0.92, cy - hr * 0.48)
          ..quadraticBezierTo(-hr * 0.85, cy - hr * 1.18, 0, cy - hr * 1.20)
          ..quadraticBezierTo(hr * 0.85, cy - hr * 1.18, hr * 0.92, cy - hr * 0.48)
          ..quadraticBezierTo(0, cy - hr * 0.70, -hr * 0.92, cy - hr * 0.48)
          ..close();
        c.drawPath(cap, _f(d.hatColor));
        for (var i = -2; i <= 2; i++) {
          c.drawCircle(
            Offset(i * hr * 0.34, cy - hr * 0.82),
            hr * 0.07,
            _f(d.sash),
          );
        }
      case ToonHat.hood:
        final hood = Path()
          ..moveTo(-hr * 1.22, cy + hr * 1.35)
          ..quadraticBezierTo(-hr * 1.30, cy - hr * 1.05, 0, cy - hr * 1.42)
          ..quadraticBezierTo(hr * 1.30, cy - hr * 1.05, hr * 1.22, cy + hr * 1.35)
          ..quadraticBezierTo(hr * 0.8, cy + hr * 0.95, hr * 0.86, cy - hr * 0.1)
          ..quadraticBezierTo(hr * 0.8, cy - hr * 0.95, 0, cy - hr * 1.02)
          ..quadraticBezierTo(-hr * 0.8, cy - hr * 0.95, -hr * 0.86, cy - hr * 0.1)
          ..quadraticBezierTo(-hr * 0.8, cy + hr * 0.95, -hr * 1.22, cy + hr * 1.35)
          ..close();
        c.drawPath(hood, _f(d.hatColor));
      case ToonHat.hair:
        final hair = Path()
          ..moveTo(-hr * 0.98, cy - hr * 0.18)
          ..quadraticBezierTo(-hr * 1.02, cy - hr * 1.15, -hr * 0.3, cy - hr * 1.22)
          ..quadraticBezierTo(hr * 0.15, cy - hr * 0.86, hr * 0.45, cy - hr * 1.14)
          ..quadraticBezierTo(hr * 1.02, cy - hr * 1.05, hr * 0.98, cy - hr * 0.18)
          ..quadraticBezierTo(hr * 0.72, cy - hr * 0.62, hr * 0.4, cy - hr * 0.55)
          ..quadraticBezierTo(0, cy - hr * 0.78, -hr * 0.45, cy - hr * 0.55)
          ..quadraticBezierTo(-hr * 0.75, cy - hr * 0.62, -hr * 0.98, cy - hr * 0.18)
          ..close();
        c.drawPath(hair, _f(d.hair));
    }
  }

  void _face(Canvas c, double u, double hr, double cy) {
    final d = design;
    final p = pose;
    final villain = d.hat == ToonHat.hood;
    final eyeY = cy - hr * 0.02;
    final eyeDX = hr * 0.38;
    // Brows.
    final browPaint = Paint()
      ..color = villain ? d.sash : d.hair
      ..style = PaintingStyle.stroke
      ..strokeWidth = hr * 0.11
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;
    for (final s in [-1, 1]) {
      final bx = s * eyeDX;
      final by = eyeY - hr * (0.34 + p.browRaise * 0.10);
      final inner = p.browRaise < 0 ? hr * 0.14 : -p.browRaise * hr * 0.05;
      final brow = Path()
        ..moveTo(bx - s * hr * 0.24, by + inner)
        ..quadraticBezierTo(bx, by - hr * 0.10, bx + s * hr * 0.24, by);
      c.drawPath(brow, browPaint);
    }
    // Eyes: white, iris, pupil, highlight; blink squashes shut.
    final open = (1 - p.blink).clamp(0.06, 1.0);
    for (final s in [-1, 1]) {
      final ex = s * eyeDX;
      if (villain && s < 0) {
        // The unnamed traveler: one turquoise eye glows, other shadow.
        c.drawOval(
          Rect.fromCenter(center: Offset(ex, eyeY), width: hr * 0.4, height: hr * 0.16),
          _f(const Color(0xFF10162E)),
        );
        continue;
      }
      final ew = hr * 0.46, eh = hr * 0.56 * open;
      c.drawOval(
        Rect.fromCenter(center: Offset(ex, eyeY), width: ew, height: eh),
        _f(Colors.white),
      );
      if (open > 0.25) {
        final px = ex + p.gazeX * hr * 0.10;
        final py = eyeY + p.gazeY * hr * 0.09;
        c.drawCircle(
          Offset(px, py),
          hr * 0.17,
          _f(villain ? const Color(0xFF3EC6C6) : const Color(0xFF6B3F1D)),
        );
        c.drawCircle(
          Offset(px, py),
          hr * 0.125,
          _f(villain ? const Color(0xFF1E8E8E) : const Color(0xFF3E2410)),
        );
        c.drawCircle(Offset(px, py), hr * 0.085, _f(const Color(0xFF1A1008)));
        c.drawCircle(
          Offset(px + hr * 0.055, py - hr * 0.065),
          hr * 0.052,
          _f(Colors.white),
        );
        c.drawCircle(
          Offset(px - hr * 0.045, py + hr * 0.05),
          hr * 0.026,
          _f(Colors.white.withValues(alpha: 0.85)),
        );
        // Upper lash line.
        final lash = Path()
          ..moveTo(ex - ew / 2, eyeY - eh * 0.18)
          ..quadraticBezierTo(ex, eyeY - eh * 0.62, ex + ew / 2, eyeY - eh * 0.18);
        c.drawPath(
          lash,
          Paint()
            ..color = const Color(0xFF3E2410)
            ..style = PaintingStyle.stroke
            ..strokeWidth = hr * 0.055
            ..strokeCap = StrokeCap.round
            ..isAntiAlias = true,
        );
      } else {
        final lid = Path()
          ..moveTo(ex - ew / 2, eyeY)
          ..quadraticBezierTo(ex, eyeY + hr * 0.10, ex + ew / 2, eyeY);
        c.drawPath(
          lid,
          Paint()
            ..color = const Color(0xFF4A2C17)
            ..style = PaintingStyle.stroke
            ..strokeWidth = hr * 0.07
            ..strokeCap = StrokeCap.round,
        );
      }
    }
    // Glasses.
    if (d.glasses) {
      final gp = Paint()
        ..color = const Color(0xFF6B3FA0)
        ..style = PaintingStyle.stroke
        ..strokeWidth = hr * 0.075
        ..isAntiAlias = true;
      for (final s in [-1, 1]) {
        c.drawCircle(Offset(s * eyeDX, eyeY), hr * 0.34, gp);
      }
      c.drawLine(Offset(-eyeDX + hr * 0.34, eyeY), Offset(eyeDX - hr * 0.34, eyeY), gp);
    }
    // Nose.
    final nose = Path()
      ..moveTo(hr * 0.05, cy + hr * 0.16)
      ..quadraticBezierTo(hr * 0.16, cy + hr * 0.34, 0, cy + hr * 0.38);
    c.drawPath(
      nose,
      Paint()
        ..color = const Color(0xFFC97E4E)
        ..style = PaintingStyle.stroke
        ..strokeWidth = hr * 0.07
        ..strokeCap = StrokeCap.round,
    );
    _mouth(c, u, hr, cy);
    // Mustache over the mouth's top edge.
    if (d.beard == ToonBeard.mustache || d.beard == ToonBeard.bigMustache) {
      final big = d.beard == ToonBeard.bigMustache;
      final my = cy + hr * 0.50;
      for (final s in [-1, 1]) {
        final m = Path()
          ..moveTo(0, my)
          ..quadraticBezierTo(
            s * hr * (big ? 0.62 : 0.45),
            my - hr * 0.16,
            s * hr * (big ? 0.78 : 0.55),
            my + hr * (big ? 0.22 : 0.10),
          )
          ..quadraticBezierTo(
            s * hr * (big ? 0.5 : 0.36),
            my + hr * 0.20,
            0,
            my + hr * 0.14,
          )
          ..close();
        c.drawPath(m, _f(d.hair));
      }
    }
  }

  void _mouth(Canvas c, double u, double hr, double cy) {
    final p = pose;
    final my = cy + hr * 0.60;
    final open = p.mouthOpen.clamp(0.0, 1.0);
    final w = hr * (0.52 + p.smile * 0.16 - p.mouthRound * 0.30);
    if (open < 0.08) {
      final lip = Paint()
        ..color = const Color(0xFFA34A3A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = hr * 0.085
        ..strokeCap = StrokeCap.round
        ..isAntiAlias = true;
      final lift = p.smile * hr * 0.16;
      final path = Path()
        ..moveTo(-w / 2, my - lift * 0.35)
        ..quadraticBezierTo(0, my + lift, w / 2, my - lift * 0.35);
      c.drawPath(path, lip);
      return;
    }
    final hgt = hr * (0.16 + open * 0.52);
    final rect = Rect.fromCenter(center: Offset(0, my + hgt * 0.18), width: w, height: hgt);
    final mouth = Path()
      ..moveTo(rect.left, rect.center.dy)
      ..quadraticBezierTo(0, rect.top - hgt * 0.18, rect.right, rect.center.dy)
      ..quadraticBezierTo(0, rect.bottom + hgt * 0.22, rect.left, rect.center.dy)
      ..close();
    c.save();
    c.clipPath(mouth);
    c.drawRect(rect.inflate(hr * 0.2), _f(const Color(0xFF6E2B26)));
    if (open > 0.3) {
      c.drawOval(
        Rect.fromCenter(
          center: Offset(0, rect.bottom - hgt * 0.08),
          width: w * 0.62,
          height: hgt * 0.55,
        ),
        _f(const Color(0xFFD96A5E)),
      );
    }
    // Upper teeth.
    c.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(-w * 0.36, rect.top - hgt * 0.1, w * 0.72, hgt * 0.34),
        Radius.circular(hr * 0.06),
      ),
      _f(const Color(0xFFFFFBF2)),
    );
    c.restore();
    c.drawPath(
      mouth,
      Paint()
        ..color = const Color(0xFFA34A3A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = hr * 0.06
        ..isAntiAlias = true,
    );
  }

  void _bird(Canvas c, double u) {
    // Nightingale on the shoulder, head bobbing with the pose.
    final bob = math.sin(pose.tilt * 30) * 0.8 * u;
    c.save();
    c.translate(-19 * u, -58 * u + bob);
    c.drawOval(
      Rect.fromCenter(center: Offset.zero, width: 9 * u, height: 7 * u),
      _f(const Color(0xFF8A6B4A)),
    );
    c.drawCircle(Offset(3.6 * u, -3.4 * u), 3 * u, _f(const Color(0xFFA07A52)));
    final beak = Path()
      ..moveTo(6.2 * u, -3.6 * u)
      ..lineTo(9.4 * u, -2.8 * u)
      ..lineTo(6.2 * u, -2.0 * u)
      ..close();
    c.drawPath(beak, _f(const Color(0xFFF08A24)));
    c.drawCircle(Offset(4.4 * u, -4.2 * u), 0.85 * u, _f(const Color(0xFF1A1008)));
    final tail = Path()
      ..moveTo(-4 * u, 0)
      ..lineTo(-9.5 * u, 3.4 * u)
      ..lineTo(-4.6 * u, 3.2 * u)
      ..close();
    c.drawPath(tail, _f(const Color(0xFF6E5439)));
    c.restore();
  }

  void _prop(Canvas c, double u, Offset hand) {
    final d = design;
    c.save();
    c.translate(hand.dx, hand.dy);
    switch (d.prop) {
      case ToonProp.lantern:
        c.drawLine(Offset.zero, Offset(0, 4 * u),
            Paint()..color = const Color(0xFF6B4426)..strokeWidth = 1.1 * u);
        final glow = Paint()
          ..shader = RadialGradient(
            colors: [
              const Color(0xFFFFC85C).withValues(alpha: 0.55),
              const Color(0xFFFFC85C).withValues(alpha: 0),
            ],
          ).createShader(Rect.fromCircle(center: Offset(0, 10 * u), radius: 13 * u));
        c.drawCircle(Offset(0, 10 * u), 13 * u, glow);
        c.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(0, 10 * u), width: 8.5 * u, height: 11 * u),
            Radius.circular(2.4 * u),
          ),
          _f(const Color(0xFF8A5A33)),
        );
        c.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(0, 10.4 * u), width: 5.6 * u, height: 7.6 * u),
            Radius.circular(1.8 * u),
          ),
          _f(const Color(0xFFFFD98A)),
        );
        c.drawOval(
          Rect.fromCenter(center: Offset(0, 10.4 * u), width: 2.6 * u, height: 4.4 * u),
          _f(const Color(0xFFFF9A3C)),
        );
      case ToonProp.cane:
        final cane = Path()
          ..moveTo(0, -2 * u)
          ..quadraticBezierTo(4.5 * u, -5 * u, 4.2 * u, -0.5 * u)
          ..lineTo(2.2 * u, 26 * u);
        c.drawPath(
          cane,
          Paint()
            ..color = const Color(0xFF8A5A33)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.4 * u
            ..strokeCap = StrokeCap.round,
        );
      case ToonProp.hammer:
        c.save();
        c.rotate(-0.5);
        c.drawRect(Rect.fromLTWH(-1.1 * u, -2 * u, 2.2 * u, 13 * u),
            _f(const Color(0xFF9A6B3F)));
        c.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(0, -4.5 * u), width: 11 * u, height: 5.5 * u),
            Radius.circular(1.6 * u),
          ),
          _f(const Color(0xFF7D8A99)),
        );
        c.restore();
      case ToonProp.book:
        c.save();
        c.rotate(0.18);
        c.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(1 * u, 3 * u), width: 15 * u, height: 18 * u),
            Radius.circular(2 * u),
          ),
          _f(const Color(0xFF8E2B2B)),
        );
        c.drawRect(Rect.fromLTWH(-5.2 * u, -5.4 * u, 2.2 * u, 16.8 * u),
            _f(const Color(0xFFF6C453)));
        final dia = Path()
          ..moveTo(2.4 * u, -2.6 * u)
          ..lineTo(6.2 * u, 3 * u)
          ..lineTo(2.4 * u, 8.6 * u)
          ..lineTo(-1.4 * u, 3 * u)
          ..close();
        c.drawPath(dia, _f(const Color(0xFFF6C453)));
        c.restore();
      case ToonProp.tray:
        c.drawOval(
          Rect.fromCenter(center: Offset(2 * u, -1 * u), width: 24 * u, height: 5 * u),
          _f(const Color(0xFFC9A24B)),
        );
        for (final dx in [-4.5, 3.5]) {
          final glass = Path()
            ..moveTo(dx * u - 2.6 * u, -2.4 * u)
            ..lineTo(dx * u + 2.6 * u, -2.4 * u)
            ..lineTo(dx * u + 1.7 * u, -8.6 * u)
            ..lineTo(dx * u - 1.7 * u, -8.6 * u)
            ..close();
          c.drawPath(glass, _f(const Color(0xFFB35F14)));
          c.drawRect(Rect.fromLTWH(dx * u - 1.7 * u, -9.6 * u, 3.4 * u, 1.4 * u),
              _f(const Color(0xFFFFE3B0)));
        }
      case ToonProp.tile:
        c.save();
        c.rotate(0.3);
        c.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(0, 2 * u), width: 14 * u, height: 14 * u),
            Radius.circular(2 * u),
          ),
          _f(const Color(0xFF1B7F9E)),
        );
        final dia = Path()
          ..moveTo(0, -3.4 * u)
          ..lineTo(4.6 * u, 2 * u)
          ..lineTo(0, 7.4 * u)
          ..lineTo(-4.6 * u, 2 * u)
          ..close();
        c.drawPath(dia, _f(const Color(0xFF7FD1D9)));
        c.drawCircle(Offset(0, 2 * u), 1.8 * u, _f(const Color(0xFFF6C453)));
        c.restore();
      case ToonProp.flower:
        c.drawLine(Offset.zero, Offset(2.5 * u, -9 * u),
            Paint()..color = const Color(0xFF3E8E4F)..strokeWidth = 1.6 * u);
        for (var i = 0; i < 5; i++) {
          final a = i * math.pi * 2 / 5;
          c.drawCircle(
            Offset(2.5 * u + math.cos(a) * 3.4 * u, -11.5 * u + math.sin(a) * 3.4 * u),
            3 * u,
            _f(const Color(0xFFE85D75)),
          );
        }
        c.drawCircle(Offset(2.5 * u, -11.5 * u), 2.4 * u, _f(const Color(0xFFF6C453)));
      case ToonProp.carpet:
        c.save();
        c.rotate(0.5);
        c.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(0, 4 * u), width: 10 * u, height: 26 * u),
            Radius.circular(4.6 * u),
          ),
          _f(const Color(0xFFB33A3A)),
        );
        c.drawRect(Rect.fromLTWH(-5 * u, -2 * u, 10 * u, 3.4 * u),
            _f(const Color(0xFFF6C453)));
        c.drawRect(Rect.fromLTWH(-5 * u, 7 * u, 10 * u, 3.4 * u),
            _f(const Color(0xFF2E6FB3)));
        c.restore();
      case ToonProp.herbs:
        for (var i = -2; i <= 2; i++) {
          final leaf = Path()
            ..moveTo(0, 2 * u)
            ..quadraticBezierTo(i * 3.4 * u, -6 * u, i * 4.2 * u, -12 * u)
            ..quadraticBezierTo(i * 1.6 * u, -6 * u, 0, 2 * u)
            ..close();
          c.drawPath(leaf, _f(i.isEven ? const Color(0xFF3E8E4F) : const Color(0xFF57B06A)));
        }
        c.drawRect(Rect.fromLTWH(-2.6 * u, 0, 5.2 * u, 4.4 * u),
            _f(const Color(0xFF9A6B3F)));
      case ToonProp.scroll:
        c.save();
        c.rotate(-0.35);
        c.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset(0, 2 * u), width: 8 * u, height: 20 * u),
            Radius.circular(3.8 * u),
          ),
          _f(const Color(0xFFFFF3DC)),
        );
        c.drawRect(Rect.fromLTWH(-4 * u, -1.6 * u, 8 * u, 3.2 * u),
            _f(const Color(0xFFB33A3A)));
        c.restore();
      case ToonProp.hourglass:
        final glass = Path()
          ..moveTo(-4.6 * u, -8 * u)
          ..lineTo(4.6 * u, -8 * u)
          ..quadraticBezierTo(0, -1 * u, 4.6 * u, 6 * u)
          ..lineTo(-4.6 * u, 6 * u)
          ..quadraticBezierTo(0, -1 * u, -4.6 * u, -8 * u)
          ..close();
        c.drawPath(glass, _f(const Color(0xFFBFE8E8).withValues(alpha: 0.85)));
        c.drawRect(Rect.fromLTWH(-5.6 * u, -10 * u, 11.2 * u, 2.6 * u),
            _f(const Color(0xFFC9A24B)));
        c.drawRect(Rect.fromLTWH(-5.6 * u, 6.4 * u, 11.2 * u, 2.6 * u),
            _f(const Color(0xFFC9A24B)));
        final sand = Path()
          ..moveTo(-3.4 * u, 6 * u)
          ..lineTo(0, 0.5 * u)
          ..lineTo(3.4 * u, 6 * u)
          ..close();
        c.drawPath(sand, _f(const Color(0xFF3EC6C6)));
      case ToonProp.none:
        break;
    }
    c.restore();
  }

  @override
  bool shouldRepaint(covariant _ToonPainter old) =>
      old.design != design || old.pose != pose;
}

/// پنجه‌طلا and the baby camel, rig-native quadrupeds: legs swing in
/// walk, tails sway with follow-through, ears/head act, blink.
enum ToonAnimal { cat, camel }

class ToonAnimalWidget extends StatefulWidget {
  final ToonAnimal animal;
  final double height;
  final bool walking;
  final bool celebrate;
  final double phase;
  const ToonAnimalWidget({
    super.key,
    required this.animal,
    required this.height,
    this.walking = false,
    this.celebrate = false,
    this.phase = 0,
  });

  @override
  State<ToonAnimalWidget> createState() => _ToonAnimalWidgetState();
}

class _ToonAnimalWidgetState extends State<ToonAnimalWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  Timer? _blinkTimer;
  bool _blinking = false;
  final _rng = math.Random();

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat();
    _scheduleBlink();
  }

  void _scheduleBlink() {
    _blinkTimer?.cancel();
    _blinkTimer = Timer(Duration(milliseconds: 2400 + _rng.nextInt(2200)), () {
      if (!mounted) return;
      setState(() => _blinking = true);
      _blinkTimer = Timer(const Duration(milliseconds: 140), () {
        if (!mounted) return;
        setState(() => _blinking = false);
        _scheduleBlink();
      });
    });
  }

  @override
  void dispose() {
    _blinkTimer?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduce = MediaQuery.of(context).disableAnimations;
    final h = widget.height;
    final w = h * 1.35;
    return RepaintBoundary(
      child: SizedBox(
        width: w,
        height: h,
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            final t = reduce ? 0.2 : (_c.value + widget.phase) % 1.0;
            return CustomPaint(
              size: Size(w, h),
              painter: _AnimalPainter(
                animal: widget.animal,
                t: t,
                walking: widget.walking && !reduce,
                celebrate: widget.celebrate,
                blink: _blinking || widget.celebrate,
              ),
            );
          },
        ),
      ),
    );
  }
}

class _AnimalPainter extends CustomPainter {
  final ToonAnimal animal;
  final double t;
  final bool walking;
  final bool celebrate;
  final bool blink;
  _AnimalPainter({
    required this.animal,
    required this.t,
    required this.walking,
    required this.celebrate,
    required this.blink,
  });

  Paint _f(Color c) => Paint()
    ..color = c
    ..isAntiAlias = true;

  // Tidy soft outline (owner: cleaner/neater characters 2026-12-26).
  Paint _o(Color c, double u) => Paint()
    ..color = c.withValues(alpha: 0.35)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 0.9 * u
    ..strokeJoin = StrokeJoin.round
    ..isAntiAlias = true;

  @override
  void paint(Canvas canvas, Size size) {
    final h = size.height;
    final u = h / 100;
    final ph = t * math.pi * 2;
    final step = walking ? math.sin(ph * 2) : 0.0;
    final bob = walking
        ? -math.sin(ph * 4).abs() * h * 0.03
        : celebrate
        ? -math.sin(ph * 2).abs() * h * 0.10
        : -math.sin(ph).abs() * h * 0.015;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width / 2, h * 0.985),
        width: size.width * 0.72,
        height: u * 7,
      ),
      _f(const Color(0xFF402A12).withValues(alpha: 0.28)),
    );
    canvas.save();
    canvas.translate(size.width / 2, h * 0.99 + bob);
    canvas.rotate(walking ? step * 0.02 : math.sin(ph + 0.5) * 0.015);
    if (animal == ToonAnimal.cat) {
      _cat(canvas, u, ph, step);
    } else {
      _camel(canvas, u, ph, step);
    }
    canvas.restore();
  }

  void _animalLeg(Canvas c, double u, double x, double hipY, double swing,
      Color color, double len, double wdt) {
    c.save();
    c.translate(x * u, hipY * u);
    c.rotate(swing * 0.6);
    final leg = Path()
      ..moveTo(-wdt / 2 * u, 0)
      ..lineTo(wdt / 2 * u, 0)
      ..lineTo(wdt * 0.38 * u, len * u)
      ..quadraticBezierTo(0, (len + 2.4) * u, -wdt * 0.38 * u, len * u)
      ..close();
    c.drawPath(leg, _f(color));
    c.drawOval(
      Rect.fromCenter(
        center: Offset(1.8 * u, (len + 1.4) * u),
        width: wdt * 1.5 * u,
        height: 4.6 * u,
      ),
      _f(color),
    );
    c.restore();
  }

  void _cat(Canvas c, double u, double ph, double step) {
    const fur = Color(0xFFF59A3C);
    const furDark = Color(0xFFDE7E26);
    const cream = Color(0xFFFFE8C8);
    // Tail with follow-through sway.
    final sway = math.sin(ph * (walking ? 2 : 1) - 0.9) * 7;
    final tail = Path()
      ..moveTo(-34 * u, -38 * u)
      ..quadraticBezierTo(
        (-52 + sway * 0.4) * u,
        -52 * u,
        (-48 + sway) * u,
        -76 * u,
      );
    c.drawPath(
      tail,
      Paint()
        ..color = fur
        ..style = PaintingStyle.stroke
        ..strokeWidth = 9 * u
        ..strokeCap = StrokeCap.round,
    );
    c.drawCircle(Offset((-48 + sway) * u, -76 * u), 5.2 * u, _f(cream));
    // Legs (far pair darker).
    _animalLeg(c, u, -24, -30, -step, furDark, 27, 11);
    _animalLeg(c, u, 22, -30, step, furDark, 27, 11);
    // Body.
    final body = Rect.fromCenter(
      center: Offset(-2 * u, -44 * u),
      width: 78 * u,
      height: 52 * u,
    );
    c.drawOval(body, _f(fur));
    c.drawOval(body, _o(fur, u));
    c.drawOval(
      Rect.fromCenter(center: Offset(2 * u, -34 * u), width: 56 * u, height: 34 * u),
      _f(cream),
    );
    // Stripes.
    for (final dx in [-22.0, -8.0, 6.0]) {
      final stripe = Path()
        ..moveTo(dx * u, -68 * u)
        ..quadraticBezierTo((dx + 3) * u, -56 * u, dx * u, -46 * u);
      c.drawPath(
        stripe,
        Paint()
          ..color = furDark
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5 * u
          ..strokeCap = StrokeCap.round,
      );
    }
    _animalLeg(c, u, -16, -28, step, fur, 25, 12);
    _animalLeg(c, u, 30, -28, -step, fur, 25, 12);
    // Head.
    c.save();
    c.translate(38 * u, -66 * u + math.sin(ph * 2 + 0.4) * 1.4 * u);
    c.rotate(math.sin(ph * 0.5 + 1) * 0.06);
    for (final s in [-1, 1]) {
      final ear = Path()
        ..moveTo(s * 8 * u, -16 * u)
        ..lineTo(s * 17 * u, -34 * u)
        ..lineTo(s * 21 * u, -12 * u)
        ..close();
      c.drawPath(ear, _f(fur));
      final inner = Path()
        ..moveTo(s * 12 * u, -17 * u)
        ..lineTo(s * 16.5 * u, -28 * u)
        ..lineTo(s * 18.5 * u, -15 * u)
        ..close();
      c.drawPath(inner, _f(const Color(0xFFF2A7BB)));
    }
    c.drawCircle(Offset.zero, 24 * u, _f(fur));
    c.drawOval(
      Rect.fromCenter(center: Offset(3 * u, 9 * u), width: 30 * u, height: 22 * u),
      _f(cream),
    );
    // Forehead stripes.
    for (final dx in [-7.0, 0.0, 7.0]) {
      c.drawLine(
        Offset(dx * u, -23 * u),
        Offset(dx * u, -15 * u),
        Paint()
          ..color = furDark
          ..strokeWidth = 3.6 * u
          ..strokeCap = StrokeCap.round,
      );
    }
    // Eyes.
    final open = blink ? 0.08 : 1.0;
    for (final s in [-1, 1]) {
      final ex = (6 + s * 10) * u;
      c.drawOval(
        Rect.fromCenter(center: Offset(ex, -3 * u), width: 10 * u, height: 13 * u * open),
        _f(Colors.white),
      );
      if (!blink) {
        c.drawCircle(Offset(ex + 1.6 * u, -3 * u), 3.6 * u,
            _f(const Color(0xFF2E6E3C)));
        c.drawCircle(Offset(ex + 1.6 * u, -3 * u), 1.9 * u,
            _f(const Color(0xFF1A1008)));
        c.drawCircle(Offset(ex + 3 * u, -5 * u), 1.2 * u, _f(Colors.white));
      }
    }
    // Nose + mouth + whiskers.
    final nose = Path()
      ..moveTo(11 * u, 4.5 * u)
      ..lineTo(17 * u, 4.5 * u)
      ..lineTo(14 * u, 8.5 * u)
      ..close();
    c.drawPath(nose, _f(const Color(0xFFE85D75)));
    final mouth = Path()
      ..moveTo(14 * u, 8.5 * u)
      ..quadraticBezierTo(11 * u, 12.5 * u, 7.5 * u, 10.5 * u)
      ..moveTo(14 * u, 8.5 * u)
      ..quadraticBezierTo(17 * u, 12.5 * u, 20.5 * u, 10.5 * u);
    c.drawPath(
      mouth,
      Paint()
        ..color = const Color(0xFFA34A3A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2 * u
        ..strokeCap = StrokeCap.round,
    );
    for (final s in [-1, 1]) {
      for (var i = 0; i < 3; i++) {
        c.drawLine(
          Offset((14 + s * 8) * u, (6 + i * 3) * u),
          Offset((14 + s * 26) * u, (2 + i * 5) * u),
          Paint()
            ..color = const Color(0xFF8A6B4A).withValues(alpha: 0.7)
            ..strokeWidth = 1.3 * u
            ..strokeCap = StrokeCap.round,
        );
      }
    }
    c.restore();
    // Collar + golden bell.
    c.drawArc(
      Rect.fromCenter(center: Offset(30 * u, -52 * u), width: 34 * u, height: 30 * u),
      0.25,
      2.4,
      false,
      Paint()
        ..color = const Color(0xFF12808A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5.5 * u
        ..strokeCap = StrokeCap.round,
    );
    c.drawCircle(Offset(40 * u, -38 * u), 5 * u, _f(const Color(0xFFF6C453)));
    c.drawCircle(Offset(40 * u, -36.4 * u), 1.6 * u, _f(const Color(0xFFB35F14)));
  }

  void _camel(Canvas c, double u, double ph, double step) {
    const fur = Color(0xFFE0AC72);
    const furDark = Color(0xFFC78F52);
    const cream = Color(0xFFF6DFC0);
    // Tail.
    final sway = math.sin(ph * (walking ? 2 : 1) - 0.8) * 5;
    final tail = Path()
      ..moveTo(-40 * u, -58 * u)
      ..quadraticBezierTo((-50 + sway * 0.4) * u, -42 * u, (-47 + sway) * u, -26 * u);
    c.drawPath(
      tail,
      Paint()
        ..color = furDark
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5.5 * u
        ..strokeCap = StrokeCap.round,
    );
    c.drawCircle(Offset((-47 + sway) * u, -24 * u), 4.6 * u, _f(furDark));
    _animalLeg(c, u, -27, -42, -step, furDark, 39, 10);
    _animalLeg(c, u, 24, -42, step, furDark, 39, 10);
    // Body + hump.
    c.drawOval(
      Rect.fromCenter(center: Offset(-4 * u, -58 * u), width: 86 * u, height: 50 * u),
      _f(fur),
    );
    c.drawOval(
      Rect.fromCenter(center: Offset(-6 * u, -82 * u), width: 44 * u, height: 34 * u),
      _f(fur),
    );
    c.drawOval(
      Rect.fromCenter(center: Offset(0, -46 * u), width: 62 * u, height: 32 * u),
      _f(cream),
    );
    // Saddle blanket with pattern.
    final blanket = Path()
      ..moveTo(-30 * u, -88 * u)
      ..quadraticBezierTo(0, -97 * u, 22 * u, -86 * u)
      ..lineTo(18 * u, -56 * u)
      ..quadraticBezierTo(-4 * u, -50 * u, -26 * u, -56 * u)
      ..close();
    c.drawPath(blanket, _f(const Color(0xFFB33A3A)));
    c.save();
    c.clipPath(blanket);
    c.drawRect(Rect.fromLTWH(-32 * u, -72 * u, 58 * u, 6 * u),
        _f(const Color(0xFFF6C453)));
    for (var i = -2; i <= 2; i++) {
      final x = i * 11.0 * u - 4 * u;
      final dia = Path()
        ..moveTo(x, -86 * u)
        ..lineTo(x + 4.4 * u, -79.5 * u)
        ..lineTo(x, -73 * u)
        ..lineTo(x - 4.4 * u, -79.5 * u)
        ..close();
      c.drawPath(dia, _f(const Color(0xFF12808A)));
    }
    c.restore();
    _animalLeg(c, u, -18, -40, step, fur, 37, 11);
    _animalLeg(c, u, 33, -40, -step, fur, 37, 11);
    // Neck + head.
    final neckBob = math.sin(ph * (walking ? 4 : 1) + 0.6) * 2.2 * u;
    final neck = Path()
      ..moveTo(28 * u, -66 * u)
      ..quadraticBezierTo(46 * u, -78 * u + neckBob, 50 * u, -92 * u + neckBob)
      ..lineTo(64 * u, -88 * u + neckBob)
      ..quadraticBezierTo(58 * u, -66 * u, 44 * u, -52 * u)
      ..close();
    c.drawPath(neck, _f(fur));
    c.save();
    c.translate(58 * u, -94 * u + neckBob);
    c.rotate(math.sin(ph * 0.5 + 0.8) * 0.05);
    // Ear.
    c.drawOval(
      Rect.fromCenter(center: Offset(-9 * u, -9 * u), width: 9 * u, height: 12 * u),
      _f(furDark),
    );
    // Head + muzzle.
    c.drawOval(
      Rect.fromCenter(center: Offset(2 * u, 0), width: 34 * u, height: 26 * u),
      _f(fur),
    );
    c.drawOval(
      Rect.fromCenter(center: Offset(15 * u, 5 * u), width: 22 * u, height: 17 * u),
      _f(cream),
    );
    // Tuft.
    c.drawOval(
      Rect.fromCenter(center: Offset(-2 * u, -13 * u), width: 16 * u, height: 9 * u),
      _f(furDark),
    );
    // Eye with lashes.
    final open = blink ? 0.08 : 1.0;
    c.drawOval(
      Rect.fromCenter(center: Offset(4 * u, -3 * u), width: 10 * u, height: 12 * u * open),
      _f(Colors.white),
    );
    if (!blink) {
      c.drawCircle(Offset(5.6 * u, -3 * u), 3.4 * u, _f(const Color(0xFF4A2C17)));
      c.drawCircle(Offset(5.6 * u, -3 * u), 1.8 * u, _f(const Color(0xFF1A1008)));
      c.drawCircle(Offset(7 * u, -5 * u), 1.1 * u, _f(Colors.white));
      for (var i = 0; i < 3; i++) {
        c.drawLine(
          Offset((8 + i * 2.4) * u, (-8 + i * 1.6) * u),
          Offset((12 + i * 2.6) * u, (-11 + i * 1.6) * u),
          Paint()
            ..color = const Color(0xFF4A2C17)
            ..strokeWidth = 1.7 * u
            ..strokeCap = StrokeCap.round,
        );
      }
    }
    // Nostril + smile (chewing when idle).
    c.drawOval(
      Rect.fromCenter(center: Offset(21 * u, 2.5 * u), width: 4.4 * u, height: 3 * u),
      _f(furDark),
    );
    final chew = walking ? 0.0 : math.sin(ph * 3) * 1.6 * u;
    final smile = Path()
      ..moveTo(10 * u, 10 * u + chew)
      ..quadraticBezierTo(17 * u, 13.5 * u + chew, 24 * u, 9.5 * u + chew);
    c.drawPath(
      smile,
      Paint()
        ..color = const Color(0xFFA34A3A)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2 * u
        ..strokeCap = StrokeCap.round,
    );
    c.restore();
    // Bell on neck strap.
    c.drawCircle(Offset(44 * u, -58 * u + neckBob * 0.5), 4.6 * u,
        _f(const Color(0xFFF6C453)));
  }

  @override
  bool shouldRepaint(covariant _AnimalPainter old) =>
      old.t != t ||
      old.walking != walking ||
      old.celebrate != celebrate ||
      old.blink != blink ||
      old.animal != animal;
}
