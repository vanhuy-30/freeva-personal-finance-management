import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/core/widgets/freeva_loading_screen.dart';
import 'package:mobile/core/widgets/loading_scene_painter.dart';
import 'package:mobile/core/widgets/skeleton.dart';

import 'widget_test_app.dart';

// Golden: macOS only. Update:
// flutter test --update-goldens test/core/widgets/freeva_loading_screen_test.dart
void main() {
  Future<void> pump(
    WidgetTester tester, {
    Size size = const Size(390, 844),
    bool still = true,
    double scale = 1,
    Locale locale = const Locale('vi'),
    bool dark = false,
    Widget home = const Scaffold(body: FreevaLoadingScreen()),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: dark ? AppTheme.dark : AppTheme.light,
        locale: locale,
        localizationsDelegates: S.localizationsDelegates,
        supportedLocales: S.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            disableAnimations: still,
            textScaler: TextScaler.linear(scale),
          ),
          child: child!,
        ),
        home: home,
      ),
    );
  }

  testWidgets('shows the logo, the line and the status', (tester) async {
    await pump(tester);
    expect(find.text('Hành trình tự do tài chính của bạn.'), findsOneWidget);
    expect(find.text('Đang tải dữ liệu'), findsOneWidget);
    expect(find.bySemanticsLabel('Freeva'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('dark theme shows the night scene and light logo', (
    tester,
  ) async {
    await pump(tester, dark: true);
    final logo = tester.widget<Image>(find.byType(Image));
    expect(
      (logo.image as AssetImage).assetName,
      'assets/brand/freeva-logo-lockup-dark.png',
    );
    final scene = tester
        .widgetList<CustomPaint>(find.byType(CustomPaint))
        .map((w) => w.painter)
        .whereType<LoadingScenePainter>()
        .single;
    expect(scene.dark, isTrue);
  });

  testWidgets('animates, then stops cleanly when it goes away', (tester) async {
    await pump(tester, still: false, locale: const Locale('en'));
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 250));
    }
    expect(find.text('Loading your data'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('fits a small phone with large text', (tester) async {
    await pump(tester, size: const Size(320, 568), scale: 1.3);
    expect(tester.takeException(), isNull);
    // The text stays clear of the birds (scene y 140).
    final text = tester.getBottomLeft(find.text('Đang tải dữ liệu'));
    final scene = tester.getTopLeft(
      find
          .descendant(
            of: find.byType(FreevaLoadingScreen),
            matching: find.byType(CustomPaint),
          )
          .first,
    );
    expect(text.dy, lessThanOrEqualTo(scene.dy + 140 * 320 / 390));
  });

  testWidgets('form and text skeletons lay out', (tester) async {
    await pump(tester, home: const Scaffold(body: SkeletonForm()));
    expect(find.byType(SkeletonBox), findsNWidgets(8));
    await pump(tester, home: const Scaffold(body: SkeletonText()));
    expect(tester.takeException(), isNull);
  });

  for (final (name, size, dark) in [
    ('loading_screen', const Size(390, 844), false),
    ('loading_screen_small', const Size(375, 667), false),
    ('loading_screen_dark', const Size(390, 844), true),
    ('loading_screen_dark_small', const Size(375, 667), true),
  ]) {
    testWidgets('golden: $name', skip: !Platform.isMacOS, (tester) async {
      await loadTestFonts();
      await pump(tester, size: size, dark: dark);
      // The logo is an image: let it decode before the shot.
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 300)),
      );
      await tester.pump();
      await expectLater(
        find.byType(FreevaLoadingScreen),
        matchesGoldenFile('goldens/$name.png'),
      );
    });
  }
}
