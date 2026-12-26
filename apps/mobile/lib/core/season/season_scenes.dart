import 'package:flutter/widgets.dart';

import '../theme/tokens.g.dart';
import 'season.dart';

/// A part that hangs and sways: [at] is the hanging point, [box] the picture
/// around it.
class SeasonSprite {
  const SeasonSprite(
    this.asset, {
    required this.at,
    required this.box,
    this.phase = 0,
    this.scale = 1,
  });

  final String asset;
  final Offset at;
  final Rect box;
  final double phase;
  final double scale;
}

/// A petal: where it rests in the still picture, its size, colour and how
/// long one fall takes.
class SeasonPetal {
  const SeasonPetal(this.rest, this.scale, this.color, this.seconds);
  final Offset rest;
  final double scale;
  final Color color;
  final double seconds;
}

/// The parts of one holiday scene, in the boards' 390-wide units. Pictures are
/// exported from the boards by `tool/season_assets/export.py`.
class SeasonScene {
  const SeasonScene({
    required this.overview,
    required this.overviewDark,
    required this.cardPetals,
    required this.cardPetalsDark,
    required this.overviewSprites,
    required this.overviewSpritesDark,
    required this.overviewPetals,
    required this.loading,
    required this.loadingDark,
    required this.branch,
    required this.loadingSprites,
    required this.loadingPetals,
    required this.wash,
    required this.washDark,
    required this.wave,
    required this.waveDark,
  });

  static const designWidth = 390.0;

  /// The Overview picture has 60 of extra sky above the board, and runs from
  /// there to 300; the balance card starts at 180.
  static const overviewHeight = 360.0;
  static const overviewSky = 60.0;
  static const cardTop = 180.0;

  /// The greeting and the title, above the card.
  static const overviewText = Rect.fromLTRB(20, 56, 232, 102);

  final String overview;
  final String overviewDark;

  /// Petals resting on the balance card: 390 × 84, from 12 above its top.
  final String cardPetals;
  final String cardPetalsDark;
  final List<SeasonSprite> overviewSprites;
  final List<SeasonSprite> overviewSpritesDark;
  final List<SeasonPetal> overviewPetals;

  /// 390 × 560, at the bottom of the loading screen.
  final String loading;
  final String loadingDark;

  /// 210 × 140, in the top right corner of the loading screen.
  final String branch;
  final List<SeasonSprite> loadingSprites;
  final List<SeasonPetal> loadingPetals;

  /// Colour on the balance card's top right corner.
  final Color wash;
  final Color washDark;

  /// The loading wave: line and highlight.
  final (Color, Color) wave;
  final (Color, Color) waveDark;

  /// Null while this app version has no drawing for [season].
  static SeasonScene? of(Season season) => switch (season) {
    Season.tet => _tet,
    _ => null,
  };

  static const _dir = 'assets/season';
  static const _banner = SeasonSprite(
    '$_dir/tet_banner.webp',
    at: Offset(49, 126),
    box: Rect.fromLTRB(-7, 0, 7, 46),
  );
  static const _tiny = '$_dir/tet_lantern_tiny.webp';
  static const _tinyBox = Rect.fromLTRB(-15, -9, 15, 25);
  static const _pink = FreevaPrimitive.rose300;
  static const _pale = FreevaPrimitive.rose200;
  static const _gold = FreevaPrimitive.gold400;

  static final _tet = SeasonScene(
    overview: '$_dir/tet_overview.webp',
    overviewDark: '$_dir/tet_dark_overview.webp',
    cardPetals: '$_dir/tet_card_petals.webp',
    cardPetalsDark: '$_dir/tet_dark_card_petals.webp',
    overviewSprites: const [
      _banner,
      SeasonSprite(_tiny, at: Offset(195, 152), box: _tinyBox, phase: 1),
    ],
    overviewSpritesDark: const [
      _banner,
      SeasonSprite(
        _tiny,
        at: Offset(195, 152),
        box: _tinyBox,
        phase: 1,
        scale: 1.095,
      ),
    ],
    // The first ones are kept on phones that show fewer: they fall clear of
    // the title.
    overviewPetals: const [
      SeasonPetal(Offset(228, 40), .85, _pink, 13),
      SeasonPetal(Offset(330, 30), .85, _pink, 18.1),
      SeasonPetal(Offset(254, 96), 1, _gold, 14.7),
      SeasonPetal(Offset(352, 116), 1, _gold, 13),
      SeasonPetal(Offset(292, 128), 1.15, _pale, 16.4),
      SeasonPetal(Offset(376, 70), 1.15, _pale, 14.7),
      SeasonPetal(Offset(196, 120), .85, _pink, 16.4),
      SeasonPetal(Offset(24, 30), 1, _gold, 18.1),
      SeasonPetal(Offset(110, 118), 1.15, _pale, 13),
    ],
    loading: '$_dir/tet_loading.webp',
    loadingDark: '$_dir/tet_dark_loading.webp',
    branch: '$_dir/tet_branch.webp',
    loadingSprites: const [
      SeasonSprite(
        '$_dir/tet_lantern_large.webp',
        at: Offset(352, 50),
        box: Rect.fromLTRB(-34, 0, 34, 88),
        phase: 1,
      ),
      SeasonSprite(
        '$_dir/tet_lantern_small.webp',
        at: Offset(302, 64),
        box: Rect.fromLTRB(-23, 0, 23, 57),
        phase: 2.2,
      ),
    ],
    loadingPetals: const [
      SeasonPetal(Offset(178, 142), 1.1, _pale, 17),
      SeasonPetal(Offset(350, 330), 1, _pink, 15),
      SeasonPetal(Offset(120, 396), .8, _pink, 19),
      SeasonPetal(Offset(208, 366), 1, _pale, 16),
      SeasonPetal(Offset(76, 470), 1.15, _pale, 18),
      SeasonPetal(Offset(300, 424), .85, _gold, 14),
      SeasonPetal(Offset(60, 96), 1, _pink, 16),
      SeasonPetal(Offset(150, 60), 1, _pale, 20),
      SeasonPetal(Offset(342, 226), .8, _pink, 17),
      SeasonPetal(Offset(36, 372), .8, _gold, 15),
      SeasonPetal(Offset(222, 520), 1, _pale, 18),
      SeasonPetal(Offset(356, 560), 1.1, _pink, 16),
    ],
    wash: _pale.withValues(alpha: .5),
    washDark: _pink.withValues(alpha: .22),
    wave: const (FreevaPrimitive.rose100, FreevaPrimitive.rose700),
    waveDark: const (FreevaPrimitive.rose900, FreevaPrimitive.rose300),
  );
}
