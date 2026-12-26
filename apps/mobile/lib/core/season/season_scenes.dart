import 'package:flutter/widgets.dart';

import '../theme/tokens.g.dart';
import 'season.dart';

/// How a part moves on phones that draw the full scene.
enum SpriteMotion {
  /// Hangs and sways 3° each way.
  sway,

  /// Waves like a flag.
  wave,

  /// Floats a little back and forth.
  glide,

  /// Turns once in 160 s.
  spin,

  /// A firework: opens, holds, fades.
  bloom,
}

/// A part drawn on its own so that it can move: [at] is the point it hangs
/// from or turns around, [box] the picture around that point.
class SeasonSprite {
  const SeasonSprite(
    this.asset, {
    required this.at,
    required this.box,
    this.motion = SpriteMotion.sway,
    this.phase = 0,
    this.scale = 1,
  });

  final String asset;
  final Offset at;
  final Rect box;
  final SpriteMotion motion;
  final double phase;
  final double scale;
}

enum PieceShape {
  petal,
  spark,
  snow,

  /// A golden speck, rising.
  ember,

  /// A sky lantern, rising.
  lantern,

  /// Stays around its place, glowing on and off.
  firefly;

  bool get rises => this == ember || this == lantern;
}

/// A small painted thing: where it rests in the still picture, its size,
/// colour and how long one trip across the scene takes.
class SeasonPiece {
  const SeasonPiece(
    this.rest,
    this.scale,
    this.color,
    this.seconds, [
    this.shape = PieceShape.petal,
  ]);

  final Offset rest;
  final double scale;
  final Color color;
  final double seconds;
  final PieceShape shape;
}

/// The Overview scene, in one theme.
class OverviewScene {
  const OverviewScene({
    required this.picture,
    this.behind = const [],
    this.hills,
    this.sprites = const [],
    this.pieces = const [],
    this.card,
    this.wash,
  });

  final String picture;

  /// What moves behind [hills]: 390 × 210, from 90 to 300 of the board.
  final List<SeasonSprite> behind;
  final String? hills;
  final List<SeasonSprite> sprites;

  /// The first ones are kept on phones that show fewer.
  final List<SeasonPiece> pieces;

  /// What rests on the balance card: 390 × 102, from 30 above its top.
  final String? card;

  /// Colour on the balance card's top right corner; null keeps the usual one.
  final Color? wash;
}

/// The loading screen, in one theme.
class LoadingScene {
  const LoadingScene({
    required this.picture,
    required this.night,
    required this.wave,
    this.sky,
    this.ground = const [],
    this.top,
    this.topWidth = SeasonScene.designWidth,
    this.sprites = const [],
    this.pieces = const [],
    this.clear = 140,
  });

  /// 390 × 560, at the bottom of the screen.
  final String picture;

  /// A dark sky, whatever the theme: light logo, words and status bar.
  final bool night;

  /// The loading wave: line and highlight.
  final (Color, Color) wave;

  /// Null keeps the page colour.
  final Gradient? sky;

  /// What moves in [picture], in its units.
  final List<SeasonSprite> ground;

  /// Still things at the top of the screen, from the right edge.
  final String? top;
  final double topWidth;
  final List<SeasonSprite> sprites;
  final List<SeasonPiece> pieces;

  /// How far down [picture] the words may reach.
  final double clear;
}

/// One holiday, in the boards' 390-wide units. Pictures are exported from the
/// boards by `tool/season_assets/export.py`.
class SeasonScene {
  const SeasonScene({
    required this.overview,
    required this.overviewDark,
    required this.loading,
    required this.loadingDark,
  });

  static const designWidth = 390.0;

  /// The Overview picture has 60 of extra sky above the board, and runs from
  /// there to 300; the balance card starts at 180.
  static const overviewHeight = 360.0;
  static const overviewSky = 60.0;
  static const hillsTop = 90.0;
  static const cardTop = 180.0;
  static const cardArtTop = 30.0;

  /// The greeting and the title, above the card.
  static const overviewText = Rect.fromLTRB(20, 56, 232, 102);

  final OverviewScene overview;
  final OverviewScene overviewDark;
  final LoadingScene loading;
  final LoadingScene loadingDark;

  static SeasonScene of(Season season) => switch (season) {
    Season.newYear => _newYear,
    Season.tet => _tet,
    Season.reunification || Season.national => _national,
    Season.midAutumn => _midAutumn,
    Season.christmas => _christmas,
  };

  static const _dir = 'assets/season';

  static LinearGradient _sky(List<Color> colors, List<double> stops) =>
      LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: colors,
        stops: stops,
      );

  // --- Tết

  static const _pink = FreevaPrimitive.rose300;
  static const _pale = FreevaPrimitive.rose200;
  static const _gold = FreevaPrimitive.gold400;
  static const _banner = SeasonSprite(
    '$_dir/tet_banner.webp',
    at: Offset(49, 126),
    box: Rect.fromLTRB(-7, 0, 7, 46),
  );
  static const _tetPieces = [
    SeasonPiece(Offset(240, 40), .85, _pink, 13),
    SeasonPiece(Offset(330, 30), .85, _pink, 18.1),
    SeasonPiece(Offset(254, 96), 1, _gold, 14.7),
    SeasonPiece(Offset(352, 116), 1, _gold, 13),
    SeasonPiece(Offset(292, 128), 1.15, _pale, 16.4),
    SeasonPiece(Offset(376, 70), 1.15, _pale, 14.7),
    SeasonPiece(Offset(196, 120), .85, _pink, 16.4),
    SeasonPiece(Offset(24, 30), 1, _gold, 18.1),
    SeasonPiece(Offset(110, 118), 1.15, _pale, 13),
  ];

  static SeasonSprite _tetLantern(double scale) => SeasonSprite(
    '$_dir/tet_lantern_tiny.webp',
    at: const Offset(195, 152),
    box: const Rect.fromLTRB(-15, -9, 15, 25),
    phase: 1,
    scale: scale,
  );

  static LoadingScene _tetLoading({required bool dark}) => LoadingScene(
    picture: '$_dir/tet_${dark ? 'dark_' : ''}loading.webp',
    night: dark,
    clear: dark ? 78 : 140, // the night sky has stars higher up
    wave: dark
        ? (FreevaPrimitive.rose900, FreevaPrimitive.rose300)
        : (FreevaPrimitive.rose100, FreevaPrimitive.rose700),
    top: '$_dir/tet_top.webp',
    topWidth: 210,
    sprites: const [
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
    pieces: const [
      SeasonPiece(Offset(178, 142), 1.1, _pale, 17),
      SeasonPiece(Offset(350, 330), 1, _pink, 15),
      SeasonPiece(Offset(120, 396), .8, _pink, 19),
      SeasonPiece(Offset(208, 366), 1, _pale, 16),
      SeasonPiece(Offset(76, 470), 1.15, _pale, 18),
      SeasonPiece(Offset(300, 424), .85, _gold, 14),
      SeasonPiece(Offset(60, 96), 1, _pink, 16),
      SeasonPiece(Offset(150, 60), 1, _pale, 20),
      SeasonPiece(Offset(342, 226), .8, _pink, 17),
      SeasonPiece(Offset(36, 372), .8, _gold, 15),
      SeasonPiece(Offset(222, 520), 1, _pale, 18),
      SeasonPiece(Offset(356, 560), 1.1, _pink, 16),
    ],
  );

  static final _tet = SeasonScene(
    overview: OverviewScene(
      picture: '$_dir/tet_overview.webp',
      sprites: [_banner, _tetLantern(1)],
      pieces: _tetPieces,
      card: '$_dir/tet_card.webp',
      wash: _pale.withValues(alpha: .5),
    ),
    overviewDark: OverviewScene(
      picture: '$_dir/tet_dark_overview.webp',
      sprites: [_banner, _tetLantern(1.095)],
      pieces: _tetPieces,
      card: '$_dir/tet_dark_card.webp',
      wash: _pink.withValues(alpha: .22),
    ),
    loading: _tetLoading(dark: false),
    loadingDark: _tetLoading(dark: true),
  );

  // --- Năm mới

  static SeasonSprite _firework(
    String name,
    double x,
    double y,
    double radius,
    double phase,
  ) => SeasonSprite(
    '$_dir/new_year_$name.webp',
    at: Offset(x, y),
    box: Rect.fromCircle(center: Offset.zero, radius: radius),
    motion: SpriteMotion.bloom,
    phase: phase,
  );

  static OverviewScene _newYearOverview({required bool dark}) {
    // By day the bursts are deeper; by night the loading screen's fit.
    final day = dark ? '' : 'day_';
    return OverviewScene(
      picture: '$_dir/new_year_${dark ? 'dark_' : ''}overview.webp',
      behind: [
        _firework('${day}gold', 226, 130, 32, 1.5),
        _firework('${day}blue', 150, 136, 23, 2.9),
        _firework('${day}pink', 306, 128, 25, 4.4),
        _firework('${day}violet', 38, 130, 20, 5.8),
        _firework('${day}sky', 372, 142, 17, .3),
      ],
      hills: '$_dir/new_year_${dark ? 'dark_' : ''}hills.webp',
      pieces: const [
        SeasonPiece(Offset(244, 40), 3.6, _gold, 14, PieceShape.spark),
        SeasonPiece(Offset(250, 120), 4.6, _amber, 16, PieceShape.spark),
        SeasonPiece(Offset(286, 26), 3.6, _sky300, 18, PieceShape.spark),
        SeasonPiece(Offset(318, 122), 4.6, _gold, 14, PieceShape.spark),
        SeasonPiece(Offset(346, 40), 3.6, _amber, 16, PieceShape.spark),
        SeasonPiece(Offset(374, 108), 4.6, _sky300, 18, PieceShape.spark),
        SeasonPiece(Offset(182, 128), 3.6, _gold, 14, PieceShape.spark),
        SeasonPiece(Offset(60, 30), 4.6, _amber, 16, PieceShape.spark),
      ],
      wash: _amber.withValues(alpha: dark ? .2 : .3),
    );
  }

  static const _amber = FreevaPrimitive.amber300;
  static const _sky300 = FreevaPrimitive.blue300;

  static final _newYearLoading = LoadingScene(
    picture: '$_dir/new_year_loading.webp',
    night: true,
    wave: (FreevaPrimitive.blue700, _amber),
    sky: _sky(
      const [
        FreevaPrimitive.seasonSkyNewYear1,
        FreevaPrimitive.seasonSkyNewYear2,
        FreevaPrimitive.seasonSkyNewYear3,
      ],
      const [0, .42, .66],
    ),
    ground: [
      _firework('gold', 268, 136, 78, 1),
      _firework('blue', 140, 150, 48, 4),
    ],
    top: '$_dir/new_year_top.webp',
    sprites: [
      _firework('pink', 318, 86, 68, 2),
      _firework('sky', 222, 52, 38, 5),
      _firework('violet', 70, 84, 43, 3),
    ],
    clear: 78,
  );

  static final _newYear = SeasonScene(
    overview: _newYearOverview(dark: false),
    overviewDark: _newYearOverview(dark: true),
    loading: _newYearLoading,
    loadingDark: _newYearLoading,
  );

  // --- 30/4 and Quốc khánh

  static SeasonSprite _flag(double x, double y, double height, double phase) =>
      SeasonSprite(
        '$_dir/national_flag.webp',
        at: Offset(x, y),
        box: const Rect.fromLTRB(-1, -6, 52, 39),
        motion: SpriteMotion.wave,
        phase: phase,
        scale: height / 33,
      );

  static SeasonSprite _bird(double x, double y, double scale, double phase) =>
      SeasonSprite(
        '$_dir/national_bird.webp',
        at: Offset(x, y),
        box: const Rect.fromLTRB(-42, -28, 42, 26),
        motion: SpriteMotion.glide,
        phase: phase,
        scale: scale,
      );

  static OverviewScene _nationalOverview({required bool dark}) {
    final name = '$_dir/national_${dark ? 'dark_' : ''}';
    return OverviewScene(
      picture: '${name}overview.webp',
      behind: [
        SeasonSprite(
          '${name}drum.webp',
          at: const Offset(250, 136),
          box: const Rect.fromLTRB(-56, -56, 56, 56),
          motion: SpriteMotion.spin,
        ),
      ],
      hills: '${name}hills.webp',
      sprites: [
        _flag(164, 153.8, 7, .3),
        _flag(196, 151.9, 8, .8),
        _flag(228, 152.8, 7.5, 1.1),
        _flag(48.6, 107.7, 18.5, .4),
        _flag(341, 131, 17, .5),
        _bird(150, 116, .444, 0),
        _bird(176, 110, .333, 3),
      ],
      pieces: const [
        SeasonPiece(Offset(214, 124), 1, _gold, 12, PieceShape.ember),
        SeasonPiece(Offset(262, 60), 1, _gold, 15.2, PieceShape.ember),
        SeasonPiece(Offset(284, 120), 1, _gold, 16.8, PieceShape.ember),
        SeasonPiece(Offset(330, 112), 1, _gold, 13.6, PieceShape.ember),
        SeasonPiece(Offset(362, 40), 1, _gold, 15.2, PieceShape.ember),
        SeasonPiece(Offset(306, 34), 1, _gold, 12, PieceShape.ember),
        SeasonPiece(Offset(250, 96), 1, _gold, 13.6, PieceShape.ember),
        SeasonPiece(Offset(178, 130), 1, _gold, 16.8, PieceShape.ember),
        SeasonPiece(Offset(140, 122), 1, _gold, 12, PieceShape.ember),
      ],
      card: '${name}card.webp',
      wash: _gold.withValues(alpha: dark ? .18 : .3),
    );
  }

  static LoadingScene _nationalLoading({required bool dark}) {
    final name = '$_dir/national_${dark ? 'dark_' : ''}';
    return LoadingScene(
      picture: '${name}loading.webp',
      night: dark,
      wave: dark
          ? (FreevaPrimitive.violet700, FreevaPrimitive.red300)
          : (FreevaPrimitive.orange300, FreevaPrimitive.red500),
      sky: dark
          ? _sky(
              const [
                FreevaPrimitive.seasonSkyNationalDark1,
                FreevaPrimitive.seasonSkyNationalDark2,
                FreevaPrimitive.seasonSkyNationalDark3,
              ],
              const [0, .4, .68],
            )
          : _sky(
              const [
                FreevaPrimitive.ink25,
                FreevaPrimitive.seasonSkyNational1,
                FreevaPrimitive.seasonSkyNational2,
                FreevaPrimitive.seasonSkyNational3,
              ],
              const [0, .34, .62, .78],
            ),
      ground: [
        _flag(275, 364.8, 7, .4),
        _flag(229, 370.1, 9.5, .8),
        _flag(299, 383.5, 13, .2),
        _flag(212, 396.1, 18.5, .6),
        _flag(57.1, 341.4, 37, .5),
      ],
      top: dark ? '${name}top.webp' : null,
      sprites: [
        SeasonSprite(
          '${name}bamboo.webp',
          at: const Offset(390, 0),
          box: const Rect.fromLTRB(-162, -14, 14, 142),
        ),
        _bird(92, 96, 1, 0),
        _bird(156, 66, .74, 3),
        _bird(52, 136, .54, 6),
      ],
      clear: 78,
    );
  }

  static final _national = SeasonScene(
    overview: _nationalOverview(dark: false),
    overviewDark: _nationalOverview(dark: true),
    loading: _nationalLoading(dark: false),
    loadingDark: _nationalLoading(dark: true),
  );

  // --- Trung thu

  static const _tinyStar = '$_dir/mid_autumn_star_tiny.webp';
  static const _tinyStarBox = Rect.fromLTRB(-24, -14, 24, 34);

  static OverviewScene _midAutumnOverview({required bool dark}) =>
      OverviewScene(
        picture: '$_dir/mid_autumn_${dark ? 'dark_' : ''}overview.webp',
        sprites: const [
          SeasonSprite(
            _tinyStar,
            at: Offset(312, 128),
            box: _tinyStarBox,
            phase: .4,
          ),
          SeasonSprite(
            _tinyStar,
            at: Offset(372, 154),
            box: _tinyStarBox,
            phase: 2,
            scale: .652,
          ),
        ],
        pieces: const [
          SeasonPiece(
            Offset(250, 112),
            .95,
            FreevaPrimitive.orange500,
            20,
            PieceShape.lantern,
          ),
          SeasonPiece(
            Offset(384, 120),
            .75,
            FreevaPrimitive.orange500,
            24,
            PieceShape.lantern,
          ),
          SeasonPiece(
            Offset(216, 136),
            .6,
            FreevaPrimitive.orange500,
            27,
            PieceShape.lantern,
          ),
          SeasonPiece(Offset(26, 128), 1, _amber, 5, PieceShape.firefly),
          SeasonPiece(Offset(212, 142), 1, _amber, 7, PieceShape.firefly),
          SeasonPiece(Offset(322, 120), 1, _amber, 6, PieceShape.firefly),
          SeasonPiece(Offset(96, 136), 1, _amber, 6, PieceShape.firefly),
          SeasonPiece(Offset(268, 134), 1, _amber, 5, PieceShape.firefly),
          SeasonPiece(Offset(356, 144), 1, _amber, 7, PieceShape.firefly),
        ],
        wash: dark ? null : _amber.withValues(alpha: .34),
      );

  static final _midAutumnLoading = LoadingScene(
    picture: '$_dir/mid_autumn_loading.webp',
    night: true,
    wave: (FreevaPrimitive.violet700, _amber),
    sky: _sky(
      const [
        FreevaPrimitive.seasonSkyMidAutumn1,
        FreevaPrimitive.seasonSkyMidAutumn2,
        FreevaPrimitive.seasonSkyMidAutumn3,
      ],
      const [0, .38, .62],
    ),
    top: '$_dir/mid_autumn_top.webp',
    sprites: const [
      SeasonSprite(
        '$_dir/mid_autumn_star_large.webp',
        at: Offset(346, -4),
        box: Rect.fromLTRB(-54, 0, 54, 124),
        phase: .4,
      ),
      SeasonSprite(
        '$_dir/mid_autumn_star_small.webp',
        at: Offset(286, -4),
        box: Rect.fromLTRB(-33, 0, 33, 72),
        phase: 1.9,
      ),
    ],
    clear: 104,
  );

  static final _midAutumn = SeasonScene(
    overview: _midAutumnOverview(dark: false),
    overviewDark: _midAutumnOverview(dark: true),
    loading: _midAutumnLoading,
    loadingDark: _midAutumnLoading,
  );

  // --- Giáng sinh

  static SeasonPiece _flake(
    double x,
    double y,
    double radius,
    double seconds,
    Color color,
  ) => SeasonPiece(Offset(x, y), radius, color, seconds, PieceShape.snow);

  static OverviewScene _christmasOverview({required bool dark}) {
    final name = '$_dir/christmas_${dark ? 'dark_' : ''}';
    final snow = dark ? FreevaPrimitive.blue100 : FreevaPrimitive.white;
    return OverviewScene(
      picture: '${name}overview.webp',
      pieces: [
        _flake(258, 61, 2.4, 12.4, snow),
        _flake(342, 30, 2.5, 15.2, snow),
        _flake(369, 97, 2.4, 11, snow),
        _flake(159, 145, 1.8, 13.8, snow),
        _flake(286, 110, 2, 16.6, snow),
        _flake(44, 49, 2.6, 12.4, snow),
        _flake(275, 23, 1.6, 15.2, snow),
        _flake(390, 41, 2.3, 13.8, snow),
        _flake(75, 135, 1.4, 11, snow),
        _flake(91, 13, 1.7, 16.6, snow),
        _flake(227, 31, 1.3, 12.4, snow),
        _flake(344, 53, 1.8, 13.8, snow),
        _flake(38, 114, 2.4, 15.2, snow),
        _flake(194, 116, 2.4, 11, snow),
        _flake(369, 137, 2.1, 12.4, snow),
        _flake(314, 146, 1.5, 16.6, snow),
      ],
      card: '${name}card.webp',
    );
  }

  static LoadingScene _christmasLoading({required bool dark}) {
    final name = '$_dir/christmas_${dark ? 'dark_' : ''}';
    final snow = dark ? FreevaPrimitive.blue100 : FreevaPrimitive.blue200;
    return LoadingScene(
      picture: '${name}loading.webp',
      night: dark,
      wave: dark
          ? (FreevaPrimitive.blue800, FreevaPrimitive.green300)
          : (FreevaPrimitive.blue200, FreevaPrimitive.green700),
      sky: dark
          ? _sky(
              const [
                FreevaPrimitive.seasonSkyChristmasDark1,
                FreevaPrimitive.seasonSkyChristmasDark2,
                FreevaPrimitive.seasonSkyChristmasDark3,
              ],
              const [0, .45, .75],
            )
          : _sky(
              const [
                FreevaPrimitive.ink25,
                FreevaPrimitive.seasonSkyChristmas1,
                FreevaPrimitive.seasonSkyChristmas2,
              ],
              const [0, .45, 1],
            ),
      top: '${name}top.webp',
      topWidth: dark ? designWidth : 210,
      sprites: const [
        SeasonSprite(
          '$_dir/christmas_red.webp',
          at: Offset(338, 52),
          box: Rect.fromLTRB(-14, -2, 14, 43),
          phase: .5,
        ),
        SeasonSprite(
          '$_dir/christmas_gold.webp',
          at: Offset(286, 50),
          box: Rect.fromLTRB(-11, -2, 11, 46),
          phase: 1.6,
        ),
        SeasonSprite(
          '$_dir/christmas_blue.webp',
          at: Offset(374, 92),
          box: Rect.fromLTRB(-10, -2, 10, 37),
          phase: 2.4,
        ),
        SeasonSprite(
          '$_dir/christmas_red_small.webp',
          at: Offset(240, 46),
          box: Rect.fromLTRB(-9, -2, 9, 27),
          phase: 1,
        ),
      ],
      pieces: [
        _flake(92, 136, 2.1, 16, snow),
        _flake(350, 260, 3, 19, snow),
        _flake(198, 366, 2.5, 17, snow),
        _flake(121, 524, 2.8, 20, snow),
        _flake(272, 723, 3.3, 15, snow),
        _flake(34, 508, 2.7, 18, snow),
        _flake(185, 126, 3.3, 21, snow),
        _flake(362, 673, 3, 16, snow),
        _flake(157, 739, 3, 19, snow),
        _flake(109, 456, 2.2, 17, snow),
        _flake(76, 365, 1.6, 15, snow),
        _flake(139, 613, 1.9, 20, snow),
        _flake(39, 106, 1.7, 18, snow),
        _flake(12, 274, 3.3, 21, snow),
        _flake(368, 519, 3, 16, snow),
        _flake(119, 661, 1.3, 19, snow),
        _flake(16, 423, 1.7, 17, snow),
        _flake(206, 633, 2.1, 15, snow),
        _flake(236, 410, 1.6, 20, snow),
        _flake(347, 390, 2.3, 18, snow),
      ],
    );
  }

  static final _christmas = SeasonScene(
    overview: _christmasOverview(dark: false),
    overviewDark: _christmasOverview(dark: true),
    loading: _christmasLoading(dark: false),
    loadingDark: _christmasLoading(dark: true),
  );
}
