import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/di/injection.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/season/season.dart';
import 'package:mobile/core/season/season_art.dart';
import 'package:mobile/core/season/season_scenes.dart';
import 'package:mobile/core/season/season_scope.dart';
import 'package:mobile/core/season/season_text.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/core/theme/tokens.g.dart';
import 'package:mobile/core/widgets/freeva_loading_screen.dart';

import '../../features/home/home_test_app.dart';
import '../widgets/widget_test_app.dart' show loadTestFonts;

// Goldens: macOS only. Update:
// flutter test --update-goldens test/core/season/season_scene_test.dart
void main() {
  tearDown(() => getIt.reset());

  SeasonLook look(
    DecorTier tier, {
    bool mainDay = true,
    Season season = Season.tet,
  }) => SeasonLook(season: season, tier: tier, year: 2027, mainDay: mainDay);

  void size(WidgetTester tester, Size size, {double top = 0}) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.view.viewPadding = FakeViewPadding(top: top);
    tester.view.padding = FakeViewPadding(top: top);
    addTearDown(tester.view.reset);
  }

  Future<void> decode(WidgetTester tester) async {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 400)),
    );
    await tester.pump();
  }

  Widget loading(SeasonLook? look, {bool dark = false, bool reduced = false}) =>
      SeasonScope(
        look: look,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: dark ? AppTheme.dark : AppTheme.light,
          locale: const Locale('vi'),
          localizationsDelegates: S.localizationsDelegates,
          supportedLocales: S.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: reduced),
            child: child!,
          ),
          home: const Scaffold(body: FreevaLoadingScreen()),
        ),
      );

  PiecePainter pieces(WidgetTester tester) => tester
      .widgetList<CustomPaint>(find.byType(CustomPaint))
      .map((w) => w.painter)
      .whereType<PiecePainter>()
      .single;

  testWidgets('each level moves as much as it should', (tester) async {
    size(tester, const Size(390, 844));
    await tester.pumpWidget(loading(look(DecorTier.full)));
    expect(pieces(tester).seconds, isNotNull);
    expect(pieces(tester).pieces, hasLength(12));

    await tester.pumpWidget(loading(look(DecorTier.light)));
    expect(pieces(tester).seconds, isNotNull);
    expect(pieces(tester).pieces, hasLength(SeasonPieces.lightCount));

    await tester.pumpWidget(loading(look(DecorTier.still)));
    expect(pieces(tester).seconds, isNull);

    await tester.pumpWidget(loading(look(DecorTier.full), reduced: true));
    expect(pieces(tester).seconds, isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    expect(tester.takeException(), isNull);
  });

  testWidgets('petals never fall behind the words', skip: !Platform.isMacOS, (
    tester,
  ) async {
    await loadTestFonts();
    size(tester, const Size(390, 844));
    await tester.pumpWidget(loading(look(DecorTier.full)));
    final rows = [
      tester.getRect(find.text('Năm mới, hành trình mới.')),
      tester.getRect(find.text('Đang tải dữ liệu')),
    ];
    for (final row in rows) {
      for (final at in [row.centerLeft, row.center, row.centerRight]) {
        expect(pieces(tester).visibilityAt(at), 0);
      }
    }
    expect(pieces(tester).visibilityAt(const Offset(350, 330)), 1);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('every picture of every holiday is in the app', (tester) async {
    final assets = <String>{};
    for (final season in Season.values) {
      final scene = SeasonScene.of(season);
      for (final o in [scene.overview, scene.overviewDark]) {
        assets.addAll([o.picture, o.hills, o.card].nonNulls);
        assets.addAll([...o.behind, ...o.sprites].map((s) => s.asset));
      }
      for (final l in [scene.loading, scene.loadingDark]) {
        assets.addAll([l.picture, l.top].nonNulls);
        assets.addAll([...l.ground, ...l.sprites].map((s) => s.asset));
      }
    }
    final files = Directory('assets/season')
        .listSync()
        .map((f) => f.path)
        .toSet();
    expect(assets, files);
  });

  testWidgets('every holiday moves without errors and greets by name', (
    tester,
  ) async {
    size(tester, const Size(390, 844), top: 47);
    const greetings = {
      Season.newYear: ('Chào năm 2027', '01 tháng 1', 'Chào năm 2027.'),
      Season.reunification: (
        'Tự hào Việt Nam',
        'Ngày Thống nhất 30/4',
        'Tự hào Việt Nam.',
      ),
      Season.national: (
        'Tự hào Việt Nam',
        'Quốc khánh 2/9',
        'Tự hào Việt Nam.',
      ),
      Season.midAutumn: (
        'Trung thu ấm áp',
        'Rằm tháng Tám',
        'Trăng tròn, ước mơ đầy.',
      ),
      Season.christmas: (
        'Giáng sinh an lành',
        '25 tháng 12',
        'Một mùa đông ấm áp.',
      ),
    };
    for (final MapEntry(key: season, value: (title, day, line))
        in greetings.entries) {
      final wear = look(DecorTier.full, season: season);
      await tester.pumpWidget(loading(wear));
      expect(find.text(line), findsOneWidget);
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(seconds: 1));
      }
      await getIt.reset();
      await tester.pumpWidget(
        SeasonScope(look: wear, child: await homeApp(homeState('ready'))),
      );
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(seconds: 1));
      }
      expect(find.text(title), findsOneWidget);
      expect(find.text('Chào Minh · $day'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });

  testWidgets('a night sky turns the words light in the light theme too', (
    tester,
  ) async {
    size(tester, const Size(390, 844));
    for (final (season, color) in [
      (Season.newYear, FreevaPrimitive.ink50),
      (Season.midAutumn, FreevaPrimitive.ink50),
      (Season.christmas, FreevaPrimitive.ink900),
    ]) {
      final wear = look(DecorTier.still, season: season);
      await tester.pumpWidget(loading(wear));
      final line = seasonLoadingLine(
        await S.delegate.load(const Locale('vi')),
        wear,
      );
      expect(tester.widget<Text>(find.text(line)).style?.color, color);
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });

  testWidgets('Overview greets, stops when scrolled away, hides on demand', (
    tester,
  ) async {
    size(tester, const Size(390, 700), top: 47);
    final app = await homeApp(homeState('ready'));
    await tester.pumpWidget(
      SeasonScope(look: look(DecorTier.full), child: app),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Năm mới an khang'), findsOneWidget);
    expect(find.text('Chào Minh · Mùng 1 Tết'), findsOneWidget);
    final clock = pieces(tester).seconds!;
    final before = clock.value;
    await tester.pump(const Duration(seconds: 1));
    expect(clock.value, greaterThan(before));

    await tester.drag(find.byType(ListView), const Offset(0, -260));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    final stopped = clock.value;
    await tester.pump(const Duration(seconds: 1));
    expect(clock.value, stopped);

    await tester.pumpWidget(SeasonScope(look: null, child: app));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Năm mới an khang'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('small phone with large text', (tester) async {
    size(tester, const Size(320, 568), top: 20);
    for (final season in Season.values) {
      final wear = look(DecorTier.light, mainDay: false, season: season);
      await getIt.reset();
      await tester.pumpWidget(
        SeasonScope(
          look: wear,
          child: await homeApp(homeState('ready'), scale: 1.3),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(loading(wear));
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    }
  });

  const drawn = {
    'tet': Season.tet,
    'new_year': Season.newYear,
    'national': Season.national,
    'mid_autumn': Season.midAutumn,
    'christmas': Season.christmas,
  };
  for (final MapEntry(key: name, value: season) in drawn.entries) {
    for (final dark in [false, true]) {
      final suffix = dark ? '_dark' : '';
      testWidgets('golden: $name loading$suffix', skip: !Platform.isMacOS, (
        tester,
      ) async {
        await loadTestFonts();
        size(tester, const Size(390, 844));
        await tester.pumpWidget(
          loading(look(DecorTier.still, season: season), dark: dark),
        );
        await decode(tester);
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/${name}_loading$suffix.png'),
        );
      });

      testWidgets('golden: $name overview$suffix', skip: !Platform.isMacOS, (
        tester,
      ) async {
        await loadTestFonts();
        size(tester, const Size(390, 700), top: 40);
        await tester.pumpWidget(
          SeasonScope(
            look: look(DecorTier.still, season: season),
            child: await homeApp(homeState('ready'), dark: dark),
          ),
        );
        await decode(tester);
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/${name}_overview$suffix.png'),
        );
      });
    }
  }
}
