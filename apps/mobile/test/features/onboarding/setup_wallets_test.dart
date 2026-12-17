import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/di/injection.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/features/auth/data/auth_repository_impl.dart';
import 'package:mobile/features/auth/domain/auth_use_cases.dart';
import 'package:mobile/features/onboarding/presentation/pages/import_offer_page.dart';
import 'package:mobile/features/onboarding/presentation/pages/setup_wallets_page.dart';
import 'package:mobile/features/settings/data/settings_repository_impl.dart';
import 'package:mobile/features/settings/domain/settings_use_cases.dart';
import 'package:mobile/features/settings/presentation/viewmodels/settings_view_model.dart';
import 'package:mobile/features/wallets/domain/wallet.dart';

import '../../core/widgets/widget_test_app.dart' show loadTestFonts;
import '../../support/server_config_fixture.dart';
import '../auth/fakes.dart';
import '../home/fixtures.dart' show wallet;
import '../settings/fakes.dart';
import '../wallets/d1_stub.dart';

// Goldens are macOS only (see core_widgets_golden_test.dart).
// Update: flutter test --update-goldens test/features/onboarding/setup_wallets_test.dart
void main() {
  setUpAll(loadTestFonts);
  setUp(registerTestServerConfig);
  tearDown(() => getIt.reset());

  DefaultSettingsViewModel settings() => DefaultSettingsViewModel(
    DefaultSettingsUseCases(SettingsRepositoryImpl(MemoryPreferences())),
    DefaultAuthUseCases(
      AuthRepositoryImpl(
        FakeApi(),
        MemoryVault(),
        FakeBiometrics(),
        testServerConfigModel(),
      ),
      testServerConfigModel(),
    ),
    RecordingAnalytics(),
  );

  /// Board ObWalletsFilled.
  List<Wallet> three() => [
    wallet('cash', 'Ví tiền mặt', type: WalletType.cash, balance: 2500000),
    wallet('vcb', 'Vietcombank', balance: 33800000),
    wallet('momo', 'MoMo', type: WalletType.ewallet, balance: 2150000),
  ];

  Widget app(
    StubWalletViewModel wallets,
    SettingsViewModel prefs, {
    bool dark = false,
  }) => MaterialApp.router(
    debugShowCheckedModeBanner: false,
    theme: dark ? AppTheme.dark : AppTheme.light,
    locale: const Locale('vi'),
    localizationsDelegates: S.localizationsDelegates,
    supportedLocales: S.supportedLocales,
    routerConfig: GoRouter(
      initialLocation: '/setup/wallets',
      routes: [
        GoRoute(path: '/home', builder: (_, _) => const Text('home')),
        GoRoute(path: '/me/import', builder: (_, _) => const Text('import')),
        GoRoute(
          path: '/setup/wallets',
          builder: (_, _) =>
              SetupWalletsPage(wallets: wallets, settings: prefs),
        ),
        GoRoute(
          path: '/setup/import',
          builder: (_, _) => ImportOfferPage(settings: prefs, maxRows: 2000),
        ),
      ],
    ),
  );

  Future<void> pump(WidgetTester tester, Widget app) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(app);
    await tester.pumpAndSettle();
  }

  Future<void> shot(String name) => expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/$name.png'),
  );

  testWidgets('no wallet yet: "Xong" waits for one', (tester) async {
    await pump(tester, app(StubWalletViewModel(wallets: []), settings()));
    expect(find.text('Thiết lập ví và tài khoản'), findsOneWidget);
    expect(find.text('CHỌN LOẠI VÍ'), findsOneWidget);
    expect(find.text('Thêm ít nhất một ví để tiếp tục.'), findsOneWidget);
    await tester.tap(find.text('Xong'));
    await tester.pumpAndSettle();
    expect(find.text('Thiết lập ví và tài khoản'), findsOneWidget);
  });

  testWidgets('first "Xong" offers the import once, then goes home', (
    tester,
  ) async {
    final prefs = settings();
    await pump(tester, app(StubWalletViewModel(wallets: three()), prefs));
    expect(find.text('Tổng 3 ví'), findsOneWidget);
    expect(find.text('THÊM VÍ KHÁC'), findsOneWidget);
    await tester.tap(find.text('Xong'));
    await tester.pumpAndSettle();
    expect(find.text('Nhập dữ liệu'), findsOneWidget);
    expect(find.text('File CSV, tối đa 2.000 dòng mỗi lần'), findsOneWidget);
    expect(prefs.importOffered, isTrue);
    await tester.tap(find.text('Bỏ qua'));
    await tester.pumpAndSettle();
    expect(find.text('home'), findsOneWidget);

    await pump(tester, app(StubWalletViewModel(wallets: three()), prefs));
    await tester.tap(find.text('Xong'));
    await tester.pumpAndSettle();
    expect(find.text('home'), findsOneWidget);
  });

  testWidgets('"Nhập dữ liệu" opens the import flow', (tester) async {
    await pump(tester, app(StubWalletViewModel(wallets: three()), settings()));
    await tester.tap(find.text('Xong'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Nhập dữ liệu'));
    await tester.pumpAndSettle();
    expect(find.text('import'), findsOneWidget);
  });

  group('goldens', skip: !Platform.isMacOS, () {
    testWidgets('empty', (tester) async {
      await pump(tester, app(StubWalletViewModel(wallets: []), settings()));
      await shot('setup_wallets_empty');
    });
    testWidgets('filled', (tester) async {
      await pump(
        tester,
        app(StubWalletViewModel(wallets: three()), settings()),
      );
      await shot('setup_wallets_filled');
    });
    testWidgets('filled dark', (tester) async {
      await pump(
        tester,
        app(StubWalletViewModel(wallets: three()), settings(), dark: true),
      );
      await shot('setup_wallets_filled_dark');
    });
    testWidgets('import offer', (tester) async {
      await pump(
        tester,
        app(StubWalletViewModel(wallets: three()), settings()),
      );
      await tester.tap(find.text('Xong'));
      await tester.pumpAndSettle();
      await shot('import_offer');
    });
  });
}
