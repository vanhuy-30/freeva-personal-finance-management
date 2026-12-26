import 'package:flutter/material.dart';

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

  final SeasonScene scene;

  /// The page's side margin, which the scene ignores.
  final double margin;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final scale = width / SeasonScene.designWidth;
    final dark = Theme.of(context).brightness == Brightness.dark;
    const sky = SeasonScene.overviewSky;
    const below = SeasonScene.overviewHeight - sky - SeasonScene.cardTop;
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
                      child: SeasonImage(
                        dark ? scene.overviewDark : scene.overview,
                        width: width,
                      ),
                    ),
                    Positioned.fill(
                      child: SeasonSprites(
                        sprites: dark
                            ? scene.overviewSpritesDark
                            : scene.overviewSprites,
                        scale: scale,
                        offset: const Offset(0, sky),
                        seconds: seconds,
                      ),
                    ),
                    Positioned(
                      top: sky * scale,
                      left: 0,
                      right: 0,
                      height: SeasonScene.cardTop * scale,
                      child: SeasonPetals(
                        petals: scene.overviewPetals,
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

/// Petals resting on the top edge of the balance card.
class SeasonCardPetals extends StatelessWidget {
  const SeasonCardPetals({
    required this.scene,
    required this.margin,
    required this.child,
    super.key,
  });

  final SeasonScene scene;
  final double margin;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        child,
        Positioned(
          left: -margin,
          width: width,
          top: -12 * width / SeasonScene.designWidth,
          child: IgnorePointer(
            child: SeasonImage(
              dark ? scene.cardPetalsDark : scene.cardPetals,
              width: width,
            ),
          ),
        ),
      ],
    );
  }
}

/// Covers the status bar with the page colour once the header has scrolled
/// under it: with a scene the list runs up to the top of the screen.
class StatusBarShade extends StatelessWidget {
  const StatusBarShade({required this.controller, super.key});

  final ScrollController controller;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        final scrolled = controller.hasClients ? controller.offset : 0.0;
        return scrolled <= 0
            ? const SizedBox.shrink()
            : Opacity(opacity: (scrolled / 24).clamp(0, 1), child: child);
      },
      child: Container(
        height: MediaQuery.viewPaddingOf(context).top,
        color: Theme.of(context).scaffoldBackgroundColor,
      ),
    ),
  );
}
