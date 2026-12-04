import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/di/injection.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/features/auth/data/auth_repository_impl.dart';
import 'package:mobile/features/auth/domain/auth_use_cases.dart';
import 'package:mobile/features/auth/presentation/pages/auth_page.dart';
import 'package:mobile/features/auth/presentation/viewmodels/auth_view_model.dart';

import '../../core/widgets/widget_test_app.dart' show loadTestFonts;
import '../../support/server_config_fixture.dart';
import 'fakes.dart';
import 'setup_deps.dart';

// Goldens are macOS only. Update: flutter test --update-goldens test/features/auth/reset_expired_page_test.dart
void main() {
  setUpAll(loadTestFonts);
  late DefaultAuthViewModel model;
  late SetupDeps deps;
  setUp(() async {
    await getIt.reset();
    registerTestServerConfig();
    deps = await registerSetupDeps();
    model = DefaultAuthViewModel(
      DefaultAuthUseCases(
        AuthRepositoryImpl(
          FakeApi(),
          MemoryVault(),
          FakeBiometrics(),
          testServerConfigModel(),
        ),
        testServerConfigModel(),
      ),
    );
  });
  tearDown(() async {
    deps.settings.dispose();
    model.dispose();
    await getIt.reset();
    registerTestServerConfig();
  });

  Widget app({double scale = 1, bool dark = false, String locale = 'vi'}) =>
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: dark ? AppTheme.dark : AppTheme.light,
        locale: Locale(locale),
        localizationsDelegates: S.localizationsDelegates,
        supportedLocales: S.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: ListenableBuilder(
          listenable: model,
          builder: (_, __) => AuthPage(model: model),
        ),
      );

  Future<void> open(WidgetTester tester, {Widget? widget}) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    model.goTo(AuthStep.resetExpired);
    await tester.pumpWidget(widget ?? app());
    await tester.pumpAndSettle();
  }

  testWidgets('says the link expired and offers a new one', (tester) async {
    await open(tester);
    expect(find.text('Link đã hết hạn'), findsOneWidget);
    expect(
      find.text(
        'Link đặt lại mật khẩu chỉ dùng được một lần trong 30 phút. Hãy yêu cầu link mới.',
      ),
      findsOneWidget,
    );
    // No password form on this screen.
    expect(find.byType(TextField), findsNothing);
    expect(find.text('Yêu cầu link mới'), findsOneWidget);
    expect(find.text('Về đăng nhập'), findsOneWidget);
  });

  testWidgets('"Yêu cầu link mới" goes to Quên mật khẩu', (tester) async {
    await open(tester);
    await tester.tap(find.text('Yêu cầu link mới'));
    await tester.pumpAndSettle();
    expect(model.step, AuthStep.forgot);
    expect(find.text('Link đã hết hạn'), findsNothing);
  });

  testWidgets('close and "Về đăng nhập" go back to sign-in', (tester) async {
    await open(tester);
    await tester.tap(find.text('Về đăng nhập'));
    await tester.pumpAndSettle();
    expect(model.step, AuthStep.login);
    model.goTo(AuthStep.resetExpired);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Đóng'));
    await tester.pumpAndSettle();
    expect(model.step, AuthStep.login);
  });

  testWidgets('fits a small screen at large text, both themes and languages', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    model.goTo(AuthStep.resetExpired);
    for (final dark in [false, true]) {
      for (final locale in ['vi', 'en']) {
        await tester.pumpWidget(app(scale: 1.3, dark: dark, locale: locale));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$dark $locale');
        expect(
          find.text(locale == 'vi' ? 'Link đã hết hạn' : 'Link expired'),
          findsOneWidget,
        );
      }
    }
  });

  testWidgets('golden', skip: !Platform.isMacOS, (tester) async {
    await open(tester);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/reset_expired.png'),
    );
  });

  testWidgets('golden dark 1.3x', skip: !Platform.isMacOS, (tester) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    model.goTo(AuthStep.resetExpired);
    await tester.pumpWidget(app(scale: 1.3, dark: true));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/reset_expired_dark.png'),
    );
  });
}
