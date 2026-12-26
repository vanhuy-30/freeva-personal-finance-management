import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../theme/tokens.g.dart';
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

/// The parts that move on their own: at rest, or each in its own way on phones
/// that draw the full scene. Placed in a [Stack] whose origin is the board's
/// plus [offset], at [scale] pixels per board unit.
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

  /// 0 → 1 → 0, eased, [period] seconds each way.
  static double _swing(double t, double period) {
    final p = (t % (2 * period)) / period;
    return Curves.easeInOut.transform(p <= 1 ? p : 2 - p);
  }

  static Matrix4 _move(SpriteMotion motion, double t, double scale) {
    const degree = math.pi / 180;
    return switch (motion) {
      SpriteMotion.sway => Matrix4.rotationZ(
        (_swing(t, 3.6) * 2 - 1) * 3 * degree,
      ),
      SpriteMotion.wave => Matrix4.skewY(
        (_swing(t, 2.6) * 2 - 1) * 2.5 * degree,
      ),
      SpriteMotion.glide => () {
        final x = _swing(t, 9) * 2 - 1;
        return Matrix4.translationValues(10 * x * scale, -3 * x * scale, 0);
      }(),
      SpriteMotion.spin => Matrix4.rotationZ(t / 160 * 2 * math.pi),
      SpriteMotion.bloom => () {
        final p = (t % _bloomPeriod) / _bloomPeriod;
        final open = Curves.easeOut.transform((p / .45).clamp(0, 1));
        final s = .3 + .7 * open + .06 * ((p - .45) / .35).clamp(0, 1);
        return Matrix4.diagonal3Values(s, s, 1);
      }(),
    };
  }

  static const _bloomPeriod = 6.8;

  static double _opacity(SpriteMotion motion, double t) {
    if (motion != SpriteMotion.bloom) return 1;
    final p = (t % _bloomPeriod) / _bloomPeriod;
    return (p / .18).clamp(0.0, 1.0) * ((.8 - p) / .35).clamp(0.0, 1.0);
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
                      builder: (_, child) {
                        final t = seconds.value + sprite.phase;
                        return Transform(
                          transform: _move(sprite.motion, t, scale),
                          origin: Offset(-box.left * s, -box.top * s),
                          child: Opacity(
                            opacity: _opacity(sprite.motion, t),
                            child: child,
                          ),
                        );
                      },
                    ),
            );
          }(),
      ],
    );
  }
}

/// Petals, snow, sparks… crossing the scene between [top] and [bottom] (board
/// units), or resting where the board has them when [seconds] is null.
/// Repaints alone, never its parents.
class SeasonPieces extends StatelessWidget {
  const SeasonPieces({
    required this.pieces,
    required this.scale,
    required this.seconds,
    required this.top,
    required this.bottom,
    required this.quiet,
    super.key,
  });

  /// How many there are on phones that show a lighter scene.
  static const lightCount = 6;

  final List<SeasonPiece> pieces;
  final double scale;
  final ValueListenable<double>? seconds;
  final double top;
  final double bottom;

  /// Where text stands. Pieces fade out around it: behind a Vietnamese word
  /// one reads as a stray accent.
  final Rect quiet;

  @override
  Widget build(BuildContext context) {
    final light = SeasonScope.of(context)?.tier == DecorTier.light;
    return RepaintBoundary(
      child: CustomPaint(
        size: Size.infinite,
        painter: PiecePainter(
          pieces: light ? pieces.take(lightCount).toList() : pieces,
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

class PiecePainter extends CustomPainter {
  PiecePainter({
    required this.pieces,
    required this.scale,
    required this.seconds,
    required this.top,
    required this.bottom,
    required this.quiet,
  }) : super(repaint: seconds);

  final List<SeasonPiece> pieces;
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

  static final Path _spark = Path()
    ..addPolygon(const [
      Offset(0, -1),
      Offset(.26, -.26),
      Offset(1, 0),
      Offset(.26, .26),
      Offset(0, 1),
      Offset(-.26, .26),
      Offset(-1, 0),
      Offset(-.26, -.26),
    ], true);

  static final Path _lantern = Path()
    ..moveTo(-5, -6.5)
    ..cubicTo(-5, -9.5, 5, -9.5, 5, -6.5)
    ..lineTo(3.8, 5)
    ..lineTo(-3.8, 5)
    ..close();

  static final Path _flame = Path()
    ..moveTo(-3, -6)
    ..cubicTo(-3, -7.6, 3, -7.6, 3, -6)
    ..lineTo(2.2, 5)
    ..lineTo(-2.2, 5)
    ..close();

  /// 0 behind the text of [quiet], 1 from [_fade] units away.
  double visibilityAt(Offset at) {
    final dx = math.max(quiet.left - at.dx, at.dx - quiet.right);
    final dy = math.max(quiet.top - at.dy, at.dy - quiet.bottom);
    return (math.max(dx, dy) / _fade).clamp(0, 1);
  }

  static const _fade = 16.0;

  /// Sideways movement over one trip.
  static double _drift(PieceShape shape, int i) => switch (shape) {
    PieceShape.petal => -22,
    PieceShape.spark => 10,
    PieceShape.snow => -14.0 + i % 4 * 9,
    PieceShape.ember || PieceShape.lantern => i.isEven ? 12 : -12,
    PieceShape.firefly => 0,
  };

  @override
  void paint(Canvas canvas, Size size) {
    final t = seconds?.value;
    canvas.scale(scale);
    for (var i = 0; i < pieces.length; i++) {
      final piece = pieces[i];
      final shape = piece.shape;
      final turns = shape == PieceShape.petal || shape == PieceShape.spark;
      var at = piece.rest;
      var angle = shape == PieceShape.petal ? i * .9 : 0.0;
      var opacity = .95;
      if (t != null) {
        final flutterPeriod = 2.6 + i % 3 * .5;
        final f = ((t + i * .7) % (2 * flutterPeriod)) / flutterPeriod;
        final swing = Curves.easeInOut.transform(f <= 1 ? f : 2 - f);
        if (shape == PieceShape.firefly) {
          final g = ((t + i) % (2 * piece.seconds)) / piece.seconds;
          final glide = Curves.easeInOut.transform(g <= 1 ? g : 2 - g) * 2 - 1;
          at += Offset(10 * glide, -3 * glide);
        } else {
          final p = (t / piece.seconds + i * .618) % 1;
          at = Offset(
            piece.rest.dx + _drift(shape, i) * p + (turns ? swing * 18 - 9 : 0),
            shape.rises
                ? bottom + (top - bottom) * p
                : top + (bottom - top) * p,
          );
          opacity *= (p / .12).clamp(0, 1) * ((1 - p) / .2).clamp(0, 1);
        }
        if (turns) angle = (-50 + 110 * swing) * math.pi / 180;
        if (shape == PieceShape.firefly || shape == PieceShape.ember) {
          opacity *= .25 + .75 * swing;
        }
        opacity *= visibilityAt(at);
      }
      if (opacity <= 0) continue;
      canvas
        ..save()
        ..translate(at.dx, at.dy)
        ..rotate(angle)
        ..scale(piece.scale);
      _draw(canvas, piece, opacity);
      canvas.restore();
    }
  }

  void _draw(Canvas canvas, SeasonPiece piece, double opacity) {
    Paint fill(Color color, [double alpha = 1]) =>
        Paint()..color = color.withValues(alpha: opacity * alpha);
    switch (piece.shape) {
      case PieceShape.petal:
        canvas.drawPath(_petal, fill(piece.color));
      case PieceShape.spark:
        canvas.drawPath(_spark, fill(piece.color));
      case PieceShape.snow:
        canvas.drawCircle(Offset.zero, 1, fill(piece.color));
      case PieceShape.ember:
        canvas
          ..drawCircle(Offset.zero, 4.5, fill(piece.color, .28))
          ..drawCircle(Offset.zero, 1.7, fill(piece.color));
      case PieceShape.firefly:
        canvas
          ..drawCircle(Offset.zero, 4.5, fill(piece.color, .3))
          ..drawCircle(Offset.zero, 1.6, fill(FreevaPrimitive.amber50));
      case PieceShape.lantern:
        canvas
          ..drawCircle(Offset.zero, 13, fill(FreevaPrimitive.orange300, .22))
          ..drawPath(_lantern, fill(piece.color))
          ..drawPath(_flame, fill(FreevaPrimitive.orange300))
          ..drawLine(
            const Offset(-3.8, 5),
            const Offset(3.8, 5),
            fill(FreevaPrimitive.orange800)..strokeWidth = 1.1,
          );
    }
  }

  @override
  bool shouldRepaint(PiecePainter old) =>
      old.seconds != seconds ||
      old.scale != scale ||
      old.bottom != bottom ||
      old.quiet != quiet ||
      !listEquals(old.pieces, pieces);
}
