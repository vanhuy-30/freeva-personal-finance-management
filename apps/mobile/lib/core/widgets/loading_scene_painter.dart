import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/tokens.g.dart';

/// The mountain scene of the loading screen (page 06 · row A0): misty
/// ridges, a valley and a road in perspective that winds toward the sun
/// (board `LoadSplash`), or toward the moon under stars when [dark] (board
/// `LoadSplashDark`). Drawn in the board's 390 × 560 units and scaled to the
/// width it gets.
///
/// [seconds] drives the loops (mist, birds or stars, lamps); `null` draws
/// the still frame used with reduced motion.
class LoadingScenePainter extends CustomPainter {
  LoadingScenePainter({this.seconds, this.dark = false});

  final double? seconds;
  final bool dark;

  static const designWidth = 390.0;
  static const designHeight = 560.0;

  // Ridge outlines, far to near.
  static const _r1 = [
    Offset(0, 262),
    Offset(48, 236),
    Offset(96, 250),
    Offset(150, 214),
    Offset(196, 238),
    Offset(250, 226),
    Offset(310, 190),
    Offset(352, 212),
    Offset(390, 204),
  ];
  static const _r2 = [
    Offset(0, 300),
    Offset(60, 282),
    Offset(120, 296),
    Offset(176, 268),
    Offset(236, 292),
    Offset(300, 262),
    Offset(350, 280),
    Offset(390, 270),
  ];
  static const _r3 = [
    Offset(0, 350),
    Offset(70, 320),
    Offset(128, 334),
    Offset(196, 306),
    Offset(262, 334),
    Offset(330, 310),
    Offset(390, 326),
  ];
  static const _floor = [
    Offset(0, 352),
    Offset(70, 338),
    Offset(150, 344),
    Offset(230, 332),
    Offset(300, 340),
    Offset(390, 334),
  ];
  static const _band1 = [
    Offset(0, 392),
    Offset(70, 376),
    Offset(150, 388),
    Offset(240, 378),
    Offset(320, 390),
    Offset(390, 380),
  ];
  static const _band2 = [
    Offset(0, 430),
    Offset(90, 410),
    Offset(190, 426),
    Offset(280, 414),
    Offset(390, 424),
  ];
  static const _band3 = [
    Offset(0, 486),
    Offset(100, 462),
    Offset(210, 480),
    Offset(300, 470),
    Offset(390, 482),
  ];
  static const _hillLeft = [
    Offset(0, 452),
    Offset(40, 456),
    Offset(80, 476),
    Offset(110, 520),
    Offset(124, 560),
  ];
  static const _hillRight = [
    Offset(390, 470),
    Offset(360, 474),
    Offset(334, 494),
    Offset(318, 530),
    Offset(314, 560),
  ];

  // Road in perspective: screen y = horizon + K / d, x = vanishing x +
  // lateral(d) * k / d, so its bends tighten and it narrows with distance.
  static const _vx = 252.0, _hy = 330.0, _kk = 246.0, _k = 1.55, _half = 17.0;
  static double _lat(double d) => 66 * math.sin(.9 * d - 1.54);
  static Offset _pt(double d, [double off = 0]) =>
      Offset(_vx + (_lat(d) + off) * _k / d, _hy + _kk / d);

  static const _trees = [
    (1.25, -95.0),
    (1.5, -128.0),
    (1.35, 96.0),
    (2.1, 70.0),
    (2.4, 96.0),
    (3.1, -60.0),
    (3.6, -84.0),
    (4.8, 62.0),
    (6.5, -50.0),
    (8.5, 48.0),
  ];
  static const _lamps = [(1.45, 1.0), (2.6, -1.0), (4.4, 1.0), (7.2, -1.0)];
  static const _birds = [
    (186.0, 150.0, 1.0),
    (212.0, 166.0, .8),
    (166.0, 172.0, .7),
  ];
  // x, y, radius, opacity, twinkle delay (s); the larger ones twinkle.
  static const _stars = [
    (128.4, 132.9, 1.5, .4, 2.5),
    (41.6, 198.6, 1.2, .5, .3),
    (164.1, 146.6, 1.2, .6, 2.5),
    (52.8, 143.9, 1.5, .7, .2),
    (227.3, 117.5, .8, .4, null),
    (330.5, 154.0, .8, .6, null),
    (263.8, 125.7, 1.2, .7, 1.1),
    (213.0, 119.5, .6, .7, null),
    (193.6, 190.8, .8, .6, null),
    (355.1, 165.0, .8, .8, null),
    (336.8, 220.9, .8, .5, null),
    (33.7, 187.8, .8, .8, null),
    (63.5, 184.3, .6, .9, null),
    (35.3, 194.8, .8, .5, null),
    (138.4, 185.5, 1.0, .4, .3),
    (108.0, 216.0, .6, .3, null),
    (381.4, 234.9, .8, .5, null),
    (341.3, 162.7, 1.0, .5, 1.8),
    (192.6, 143.2, .8, .4, null),
    (99.6, 169.4, 1.0, .4, 1.3),
    (111.2, 173.1, .8, .7, null),
    (149.8, 145.1, .6, .4, null),
    (93.7, 145.5, 1.0, .8, .5),
    (112.6, 132.1, 1.2, .6, 1.7),
    (366.3, 215.0, 1.2, .7, 2.0),
    (335.2, 254.7, 1.5, .3, 1.2),
    (156.8, 125.7, 1.5, .6, .6),
    (378.2, 177.0, .6, .5, null),
    (25.9, 110.0, .8, .6, null),
    (364.7, 203.3, .6, .8, null),
    (238.1, 132.6, .8, .9, null),
    (49.6, 184.2, 1.0, .6, .9),
  ];

  static final Path _roadPath = _buildRoad();
  static final List<Path> _dashes = _buildDashes();

  static List<Offset> _catmull(List<Offset> pts, int n) {
    final p = [pts.first, ...pts, pts.last];
    final out = <Offset>[];
    for (var i = 1; i < p.length - 2; i++) {
      final p0 = p[i - 1], p1 = p[i], p2 = p[i + 1], p3 = p[i + 2];
      for (var k = 0; k < n; k++) {
        final t = k / n, t2 = t * t, t3 = t2 * t;
        double c(double a, double b, double c, double d) =>
            .5 *
            (2 * b +
                (-a + c) * t +
                (2 * a - 5 * b + 4 * c - d) * t2 +
                (-a + 3 * b - 3 * c + d) * t3);
        out.add(
          Offset(c(p0.dx, p1.dx, p2.dx, p3.dx), c(p0.dy, p1.dy, p2.dy, p3.dy)),
        );
      }
    }
    out.add(pts.last);
    return out;
  }

  /// A filled outline down to the bottom: across both corners, or closed on
  /// one side only for the corner hills.
  static Path _outline(
    List<Offset> pts,
    int n, {
    bool left = true,
    bool right = true,
  }) {
    final c = _catmull(pts, n);
    final path = Path()..moveTo(c.first.dx, c.first.dy);
    for (final q in c.skip(1)) {
      path.lineTo(q.dx, q.dy);
    }
    if (left && right) {
      path
        ..lineTo(designWidth, designHeight)
        ..lineTo(0, designHeight);
    } else if (left) {
      path.lineTo(0, designHeight);
    } else {
      path.lineTo(designWidth, designHeight);
    }
    return path..close();
  }

  static Path _buildRoad() {
    final ds = [for (var i = 0; i < 300; i++) 1 + i * .05];
    final path = Path();
    final first = _pt(ds.first, -_half);
    path.moveTo(first.dx, first.dy);
    for (final d in ds.skip(1)) {
      final q = _pt(d, -_half);
      path.lineTo(q.dx, q.dy);
    }
    for (final d in ds.reversed) {
      final q = _pt(d, _half);
      path.lineTo(q.dx, q.dy);
    }
    return path..close();
  }

  static List<Path> _buildDashes() {
    final out = <Path>[];
    var d = 1.0;
    while (d < 9) {
      final a = d, b = d + .32;
      final q = [_pt(a, -.9), _pt(b, -.9), _pt(b, .9), _pt(a, .9)];
      out.add(Path()..addPolygon(q, true));
      d = b + .42 * (1 + d * .12);
    }
    return out;
  }

  /// Linear 0 → 1 → 0 with ease in-out each way (CSS `alternate`).
  static double _swing(double t, double period) {
    final p = (t % (2 * period)) / period;
    final x = p <= 1 ? p : 2 - p;
    return Curves.easeInOut.transform(x);
  }

  Paint _ridgePaint(List<Offset> pts, double bottom, (Color, Color) colors) {
    final top = pts.map((p) => p.dy).reduce(math.min);
    return Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [colors.$1, colors.$2],
      ).createShader(Rect.fromLTRB(0, top, designWidth, bottom + 40));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final t = seconds;
    final c = dark ? _ScenePalette.night : _ScenePalette.day;
    canvas.save();
    canvas.scale(size.width / designWidth);

    if (dark) {
      _paintNightSky(canvas, t);
    } else {
      _paintDaySky(canvas, t);
    }

    // Far ridges.
    canvas.drawPath(_outline(_r1, 10), _ridgePaint(_r1, 250, c.ridge1));
    canvas.drawPath(_outline(_r2, 10), _ridgePaint(_r2, 250, c.ridge2));
    canvas.drawPath(_outline(_r3, 10), _ridgePaint(_r3, 330, c.ridge3));

    // Valley floor, with the road and mist kept inside it.
    final floor = _outline(_floor, 12);
    canvas.drawPath(
      floor,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: c.floor,
          stops: const [0, .45, 1],
        ).createShader(const Rect.fromLTRB(0, 332, designWidth, designHeight)),
    );
    canvas.save();
    canvas.clipPath(floor);
    canvas.drawPath(_outline(_band1, 12), Paint()..color = c.band1);
    canvas.drawPath(_outline(_band2, 12), Paint()..color = c.band2);
    canvas.drawPath(_outline(_band3, 12), Paint()..color = c.band3);
    canvas.drawPath(
      _roadPath.shift(const Offset(0, 2)),
      Paint()..color = c.roadShadow,
    );
    canvas.drawPath(
      _roadPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: c.road,
          stops: const [0, .25, 1],
        ).createShader(const Rect.fromLTRB(0, 330, designWidth, designHeight)),
    );
    final dash = Paint()..color = c.dash;
    for (final d in _dashes) {
      canvas.drawPath(d, dash);
    }
    // Mist where the road meets the mountains drifts side to side.
    final drift = t == null ? 0.0 : -14 + 28 * _swing(t, 9);
    const haze = Rect.fromLTWH(-20, 326, 430, 44);
    canvas.drawRect(
      haze.shift(Offset(drift, 0)),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [c.haze, c.haze.withValues(alpha: 0)],
        ).createShader(haze),
    );
    canvas.restore();

    // Low banks in the bottom corners.
    canvas.drawPath(
      _outline(_hillLeft, 12, right: false),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [c.hillLeft.$1, c.hillLeft.$2],
        ).createShader(const Rect.fromLTRB(0, 452, 124, designHeight)),
    );
    canvas.drawPath(
      _outline(_hillRight, 12, left: false),
      Paint()
        ..shader =
            LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [c.hillRight.$1, c.hillRight.$2],
            ).createShader(
              const Rect.fromLTRB(314, 470, designWidth, designHeight),
            ),
    );

    // Trees, sized by distance.
    final shadow = Paint()..color = c.treeShadow;
    for (var i = 0; i < _trees.length; i++) {
      final (d, off) = _trees[i];
      final p = _pt(d, off);
      final sc = 1 / d, h = 46 * sc, w = 15 * sc;
      canvas.drawPath(
        Path()
          ..moveTo(p.dx, p.dy - h)
          ..cubicTo(
            p.dx + w * .9,
            p.dy - h * .55,
            p.dx + w,
            p.dy - h * .12,
            p.dx,
            p.dy,
          )
          ..cubicTo(
            p.dx - w,
            p.dy - h * .12,
            p.dx - w * .9,
            p.dy - h * .55,
            p.dx,
            p.dy - h,
          )
          ..close(),
        Paint()..color = c.trees[i],
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(p.dx, p.dy + 1.5 * sc),
          width: w * 2.6,
          height: 6 * sc,
        ),
        shadow,
      );
    }

    // Lamps along the road light up one after another.
    final post = Paint()..color = c.lampPost;
    for (var i = 0; i < _lamps.length; i++) {
      final (d, side) = _lamps[i];
      final p = _pt(d, side * (_half + 7));
      final sc = 1 / d, h = 40 * sc;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(p.dx - 1.2 * sc, p.dy - h, 2.4 * sc, h),
          Radius.circular(1.2 * sc),
        ),
        post,
      );
      final glow = t == null ? 1.0 : _lampGlow(t - i * .35);
      final light = Offset(p.dx, p.dy - h);
      canvas.drawCircle(
        light,
        11 * sc,
        Paint()..color = c.lampGlow.withValues(alpha: c.lampGlow.a * glow),
      );
      canvas.drawCircle(
        light,
        4.4 * sc,
        Paint()..color = c.lampLight.withValues(alpha: glow),
      );
    }

    // The top of the scene fades into the page.
    final fade = Rect.fromLTWH(0, 0, designWidth, c.fadeHeight);
    canvas.drawRect(
      fade,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [c.page, c.page.withValues(alpha: 0)],
        ).createShader(fade),
    );
    canvas.restore();
  }

  void _paintDaySky(Canvas canvas, double? t) {
    const sun = Offset(262, 206);
    canvas.drawCircle(
      sun,
      86,
      Paint()..color = FreevaPrimitive.cyan300.withValues(alpha: .16),
    );
    canvas.drawCircle(
      sun,
      46,
      Paint()
        ..shader = const RadialGradient(
          colors: [FreevaPrimitive.white, FreevaPrimitive.cyan50],
        ).createShader(Rect.fromCircle(center: sun, radius: 46)),
    );

    // Birds float up and down, each a little later than the last.
    final bird = Paint()
      ..color = FreevaPrimitive.ink500.withValues(alpha: .55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < _birds.length; i++) {
      final (x, y0, s) = _birds[i];
      final y = y0 + (t == null ? 0 : -3 + 6 * _swing(t - i * .6, 4));
      canvas.drawPath(
        Path()
          ..moveTo(x, y)
          ..quadraticBezierTo(x + 4 * s, y - 4 * s, x + 8 * s, y)
          ..quadraticBezierTo(x + 12 * s, y - 4 * s, x + 16 * s, y),
        bird,
      );
    }
  }

  void _paintNightSky(Canvas canvas, double? t) {
    for (final (x, y, r, opacity, delay) in _stars) {
      final twinkle = t == null || delay == null ? 1.0 : _twinkle(t - delay);
      canvas.drawCircle(
        Offset(x, y),
        r,
        Paint()
          ..color = FreevaPrimitive.ink50.withValues(alpha: opacity * twinkle),
      );
    }
    const moon = Offset(262, 206);
    canvas.drawCircle(
      moon,
      110,
      Paint()
        ..shader = RadialGradient(
          colors: [
            FreevaPrimitive.cyan300.withValues(alpha: .24),
            FreevaPrimitive.cyan300.withValues(alpha: .10),
            FreevaPrimitive.cyan300.withValues(alpha: 0),
          ],
          stops: const [0, .4, 1],
        ).createShader(Rect.fromCircle(center: moon, radius: 110)),
    );
    canvas.drawCircle(
      moon,
      34,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-.2, -.3),
          radius: .7,
          colors: [FreevaPrimitive.ink50, FreevaPrimitive.lavender300],
        ).createShader(Rect.fromCircle(center: moon, radius: 34)),
    );
  }

  /// Opacity 1 → .35 → 1 over 3 s, ease in-out; full before it starts.
  static double _twinkle(double t) {
    if (t < 0) return 1;
    final p = (t % 3) / 3;
    final x = p <= .5 ? p * 2 : 2 - p * 2;
    return 1 - .65 * Curves.easeInOut.transform(x);
  }

  /// Opacity .45 → 1 at 40% → .45 over 1.4 s, ease in-out.
  static double _lampGlow(double t) {
    final p = (t % 1.4) / 1.4;
    final x = p < .4 ? p / .4 : (1 - p) / .6;
    return .45 + .55 * Curves.easeInOut.transform(x.clamp(0, 1));
  }

  @override
  bool shouldRepaint(LoadingScenePainter oldDelegate) =>
      oldDelegate.seconds != seconds || oldDelegate.dark != dark;
}

/// Colours of the scene by day (board `LoadSplash`) and by night (board
/// `LoadSplashDark`). Everything else is shared.
class _ScenePalette {
  const _ScenePalette({
    required this.page,
    required this.fadeHeight,
    required this.ridge1,
    required this.ridge2,
    required this.ridge3,
    required this.floor,
    required this.band1,
    required this.band2,
    required this.band3,
    required this.roadShadow,
    required this.road,
    required this.dash,
    required this.haze,
    required this.hillLeft,
    required this.hillRight,
    required this.trees,
    required this.treeShadow,
    required this.lampPost,
    required this.lampGlow,
    required this.lampLight,
  });

  final Color page;
  final double fadeHeight;
  final (Color, Color) ridge1, ridge2, ridge3, hillLeft, hillRight;
  final List<Color> floor, road, trees;
  final Color band1, band2, band3, roadShadow, dash, haze, treeShadow;
  final Color lampPost, lampGlow, lampLight;

  /// Ridges fade toward white by the board's `fade` amount.
  static (Color, Color) _toWhite(Color c, double fade) =>
      (c, Color.lerp(c, FreevaPrimitive.white, 1 - fade)!);

  static final day = _ScenePalette(
    page: FreevaPrimitive.ink25,
    fadeHeight: 150,
    ridge1: _toWhite(FreevaPrimitive.lavender300, .75),
    ridge2: _toWhite(FreevaPrimitive.cyan200, .55),
    ridge3: _toWhite(FreevaPrimitive.cyan500, .5),
    floor: const [
      FreevaPrimitive.cyan200,
      FreevaPrimitive.blue400,
      FreevaPrimitive.blue500,
    ],
    band1: FreevaPrimitive.white.withValues(alpha: .14),
    band2: FreevaPrimitive.blue600.withValues(alpha: .07),
    band3: FreevaPrimitive.blue600.withValues(alpha: .08),
    roadShadow: FreevaPrimitive.ink900.withValues(alpha: .12),
    road: [
      FreevaPrimitive.white.withValues(alpha: .2),
      FreevaPrimitive.white.withValues(alpha: .85),
      FreevaPrimitive.white,
    ],
    dash: FreevaPrimitive.blue200,
    haze: FreevaPrimitive.white.withValues(alpha: .85),
    hillLeft: (FreevaPrimitive.violet400, FreevaPrimitive.violet600),
    hillRight: (FreevaPrimitive.blue400, FreevaPrimitive.blue600),
    trees: const [
      FreevaPrimitive.violet600,
      FreevaPrimitive.violet500,
      FreevaPrimitive.blue600,
      FreevaPrimitive.blue500,
      FreevaPrimitive.blue500,
      FreevaPrimitive.violet500,
      FreevaPrimitive.violet400,
      FreevaPrimitive.blue500,
      FreevaPrimitive.blue400,
      FreevaPrimitive.blue300,
    ],
    treeShadow: FreevaPrimitive.ink900.withValues(alpha: .10),
    lampPost: FreevaPrimitive.ink600.withValues(alpha: .45),
    lampGlow: FreevaPrimitive.white.withValues(alpha: .7),
    lampLight: FreevaPrimitive.blue600,
  );

  static final night = _ScenePalette(
    page: FreevaPrimitive.navy900,
    fadeHeight: 60,
    ridge1: (FreevaPrimitive.navy600, FreevaPrimitive.navy700),
    ridge2: (FreevaPrimitive.blue800, FreevaPrimitive.navy700),
    ridge3: (FreevaPrimitive.blue700, FreevaPrimitive.blue800),
    floor: const [
      FreevaPrimitive.blue700,
      FreevaPrimitive.blue800,
      FreevaPrimitive.blue900,
    ],
    band1: FreevaPrimitive.lavender300.withValues(alpha: .06),
    band2: FreevaPrimitive.navy900.withValues(alpha: .14),
    band3: FreevaPrimitive.navy900.withValues(alpha: .16),
    roadShadow: FreevaPrimitive.navy900.withValues(alpha: .35),
    road: [
      FreevaPrimitive.lavender300.withValues(alpha: .15),
      FreevaPrimitive.lavender300.withValues(alpha: .6),
      FreevaPrimitive.lavender300.withValues(alpha: .85),
    ],
    dash: FreevaPrimitive.blue400.withValues(alpha: .7),
    haze: FreevaPrimitive.lavender300.withValues(alpha: .35),
    hillLeft: (FreevaPrimitive.violet700, FreevaPrimitive.violet900),
    hillRight: (FreevaPrimitive.blue800, FreevaPrimitive.blue900),
    trees: const [
      FreevaPrimitive.violet800,
      FreevaPrimitive.violet700,
      FreevaPrimitive.blue900,
      FreevaPrimitive.blue800,
      FreevaPrimitive.blue800,
      FreevaPrimitive.violet700,
      FreevaPrimitive.violet700,
      FreevaPrimitive.blue800,
      FreevaPrimitive.blue800,
      FreevaPrimitive.blue700,
    ],
    treeShadow: FreevaPrimitive.navy900.withValues(alpha: .35),
    lampPost: FreevaPrimitive.navy300.withValues(alpha: .35),
    lampGlow: FreevaPrimitive.cyan300.withValues(alpha: .28),
    lampLight: FreevaPrimitive.cyan200,
  );
}
