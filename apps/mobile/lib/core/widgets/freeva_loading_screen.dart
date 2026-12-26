import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../l10n/generated/app_localizations.dart';
import '../season/season_art.dart';
import '../season/season_motion.dart';
import '../season/season_scenes.dart';
import '../season/season_scope.dart';
import '../season/season_text.dart';
import '../theme/tokens.g.dart';
import 'loading_scene_painter.dart';

/// Full-screen wait while the app opens (checking the session, consent,
/// server settings). Boards `LoadSplash` and `LoadSplashDark` (page 06 · row
/// A0): logo, one line, a small wave loader and the mountain scene, by night
/// in the dark theme. With reduced motion everything holds still. On a holiday
/// the same road wears that holiday (canvas page 16, row 1).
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
    final darkTheme = Theme.of(context).brightness == Brightness.dark;
    final look = SeasonScope.of(context);
    final season = look == null ? null : SeasonScene.of(look.season);
    final scene = darkTheme ? season?.loadingDark : season?.loading;
    final dark = scene?.night ?? darkTheme;
    final (waveLine, waveHighlight) =
        scene?.wave ??
        (dark
            ? (FreevaPrimitive.navy600, FreevaPrimitive.blue400)
            : (FreevaPrimitive.blue200, FreevaPrimitive.blue600));
    return AnnotatedRegion<SystemUiOverlayStyle>(
      // Older Android versions put a grey band there otherwise.
      value: (dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
          .copyWith(statusBarColor: Colors.transparent),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: dark ? FreevaPrimitive.navy900 : FreevaPrimitive.ink25,
          gradient: scene?.sky,
        ),
        child: CustomMultiChildLayout(
          delegate: _LoadingLayout(
            MediaQuery.paddingOf(context).top,
            season: scene != null,
            clear: scene?.clear ?? 140,
          ),
          children: [
            LayoutId(
              id: _LoadingLayout.scene,
              child: ExcludeSemantics(
                child: scene == null
                    ? ValueListenableBuilder<double>(
                        valueListenable: _seconds,
                        builder: (context, t, _) => CustomPaint(
                          painter: LoadingScenePainter(
                            seconds: still ? null : t,
                            dark: dark,
                          ),
                        ),
                      )
                    : _SeasonGround(scene: scene),
              ),
            ),
            if (scene != null) ...[
              LayoutId(
                id: _LoadingLayout.pieces,
                child: ExcludeSemantics(
                  child: _SeasonFall(pieces: scene.pieces),
                ),
              ),
              LayoutId(
                id: _LoadingLayout.top,
                child: ExcludeSemantics(child: _SeasonTop(scene: scene)),
              ),
            ],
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
                      look == null
                          ? s.loadingTagline
                          : seasonLoadingLine(s, look),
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
                                line: waveLine,
                                highlight: waveHighlight,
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
/// content moves up, and if it still reaches the birds or stars ([clear])
/// the scene slides down out of the way.
class _LoadingLayout extends MultiChildLayoutDelegate {
  _LoadingLayout(this.safeTop, {required this.season, required this.clear});

  static const scene = 'scene';
  static const content = 'content';
  static const pieces = 'pieces';
  static const top = 'top';
  final double safeTop;

  /// A holiday scene: falling pieces, and something at the top of the page.
  final bool season;

  /// How far down the scene the text may reach, in board units.
  final double clear;

  @override
  void performLayout(Size size) {
    final s = size.width / LoadingScenePainter.designWidth;
    final sceneHeight = LoadingScenePainter.designHeight * s;
    final clear = this.clear * s;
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
    if (!season) return;
    layoutChild(pieces, BoxConstraints.tight(size));
    positionChild(pieces, Offset.zero);
    layoutChild(_LoadingLayout.top, BoxConstraints.tight(size));
    // On short phones the logo moves up to where the branch hangs: no branch.
    final fits = top >= 140 * s;
    positionChild(
      _LoadingLayout.top,
      fits ? Offset.zero : Offset(0, -2 * size.height),
    );
  }

  @override
  bool shouldRelayout(_LoadingLayout oldDelegate) =>
      oldDelegate.safeTop != safeTop ||
      oldDelegate.season != season ||
      oldDelegate.clear != clear;
}

class _SeasonFall extends StatelessWidget {
  const _SeasonFall({required this.pieces});

  final List<SeasonPiece> pieces;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final scale = size.width / SeasonScene.designWidth;
    // The logo and the two lines; higher up on short phones.
    final textTop = size.height < 780
        ? MediaQuery.paddingOf(context).top + FreevaSpace.s6
        : 168.0;
    final quiet = Rect.fromLTRB(32, textTop, 322, 346);
    return SeasonMotion(
      builder: (context, seconds) => SeasonPieces(
        pieces: pieces,
        scale: scale,
        seconds: seconds,
        top: -14,
        bottom: size.height / scale + 14,
        quiet: Rect.fromLTRB(
          quiet.left / scale,
          quiet.top / scale,
          quiet.right / scale,
          quiet.bottom / scale,
        ),
      ),
    );
  }
}

/// The picture at the bottom, and what moves in it.
class _SeasonGround extends StatelessWidget {
  const _SeasonGround({required this.scene});

  final LoadingScene scene;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        RepaintBoundary(child: SeasonImage(scene.picture, width: width)),
        if (scene.ground.isNotEmpty)
          Positioned.fill(
            child: SeasonMotion(
              builder: (context, seconds) => SeasonSprites(
                sprites: scene.ground,
                scale: width / SeasonScene.designWidth,
                seconds: seconds,
              ),
            ),
          ),
      ],
    );
  }
}

/// The branch or the stars, with lanterns, birds or fireworks in front.
class _SeasonTop extends StatelessWidget {
  const _SeasonTop({required this.scene});

  final LoadingScene scene;

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.sizeOf(context).width / SeasonScene.designWidth;
    return SeasonMotion(
      builder: (context, seconds) => Stack(
        clipBehavior: Clip.none,
        children: [
          if (scene.top case final top?)
            Positioned(
              top: 0,
              right: 0,
              child: RepaintBoundary(
                child: SeasonImage(top, width: scene.topWidth * scale),
              ),
            ),
          Positioned.fill(
            child: SeasonSprites(
              sprites: scene.sprites,
              scale: scale,
              seconds: seconds,
            ),
          ),
        ],
      ),
    );
  }
}

/// A short wave with a 9 px highlight running along it every 1.2 s.
class _WavePainter extends CustomPainter {
  _WavePainter(this.seconds, {required this.line, required this.highlight});

  final double? seconds;
  final Color line;
  final Color highlight;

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
    canvas.drawPath(_wave, stroke(line));
    // Dash 9 on, 40 off, offset running 49 → 0 (board CSS).
    final start = ((seconds ?? 1.2) % 1.2) / 1.2 * 49;
    final hi = stroke(highlight);
    for (final a in [start, start - 49]) {
      final from = math.max(0.0, a), to = math.min(_metric.length, a + 9);
      if (to > from) canvas.drawPath(_metric.extractPath(from, to), hi);
    }
  }

  @override
  bool shouldRepaint(_WavePainter oldDelegate) =>
      oldDelegate.seconds != seconds ||
      oldDelegate.line != line ||
      oldDelegate.highlight != highlight;
}
