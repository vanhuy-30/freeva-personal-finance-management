import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import 'season.dart';
import 'season_scenes.dart';
import 'season_scope.dart';

/// One picture of a scene, decoded no larger than it is drawn. A picture that
/// fails to load leaves its place empty: the screen works without it.
class SeasonImage extends StatelessWidget {
  const SeasonImage(this.asset, {required this.width, super.key});

  final String asset;
  final double width;

  @override
  Widget build(BuildContext context) {
    final still = SeasonScope.of(context)?.tier == DecorTier.still;
    final density = MediaQuery.devicePixelRatioOf(context);
    return Image.asset(
      asset,
      width: width,
      fit: BoxFit.fitWidth,
      cacheWidth: (width * (still ? math.min(density, 2) : density)).ceil(),
      filterQuality: FilterQuality.medium,
      gaplessPlayback: true,
      excludeFromSemantics: true,
      errorBuilder: (_, _, _) => const SizedBox.shrink(),
    );
  }
}

/// Lanterns and banners: hang still, or sway 3° each way on phones that draw
/// the full scene. Placed in a [Stack] whose origin is the board's plus
/// [offset], at [scale] pixels per board unit.
class SeasonSprites extends StatelessWidget {
  const SeasonSprites({
    required this.sprites,
    required this.scale,
    required this.seconds,
    this.offset = Offset.zero,
    super.key,
  });

  final List<SeasonSprite> sprites;
  final double scale;
  final ValueListenable<double>? seconds;
  final Offset offset;

  static double angleAt(double t, double phase) {
    const period = 3.6;
    final p = ((t + phase) % (2 * period)) / period;
    final x = Curves.easeInOut.transform(p <= 1 ? p : 2 - p);
    return (x * 2 - 1) * 3 * math.pi / 180;
  }

  @override
  Widget build(BuildContext context) {
    final full = SeasonScope.of(context)?.tier == DecorTier.full;
    final seconds = full ? this.seconds : null;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        for (final sprite in sprites)
          () {
            final s = scale * sprite.scale;
            final box = sprite.box;
            final picture = SeasonImage(sprite.asset, width: box.width * s);
            return Positioned(
              left: (sprite.at.dx + offset.dx) * scale + box.left * s,
              top: (sprite.at.dy + offset.dy) * scale + box.top * s,
              width: box.width * s,
              height: box.height * s,
              child: seconds == null
                  ? picture
                  : AnimatedBuilder(
                      animation: seconds,
                      child: picture,
                      builder: (_, child) => Transform.rotate(
                        angle: angleAt(seconds.value, sprite.phase),
                        origin: Offset(-box.left * s, -box.top * s),
                        alignment: Alignment.topLeft,
                        child: child,
                      ),
                    ),
            );
          }(),
      ],
    );
  }
}

/// Petals falling from [top] to [bottom] (board units), or resting where the
/// board has them when [seconds] is null. Repaints alone, never its parents.
class SeasonPetals extends StatelessWidget {
  const SeasonPetals({
    required this.petals,
    required this.scale,
    required this.seconds,
    required this.top,
    required this.bottom,
    required this.quiet,
    super.key,
  });

  /// How many fall on phones that show a lighter scene.
  static const lightCount = 6;

  final List<SeasonPetal> petals;
  final double scale;
  final ValueListenable<double>? seconds;
  final double top;
  final double bottom;

  /// Where text stands. Petals fade out around it: behind a Vietnamese word
  /// one reads as a stray accent.
  final Rect quiet;

  @override
  Widget build(BuildContext context) {
    final light = SeasonScope.of(context)?.tier == DecorTier.light;
    return RepaintBoundary(
      child: CustomPaint(
        size: Size.infinite,
        painter: PetalPainter(
          petals: light ? petals.take(lightCount).toList() : petals,
          scale: scale,
          seconds: seconds,
          top: top,
          bottom: bottom,
          quiet: quiet,
        ),
      ),
    );
  }
}

class PetalPainter extends CustomPainter {
  PetalPainter({
    required this.petals,
    required this.scale,
    required this.seconds,
    required this.top,
    required this.bottom,
    required this.quiet,
  }) : super(repaint: seconds);

  final List<SeasonPetal> petals;
  final double scale;
  final ValueListenable<double>? seconds;
  final double top;
  final double bottom;
  final Rect quiet;

  static final Path _petal = Path()
    ..moveTo(0, 4)
    ..cubicTo(-4.5, 2, -5, -4, -1.2, -5)
    ..lineTo(0, -4)
    ..lineTo(1.2, -5)
    ..cubicTo(5, -4, 4.5, 2, 0, 4)
    ..close();

  /// 0 behind the text of [quiet], 1 from [_fade] units away.
  double visibilityAt(Offset at) {
    final dx = math.max(quiet.left - at.dx, at.dx - quiet.right);
    final dy = math.max(quiet.top - at.dy, at.dy - quiet.bottom);
    return (math.max(dx, dy) / _fade).clamp(0, 1);
  }

  static const _fade = 16.0;

  /// Drift to the left over one fall.
  static const _drift = -22.0;

  @override
  void paint(Canvas canvas, Size size) {
    final t = seconds?.value;
    canvas.scale(scale);
    final paint = Paint()..isAntiAlias = true;
    for (var i = 0; i < petals.length; i++) {
      final petal = petals[i];
      var at = petal.rest;
      var angle = i * .9;
      var opacity = .95;
      if (t != null) {
        final p = (t / petal.seconds + i * .618) % 1;
        final flutterPeriod = 2.6 + i % 3 * .5;
        final f = ((t + i * .7) % (2 * flutterPeriod)) / flutterPeriod;
        final swing = Curves.easeInOut.transform(f <= 1 ? f : 2 - f);
        at = Offset(
          petal.rest.dx + _drift * p + (swing * 18 - 9),
          top + (bottom - top) * p,
        );
        angle = (-50 + 110 * swing) * math.pi / 180;
        opacity *= visibilityAt(at);
        opacity *= (p / .12).clamp(0, 1) * ((1 - p) / .2).clamp(0, 1);
      }
      if (opacity <= 0) continue;
      paint.color = petal.color.withValues(alpha: opacity);
      canvas
        ..save()
        ..translate(at.dx, at.dy)
        ..rotate(angle)
        ..scale(petal.scale)
        ..drawPath(_petal, paint)
        ..restore();
    }
  }

  @override
  bool shouldRepaint(PetalPainter old) =>
      old.seconds != seconds ||
      old.scale != scale ||
      old.bottom != bottom ||
      old.quiet != quiet ||
      old.petals.length != petals.length;
}
