import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/season/season_art.dart';
import '../../../../core/season/season_motion.dart';
import '../../../../core/season/season_scenes.dart';

/// The Overview header with the holiday scene behind it (canvas page 16, row
/// 2). The ground of the scene meets the top of the card below, whatever the
/// header's height; the scene bleeds past the page margins, up under the
/// status bar, and scrolls away with the header.
class SeasonHeader extends StatelessWidget {
  const SeasonHeader({
    required this.scene,
    required this.margin,
    required this.child,
    super.key,
  });

  final OverviewScene scene;

  /// The page's side margin, which the scene ignores.
  final double margin;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final scale = width / SeasonScene.designWidth;
    const sky = SeasonScene.overviewSky;
    const below = SeasonScene.overviewHeight - sky - SeasonScene.cardTop;
    Widget moving(
      List<SeasonSprite> sprites,
      ValueListenable<double>? seconds,
    ) => Positioned.fill(
      child: SeasonSprites(
        sprites: sprites,
        scale: scale,
        offset: const Offset(0, sky),
        seconds: seconds,
      ),
    );
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: -margin,
          width: width,
          bottom: -below * scale,
          height: SeasonScene.overviewHeight * scale,
          child: IgnorePointer(
            child: ExcludeSemantics(
              child: SeasonMotion(
                scrollLimit: SeasonScene.cardTop * scale,
                watchFrames: true,
                builder: (context, seconds) => Stack(
                  children: [
                    RepaintBoundary(
                      child: SeasonImage(scene.picture, width: width),
                    ),
                    moving(scene.behind, seconds),
                    if (scene.hills case final hills?)
                      Positioned(
                        top: (sky + SeasonScene.hillsTop) * scale,
                        left: 0,
                        child: RepaintBoundary(
                          child: SeasonImage(hills, width: width),
                        ),
                      ),
                    moving(scene.sprites, seconds),
                    Positioned(
                      top: sky * scale,
                      left: 0,
                      right: 0,
                      height: SeasonScene.cardTop * scale,
                      child: SeasonPieces(
                        pieces: scene.pieces,
                        scale: scale,
                        seconds: seconds,
                        top: -14,
                        bottom: SeasonScene.cardTop + 10,
                        quiet: SeasonScene.overviewText,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Padding(
          // 22 to the card as usual, plus 56 for the scene to show.
          padding: EdgeInsets.only(bottom: 22 + 56 * scale),
          child: child,
        ),
      ],
    );
  }
}

/// What rests on the top edge of the balance card: petals, snow, a lotus.
class SeasonCardArt extends StatelessWidget {
  const SeasonCardArt({
    required this.scene,
    required this.margin,
    required this.child,
    super.key,
  });

  final OverviewScene scene;
  final double margin;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final art = scene.card;
    if (art == null) return child;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        child,
        Positioned(
          left: -margin,
          width: width,
          top: -SeasonScene.cardArtTop * width / SeasonScene.designWidth,
          child: IgnorePointer(child: SeasonImage(art, width: width)),
        ),
      ],
    );
  }
}

/// The status bar over a scene: clear at first (older Android versions put a
/// grey band there otherwise), then the page colour once the header has
/// scrolled under it, since with a scene the list runs up to the top.
class StatusBarShade extends StatelessWidget {
  const StatusBarShade({required this.controller, super.key});

  final ScrollController controller;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return IgnorePointer(
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: (dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
            .copyWith(statusBarColor: Colors.transparent),
        child: SizedBox(
          width: double.infinity,
          height: MediaQuery.viewPaddingOf(context).top,
          child: AnimatedBuilder(
            animation: controller,
            builder: (context, child) {
              final scrolled = controller.hasClients ? controller.offset : 0.0;
              return scrolled <= 0
                  ? const SizedBox.shrink()
                  : Opacity(opacity: (scrolled / 24).clamp(0, 1), child: child);
            },
            child: ColoredBox(color: Theme.of(context).scaffoldBackgroundColor),
          ),
        ),
      ),
    );
  }
}
