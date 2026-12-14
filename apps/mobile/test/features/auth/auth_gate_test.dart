import 'package:flutter/material.dart';

import '../../support/server_config_fixture.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/di/injection.dart';
import 'package:mobile/core/theme/lucide_icons.g.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/features/auth/data/auth_repository_impl.dart';
import 'package:mobile/features/auth/domain/auth_repository.dart';
import 'package:mobile/features/auth/domain/auth_use_cases.dart';
import 'package:mobile/features/auth/presentation/viewmodels/auth_view_model.dart';
import 'package:mobile/features/auth/presentation/widgets/auth_gate.dart';

import 'fakes.dart';
import 'setup_deps.dart';

void main() {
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
  testWidgets(
    'background hides content immediately; a long trip needs the PIN',
    (tester) async {
      model
        ..stage = AuthStage.unlocked
        ..hasPin = true;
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
  testWidgets(
    'first-run setup: email, four questions, Hoàn tất, then the app',
    (tester) async {
      tester.view.physicalSize = const Size(390, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      model.stage = AuthStage.setup;
      await tester.pumpWidget(app());
      expect(find.text('Xác thực email'), findsOneWidget);
      expect(find.text('protected content'), findsNothing);
      await tester.tap(find.text('Xong'));
      await tester.pumpAndSettle();
      expect(find.text('Bạn muốn Freeva giúp gì cho mình?'), findsOneWidget);
      expect(find.text('1/4'), findsOneWidget);
      await tester.tap(find.text('Để sau'));
      await tester.pumpAndSettle();
      // MOB-P6-005: the currency comes before the income question.
      expect(
        find.text('Thiết lập loại tiền tệ mặc định cho bạn'),
        findsOneWidget,
      );
      expect(find.text('2/4'), findsOneWidget);
      await tester.tap(find.text('Đô la Mỹ'));
      await tester.tap(find.text('Tiếp tục'));
      await tester.pumpAndSettle();
      expect(
        find.text('Thu nhập hàng tháng của bạn là bao nhiêu?'),
        findsOneWidget,
      );
      expect(find.text(r'1.000 – 2.500 $'), findsOneWidget);
      // System back returns to the previous question.
      final dynamic widgetsApp = tester.state(find.byType(WidgetsApp));
      await widgetsApp.didPopRoute();
      await tester.pumpAndSettle();
      expect(
        find.text('Thiết lập loại tiền tệ mặc định cho bạn'),
        findsOneWidget,
      );
      await tester.tap(find.text('Đồng Việt Nam'));
      await tester.tap(find.text('Tiếp tục'));
      await tester.pumpAndSettle();
      expect(find.text('10 – 20 triệu'), findsOneWidget);
      await tester.tap(find.text('Không muốn chia sẻ'));
      await tester.tap(find.text('Tiếp tục'));
      await tester.pumpAndSettle();
      expect(
        find.text('Bạn đang hướng đến mục tiêu tài chính nào?'),
        findsOneWidget,
      );
      await tester.tap(find.text('Để sau'));
      await tester.pumpAndSettle();
      // No wallets or PIN here any more: they live in the app.
      expect(
        find.text('Hành trình tài chính của bạn bắt đầu từ đây!'),
        findsOneWidget,
      );
      expect(deps.settings.onboardingCompleted, isTrue);
      await tester.tap(find.text('Khám phá Freeva'));
      await tester.pumpAndSettle();
      expect(model.stage, AuthStage.unlocked);
      expect(find.text('protected content'), findsOneWidget);
    },
  );
  testWidgets('MOB-P6-005 the typed amount is still shown after going back '
      'a question, and cleared with another currency', (tester) async {
    tester.view.physicalSize = const Size(390, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    model.stage = AuthStage.setup;
    await tester.pumpWidget(app());
    Future<void> tap(String text) async {
      await tester.tap(find.text(text));
      await tester.pumpAndSettle();
    }

    Future<void> back() async {
      final dynamic widgetsApp = tester.state(find.byType(WidgetsApp));
      await widgetsApp.didPopRoute();
      await tester.pumpAndSettle();
    }

    String amount() =>
        tester.widget<TextField>(find.byType(TextField).last).controller!.text;

    await tap('Xong');
    await tap('Để sau');
    await tap('Tiếp tục');
    await tap('10 – 20 triệu');
    await tap('Tiếp tục');
    await tester.enterText(find.byType(TextField).last, '60000000');
    await tester.pumpAndSettle();
    expect(amount(), '60.000.000');
    await back();
    await tap('Tiếp tục');
    expect(amount(), '60.000.000');
    await back();
    await back();
    await tap('Đô la Mỹ');
    await tap('Tiếp tục');
    await tap('Không muốn chia sẻ');
    await tap('Tiếp tục');
    expect(amount(), isEmpty);
  });
  testWidgets('without a PIN, backgrounding never locks the app', (
    tester,
  ) async {
    model.stage = AuthStage.unlocked;
    await tester.pumpWidget(app());
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(find.text('protected content'), findsOneWidget);
  });
}
