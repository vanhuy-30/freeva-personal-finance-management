import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../l10n/generated/app_localizations.dart';
import '../theme/tokens.g.dart';
import 'loading_scene_painter.dart';

/// Full-screen wait while the app opens (checking the session, consent,
/// server settings). Boards `LoadSplash` and `LoadSplashDark` (page 06 · row
/// A0): logo, one line, a small wave loader and the mountain scene, by night
/// in the dark theme. With reduced motion everything holds still.
class FreevaLoadingScreen extends StatefulWidget {
  const FreevaLoadingScreen({super.key});

  @override
  State<FreevaLoadingScreen> createState() => _FreevaLoadingScreenState();
}

class _FreevaLoadingScreenState extends State<FreevaLoadingScreen>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);
  final _seconds = ValueNotifier<double>(0);

  void _tick(Duration elapsed) =>
      _seconds.value = elapsed.inMicroseconds / Duration.microsecondsPerSecond;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = MediaQuery.disableAnimationsOf(context);
    if (still && _ticker.isActive) {
      _ticker.stop();
      _seconds.value = 0;
    } else if (!still && !_ticker.isActive) {
      _ticker.start();
    }
  }

  @override
  void dispose() {
    _ticker.dispose();
    _seconds.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final still = MediaQuery.disableAnimationsOf(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: ColoredBox(
        color: dark ? FreevaPrimitive.navy900 : FreevaPrimitive.ink25,
        child: CustomMultiChildLayout(
          delegate: _LoadingLayout(MediaQuery.paddingOf(context).top),
          children: [
            LayoutId(
              id: _LoadingLayout.scene,
              child: ExcludeSemantics(
                child: ValueListenableBuilder<double>(
                  valueListenable: _seconds,
                  builder: (context, t, _) => CustomPaint(
                    painter: LoadingScenePainter(
                      seconds: still ? null : t,
                      dark: dark,
                    ),
                  ),
                ),
              ),
            ),
            LayoutId(
              id: _LoadingLayout.content,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Transform.translate(
                    offset: const Offset(-6, 0),
                    child: Image.asset(
                      dark
                          ? 'assets/brand/freeva-logo-lockup-dark.png'
                          : 'assets/brand/freeva-logo-lockup.png',
                      width: 224,
                      height: 224 * 299 / 896,
                      semanticLabel: s.appTitle,
                    ),
                  ),
                  const SizedBox(height: FreevaSpace.s5h),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 300),
                    child: Text(
                      s.loadingTagline,
                      style: TextStyle(
                        fontFamily: FreevaTypography.fontFamily,
                        fontSize: 25,
                        height: 33 / 25,
                        fontWeight: FontWeight.w500,
                        letterSpacing: -.4,
                        color: dark
                            ? FreevaPrimitive.ink50
                            : FreevaPrimitive.ink900,
                      ),
                    ),
                  ),
                  const SizedBox(height: 26),
                  Semantics(
                    liveRegion: true,
                    child: Row(
                      children: [
                        ExcludeSemantics(
                          child: ValueListenableBuilder<double>(
                            valueListenable: _seconds,
                            builder: (context, t, _) => CustomPaint(
                              size: const Size(32, 14),
                              painter: _WavePainter(
                                still ? null : t,
                                dark: dark,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: FreevaSpace.s3),
                        Flexible(
                          child: Text(
                            s.loadingData,
                            style: TextStyle(
                              fontFamily: FreevaTypography.fontFamily,
                              fontSize: 15,
                              height: 22 / 15,
                              fontWeight: FontWeight.w500,
                              color: dark
                                  ? FreevaPrimitive.navy300
                                  : FreevaPrimitive.ink500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Scene at the bottom, content from 168 down (board). On short phones the
/// content moves up, and if it still reaches the birds or stars (scene y 140)
/// the scene slides down out of the way.
class _LoadingLayout extends MultiChildLayoutDelegate {
  _LoadingLayout(this.safeTop);

  static const scene = 'scene';
  static const content = 'content';
  final double safeTop;

  @override
  void performLayout(Size size) {
    final s = size.width / LoadingScenePainter.designWidth;
    final sceneHeight = LoadingScenePainter.designHeight * s;
    final clear = 140 * s; // above the birds
    final text = layoutChild(
      content,
      BoxConstraints(maxWidth: math.max(0, size.width - 64)),
    );
    final top = math.max(
      safeTop + FreevaSpace.s6,
      math.min(
        168.0,
        size.height - sceneHeight + clear - FreevaSpace.s4 - text.height,
      ),
    );
    positionChild(content, Offset(32, top));
    layoutChild(scene, BoxConstraints.tight(Size(size.width, sceneHeight)));
    final sceneTop = math.max(
      size.height - sceneHeight,
      top + text.height + FreevaSpace.s4 - clear,
    );
    positionChild(scene, Offset(0, sceneTop));
  }

  @override
  bool shouldRelayout(_LoadingLayout oldDelegate) =>
      oldDelegate.safeTop != safeTop;
}

/// A short wave with a 9 px highlight running along it every 1.2 s.
class _WavePainter extends CustomPainter {
  _WavePainter(this.seconds, {required this.dark});

  final double? seconds;
  final bool dark;

  static final Path _wave = Path()
    ..moveTo(2, 11)
    ..cubicTo(7, 3, 11, 3, 15, 7.5)
    ..cubicTo(19, 12, 24, 12, 30, 3);
  static final PathMetric _metric = _wave.computeMetrics().first;

  @override
  void paint(Canvas canvas, Size size) {
    Paint stroke(Color c) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(
      _wave,
      stroke(dark ? FreevaPrimitive.navy600 : FreevaPrimitive.blue200),
    );
    // Dash 9 on, 40 off, offset running 49 → 0 (board CSS).
    final start = ((seconds ?? 1.2) % 1.2) / 1.2 * 49;
    final hi = stroke(dark ? FreevaPrimitive.blue400 : FreevaPrimitive.blue600);
    for (final a in [start, start - 49]) {
      final from = math.max(0.0, a), to = math.min(_metric.length, a + 9);
      if (to > from) canvas.drawPath(_metric.extractPath(from, to), hi);
    }
  }

  @override
  bool shouldRepaint(_WavePainter oldDelegate) =>
      oldDelegate.seconds != seconds || oldDelegate.dark != dark;
}
