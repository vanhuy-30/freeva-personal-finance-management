import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/di/injection.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/core/widgets/freeva_switch.dart';
import 'package:mobile/features/consent/domain/consent_state.dart';
import 'package:mobile/features/consent/presentation/pages/consent_page.dart';
import 'package:mobile/features/consent/presentation/pages/paused_page.dart';
import 'package:mobile/features/consent/presentation/pages/privacy_page.dart';
import 'package:mobile/features/consent/presentation/viewmodels/consent_view_model.dart';

import '../../core/widgets/widget_test_app.dart' show loadTestFonts;
import 'consent_fakes.dart';

// Boards V · 1-6 (390×844). macOS only.
// Update: flutter test --update-goldens test/features/consent/consent_golden_test.dart
void main() {
  // Before every test, not once: loading a font clears the engine's text layout
  // cache. The cache ignores leadingDistribution, so "Đăng xuất" on a button
  // in one test would shift the same words on the page of the next one.
  setUp(loadTestFonts);
  tearDown(() => getIt.reset());

  Future<void> shot(
    WidgetTester t,
    String name,
    Widget home,
    StubConsentViewModel model, {
    bool dark = false,
    Future<void> Function()? then,
  }) async {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    getIt.registerSingleton<ConsentViewModel>(model);
    await t.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: dark ? AppTheme.dark : AppTheme.light,
        locale: const Locale('vi'),
        localizationsDelegates: S.localizationsDelegates,
        supportedLocales: S.supportedLocales,
        home: home,
      ),
    );
    await t.pump(const Duration(milliseconds: 400));
    if (then != null) await then();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/$name.png'),
    );
  }

  StubConsentViewModel active({bool smart = true}) => StubConsentViewModel(
    ConsentStage.active,
    stateOf(ConsentStatus.active, autoSuggest: smart),
  );

  testWidgets('V.1 first consent', skip: !Platform.isMacOS, (t) async {
    await shot(
      t,
      'v1_consent_first',
      const ConsentPage(),
      StubConsentViewModel(ConsentStage.required),
    );
  });
  testWidgets('V.1 first consent dark', skip: !Platform.isMacOS, (t) async {
    await shot(
      t,
      'v1_consent_first_dark',
      const ConsentPage(),
      StubConsentViewModel(ConsentStage.required),
      dark: true,
    );
  });
  testWidgets('V.2 declined sheet', skip: !Platform.isMacOS, (t) async {
    await shot(
      t,
      'v2_consent_decline',
      const ConsentPage(),
      StubConsentViewModel(ConsentStage.required),
      then: () async {
        await t.tap(find.text('Không đồng ý'));
        await t.pumpAndSettle();
      },
    );
  });
  testWidgets('V.3 privacy', skip: !Platform.isMacOS, (t) async {
    await shot(t, 'v3_privacy', const PrivacyPage(), active());
  });
  testWidgets('V.3 privacy dark', skip: !Platform.isMacOS, (t) async {
    await shot(t, 'v3_privacy_dark', const PrivacyPage(), active(), dark: true);
  });
  testWidgets(
    'V.4 privacy, smart suggestions just off',
    skip: !Platform.isMacOS,
    (t) async {
      await shot(
        t,
        'v4_privacy_off',
        const PrivacyPage(),
        active(),
        then: () async {
          await t.tap(find.byType(FreevaSwitch).first);
          await t.pump();
          await t.pump(const Duration(milliseconds: 500));
        },
      );
    },
  );
  testWidgets('V.5 stop allowing sheet', skip: !Platform.isMacOS, (t) async {
    await shot(
      t,
      'v5_consent_withdraw',
      const PrivacyPage(),
      active(),
      then: () async {
        await t.tap(find.text('Ngừng cho phép xử lý dữ liệu'));
        await t.pumpAndSettle();
      },
    );
  });
  testWidgets('V.6 paused', skip: !Platform.isMacOS, (t) async {
    await shot(
      t,
      'v6_consent_paused',
      PausedPage(onAllowAgain: () {}),
      StubConsentViewModel(ConsentStage.paused),
    );
  });
}
