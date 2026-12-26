import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/di/injection.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/season/season.dart';
import 'package:mobile/core/season/season_art.dart';
import 'package:mobile/core/season/season_scope.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/core/widgets/freeva_loading_screen.dart';

import '../../features/home/home_test_app.dart';
import '../widgets/widget_test_app.dart' show loadTestFonts;

// Goldens: macOS only. Update:
// flutter test --update-goldens test/core/season/season_scene_test.dart
void main() {
  tearDown(() => getIt.reset());

  SeasonLook look(DecorTier tier, {bool mainDay = true}) =>
      SeasonLook(season: Season.tet, tier: tier, mainDay: mainDay);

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

  PetalPainter petals(WidgetTester tester) => tester
      .widgetList<CustomPaint>(find.byType(CustomPaint))
      .map((w) => w.painter)
      .whereType<PetalPainter>()
      .single;

  testWidgets('each level moves as much as it should', (tester) async {
    size(tester, const Size(390, 844));
    await tester.pumpWidget(loading(look(DecorTier.full)));
    expect(petals(tester).seconds, isNotNull);
    expect(petals(tester).petals, hasLength(12));

    await tester.pumpWidget(loading(look(DecorTier.light)));
    expect(petals(tester).seconds, isNotNull);
    expect(petals(tester).petals, hasLength(SeasonPetals.lightCount));

    await tester.pumpWidget(loading(look(DecorTier.still)));
    expect(petals(tester).seconds, isNull);

    await tester.pumpWidget(loading(look(DecorTier.full), reduced: true));
    expect(petals(tester).seconds, isNull);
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
        expect(petals(tester).visibilityAt(at), 0);
      }
    }
    expect(petals(tester).visibilityAt(const Offset(350, 330)), 1);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('a holiday without a drawing keeps the usual screen', (
    tester,
  ) async {
    size(tester, const Size(390, 844));
    await tester.pumpWidget(
      loading(const SeasonLook(season: Season.christmas, tier: DecorTier.full)),
    );
    expect(find.text('Hành trình tự do tài chính của bạn.'), findsOneWidget);
    expect(find.byType(SeasonImage), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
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
    final clock = petals(tester).seconds!;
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
    await tester.pumpWidget(
      SeasonScope(
        look: look(DecorTier.light, mainDay: false),
        child: await homeApp(homeState('ready'), scale: 1.3),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(loading(look(DecorTier.light)));
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  for (final dark in [false, true]) {
    final suffix = dark ? '_dark' : '';
    testWidgets('golden: tet loading$suffix', skip: !Platform.isMacOS, (
      tester,
    ) async {
      await loadTestFonts();
      size(tester, const Size(390, 844));
      await tester.pumpWidget(loading(look(DecorTier.still), dark: dark));
      await decode(tester);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/tet_loading$suffix.png'),
      );
    });

    testWidgets('golden: tet overview$suffix', skip: !Platform.isMacOS, (
      tester,
    ) async {
      await loadTestFonts();
      size(tester, const Size(390, 700), top: 40);
      await tester.pumpWidget(
        SeasonScope(
          look: look(DecorTier.still),
          child: await homeApp(homeState('ready'), dark: dark),
        ),
      );
      await decode(tester);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/tet_overview$suffix.png'),
      );
    });
  }
}
