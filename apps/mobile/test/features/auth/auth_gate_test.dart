import 'dart:async';

import 'package:flutter/material.dart';

import '../../support/server_config_fixture.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/di/injection.dart';
import 'package:mobile/core/theme/lucide_icons.g.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/features/auth/data/auth_repository_impl.dart';
import 'package:mobile/features/auth/domain/auth_repository.dart';
import 'package:mobile/features/auth/domain/auth_use_cases.dart';
import 'package:mobile/features/auth/presentation/viewmodels/auth_view_model.dart';
import 'package:mobile/features/auth/presentation/pages/lock_page.dart';
import 'package:mobile/features/auth/presentation/widgets/auth_gate.dart';

import 'fakes.dart';
import 'setup_deps.dart';

void main() {
  late DefaultAuthViewModel model;
  late SetupDeps deps;
  late FakeApi authApi;
  setUp(() async {
    await getIt.reset();
    registerTestServerConfig();
    deps = await registerSetupDeps();
    model = DefaultAuthViewModel(
      DefaultAuthUseCases(
        AuthRepositoryImpl(
          authApi = FakeApi(),
          MemoryVault(),
          FakeBiometrics(),
          testServerConfigModel(),
        ),
        testServerConfigModel(),
      ),
    )..ready = true;
    getIt.registerSingleton<AuthViewModel>(model);
  });
  tearDown(() async {
    deps.settings.dispose();
    model.dispose();
    await getIt.reset();
    registerTestServerConfig();
  });
  Widget app({
    String locale = 'vi',
    double textScale = 1,
    DateTime Function()? clock,
  }) => MaterialApp(
    locale: Locale(locale),
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(textScale)),
      child: child!,
    ),
    localizationsDelegates: S.localizationsDelegates,
    supportedLocales: S.supportedLocales,
    home: AuthGate(
      clock: clock ?? DateTime.now,
      child: const Text('protected content'),
    ),
  );
  Future<void> signedInWithPin(WidgetTester tester) =>
      tester.runAsync(() async {
        await model.login('test@example.com', 'long password here');
        await model.setupPin('123456', '123456', false, 'unlock');
      });

  testWidgets(
    'background hides content immediately; a long trip needs the PIN',
    (tester) async {
      await signedInWithPin(tester);
      var now = DateTime(2026, 12, 14, 9);
      await tester.pumpWidget(app(clock: () => now));
      expect(find.text('protected content'), findsOneWidget);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump();
      expect(find.byIcon(LucideIcons.lock), findsOneWidget);
      now = now.add(appLockDelay);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(find.text('Nhập mã PIN'), findsOneWidget);
      expect(find.text('protected content'), findsNothing);
    },
  );
  testWidgets('a trip to the background keeps what the page had typed', (
    tester,
  ) async {
    model
      ..stage = AuthStage.unlocked
      ..hasPin = true;
    await tester.pumpWidget(
      const MaterialApp(
        localizationsDelegates: S.localizationsDelegates,
        supportedLocales: S.supportedLocales,
        home: AuthGate(child: Scaffold(body: TextField())),
      ),
    );
    await tester.enterText(find.byType(TextField), 'Vàng');
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(find.text('Vàng'), findsOneWidget);
  });
  testWidgets('a short trip to the background resumes without the PIN', (
    tester,
  ) async {
    model
      ..stage = AuthStage.unlocked
      ..hasPin = true;
    var now = DateTime(2026, 12, 14, 9);
    await tester.pumpWidget(app(clock: () => now));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    expect(find.byIcon(LucideIcons.lock), findsOneWidget);
    now = now.add(appLockDelay - const Duration(seconds: 1));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(find.text('protected content'), findsOneWidget);
    expect(model.stage, AuthStage.unlocked);
  });
  testWidgets(
    'a system dialog (inactive only) neither covers the app nor locks it',
    (tester) async {
      model
        ..stage = AuthStage.unlocked
        ..hasPin = true;
      await tester.pumpWidget(app());
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump();
      expect(find.text('protected content'), findsOneWidget);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(find.text('protected content'), findsOneWidget);
      expect(model.stage, AuthStage.unlocked);
    },
  );
  testWidgets(
    'auth form works at large text size on small screen in both locales',
    (tester) async {
      tester.view.physicalSize = const Size(320, 480);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      for (final locale in ['vi', 'en']) {
        await tester.pumpWidget(app(locale: locale, textScale: 2));
        await tester.pumpAndSettle();
        expect(find.text('protected content'), findsNothing);
        expect(tester.takeException(), isNull);
      }
    },
  );
  group('MOB-P6-017 first-run setup', () {
    void phone(WidgetTester tester, {String zone = 'Asia/Ho_Chi_Minh'}) {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      mockTimeZone(zone);
      addTearDown(tester.view.reset);
      model.stage = AuthStage.setup;
    }

    Future<void> tap(WidgetTester tester, String text) async {
      await tester.tap(find.text(text));
      await tester.pumpAndSettle();
    }

    const purposes = 'Bạn muốn Freeva giúp gì cho mình?';
    const budget = 'Thiết lập loại tiền tệ và ngân sách tháng';
    const done = 'Hành trình tài chính của bạn bắt đầu từ đây!';

    testWidgets('email, purposes, monthly budget, Hoàn tất, then the app', (
      tester,
    ) async {
      phone(tester);
      await tester.pumpWidget(app());
      expect(find.text('Xác thực email'), findsOneWidget);
      expect(find.text('protected content'), findsNothing);
      await tap(tester, 'Xong');
      expect(find.text(purposes), findsOneWidget);
      expect(find.text('1/2'), findsOneWidget);
      expect(find.bySemanticsLabel('Quay lại'), findsNothing);
      await tap(tester, 'Trả nợ');
      await tap(tester, 'Tiếp tục');
      expect(find.text(budget), findsOneWidget);
      expect(find.text('2/2'), findsOneWidget);
      expect(find.text('Đồng Việt Nam'), findsOneWidget);
      // Nothing to save yet.
      await tap(tester, 'Tiếp tục');
      expect(find.text(budget), findsOneWidget);
      await tap(tester, '10 triệu');
      expect(find.text('10.000.000'), findsOneWidget);
      await tap(tester, 'Tiếp tục');
      expect(find.text(done), findsOneWidget);
      expect(deps.budgets.puts.single.limitMinor, BigInt.from(10000000));
      expect(deps.profiles.onboarding.single.toJson(), {
        'goals': ['debt'],
      });
      expect(deps.settings.onboardingCompleted, isTrue);
      await tap(tester, 'Khám phá Freeva');
      expect(model.stage, AuthStage.unlocked);
      expect(find.text('protected content'), findsOneWidget);
    });

    testWidgets('a new account opens on Tổng quan, not on the tab the last '
        'account signed out from', (tester) async {
      phone(tester);
      final router = GoRouter(
        initialLocation: '/me',
        routes: [
          StatefulShellRoute.indexedStack(
            builder: (context, state, shell) => AuthGate(child: shell),
            branches: [
              for (final path in ['/home', '/me'])
                StatefulShellBranch(
                  routes: [
                    GoRoute(path: path, builder: (_, _) => Text('root $path')),
                  ],
                ),
            ],
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        MaterialApp.router(
          locale: const Locale('vi'),
          localizationsDelegates: S.localizationsDelegates,
          supportedLocales: S.supportedLocales,
          routerConfig: router,
        ),
      );
      await tester.pumpAndSettle();
      await tap(tester, 'Xong');
      await tap(tester, 'Thiết lập sau');
      await tap(tester, 'Thiết lập sau');
      await tap(tester, 'Khám phá Freeva');
      expect(model.stage, AuthStage.unlocked);
      expect(find.text('root /home'), findsOneWidget);
      expect(find.text('root /me'), findsNothing);
    });

    testWidgets('"Thiết lập sau" on both screens saves no purpose and no '
        'budget, but keeps the currency of the place', (tester) async {
      phone(tester, zone: 'Asia/Tokyo');
      await tester.pumpWidget(app());
      await tap(tester, 'Xong');
      await tap(tester, 'Thiết lập sau');
      expect(find.text('Yên Nhật'), findsOneWidget);
      await tap(tester, 'Thiết lập sau');
      expect(find.text(done), findsOneWidget);
      expect(deps.budgets.puts, isEmpty);
      expect(deps.profiles.onboarding.single.toJson(), {'currencyCode': 'JPY'});
    });

    testWidgets('back keeps the picks, from the button and the system', (
      tester,
    ) async {
      phone(tester);
      await tester.pumpWidget(app());
      await tap(tester, 'Xong');
      await tap(tester, 'Tiết kiệm');
      await tap(tester, 'Tiếp tục');
      await tap(tester, '15 triệu');
      await tester.tap(find.bySemanticsLabel('Quay lại'));
      await tester.pumpAndSettle();
      expect(find.text(purposes), findsOneWidget);
      expect(
        tester.getSemantics(find.text('Tiết kiệm')),
        isSemantics(isChecked: true),
      );
      await tap(tester, 'Tiếp tục');
      expect(find.text('15.000.000'), findsOneWidget);
      final dynamic widgetsApp = tester.state(find.byType(WidgetsApp));
      await widgetsApp.didPopRoute();
      await tester.pumpAndSettle();
      expect(find.text(purposes), findsOneWidget);
    });

    testWidgets('another currency clears the amount and changes the quick '
        'amounts', (tester) async {
      phone(tester);
      await tester.pumpWidget(app());
      await tap(tester, 'Xong');
      await tap(tester, 'Tiếp tục');
      await tap(tester, '10 triệu');
      await tap(tester, 'Đồng Việt Nam');
      await tap(tester, 'Đô la Mỹ');
      expect(find.text('10.000.000'), findsNothing);
      expect(find.text('10 triệu'), findsNothing);
      await tap(tester, '2.000');
      await tap(tester, 'Tiếp tục');
      expect(deps.budgets.puts.single.limitMinor, BigInt.from(200000));
      expect(deps.profiles.onboarding.single.currencyCode, 'USD');
    });

    testWidgets('a budget that cannot be saved stays on the screen with the '
        'amount', (tester) async {
      phone(tester);
      await tester.pumpWidget(app());
      await tap(tester, 'Xong');
      await tap(tester, 'Tiếp tục');
      await tester.enterText(find.byType(TextField), '7000000');
      await tester.pumpAndSettle();
      deps.budgets.failPut = true;
      await tester.tap(find.text('Tiếp tục'));
      await tester.pump();
      await tester.pump();
      expect(find.text('Chưa lưu được. Thử lại nhé.'), findsOneWidget);
      expect(find.text('7.000.000'), findsOneWidget);
      expect(find.text(budget), findsOneWidget);
      deps.budgets.failPut = false;
      await tester.pumpAndSettle(const Duration(seconds: 5));
      await tap(tester, 'Tiếp tục');
      expect(find.text(done), findsOneWidget);
    });
  });
  testWidgets('without a PIN, a long trip asks for the password', (
    tester,
  ) async {
    await model.login('test@example.com', 'long password here');
    var now = DateTime(2026, 12, 14, 9);
    await tester.pumpWidget(app(clock: () => now));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    now = now.add(appLockDelay);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(find.text('Nhập mật khẩu để tiếp tục'), findsOneWidget);
    expect(find.text('protected content'), findsNothing);
    // No email field here, so the error must not mention one.
    authApi.failure = const AuthFailure(AuthError.credentials);
    await tester.enterText(find.byType(TextField), 'not the password');
    await tester.tap(find.text('Đăng nhập'));
    await tester.pumpAndSettle();
    expect(find.text('Mật khẩu không đúng.'), findsOneWidget);
    authApi.failure = null;
    await tester.enterText(find.byType(TextField), 'long password here');
    await tester.tap(find.text('Đăng nhập'));
    await tester.pumpAndSettle();
    expect(find.text('protected content'), findsOneWidget);
  });
  testWidgets('locking closes sheets, dialogs and pages opened on top', (
    tester,
  ) async {
    await signedInWithPin(tester);
    var now = DateTime(2026, 12, 14, 9);
    await tester.pumpWidget(app(clock: () => now));
    final context = tester.element(find.text('protected content'));
    unawaited(
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => const Scaffold(body: Text('pushed page')),
        ),
      ),
    );
    await tester.pumpAndSettle();
    unawaited(
      showModalBottomSheet<void>(
        context: tester.element(find.text('pushed page')),
        useRootNavigator: true,
        builder: (_) => const Text('sheet'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('sheet'), findsOneWidget);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    now = now.add(appLockDelay);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(find.text('sheet'), findsNothing);
    expect(find.text('pushed page'), findsNothing);
    expect(find.text('Nhập mã PIN'), findsOneWidget);
  });
  testWidgets('Face ID turned on after the app started is offered on lock', (
    tester,
  ) async {
    final repository = AuthRepositoryImpl(
      FakeApi(),
      MemoryVault(),
      FakeBiometrics(),
      testServerConfigModel(),
    );
    final other = DefaultAuthViewModel(
      DefaultAuthUseCases(repository, testServerConfigModel()),
    );
    await tester.runAsync(() async {
      await other.login('test@example.com', 'long password here');
      await other.setupPin('123456', '123456', false, 'unlock');
      await other.initialize();
      await repository.setBiometricEnabled(true, 'unlock');
    });
    other
      ..ready = true
      ..stage = AuthStage.locked;
    addTearDown(other.dispose);
    expect(other.biometricAvailable, isFalse);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('vi'),
        localizationsDelegates: S.localizationsDelegates,
        supportedLocales: S.supportedLocales,
        home: LockPage(model: other, autoBiometric: false),
      ),
    );
    await tester.pumpAndSettle();
    expect(other.biometricAvailable, isTrue);
  });
}
