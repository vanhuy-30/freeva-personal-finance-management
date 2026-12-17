import 'dart:io';

import '../../support/server_config_fixture.dart';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/di/injection.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/features/auth/data/auth_repository_impl.dart';
import 'package:mobile/features/auth/domain/auth_repository.dart';
import 'package:mobile/features/auth/domain/auth_use_cases.dart';
import 'package:mobile/features/auth/presentation/pages/auth_page.dart';
import 'package:mobile/features/auth/presentation/pages/lock_page.dart';
import 'package:mobile/features/auth/presentation/pages/setup_page.dart';
import 'package:mobile/features/auth/presentation/viewmodels/auth_view_model.dart';
import 'package:mobile/features/auth/presentation/widgets/pin_setup_flow.dart';

import '../../core/widgets/widget_test_app.dart' show loadTestFonts;
import 'fakes.dart';
import 'setup_deps.dart';

// macOS only. Update: flutter test --update-goldens test/features/auth/auth_golden_test.dart
void main() {
  setUpAll(loadTestFonts);

  Future<void> shot(
    WidgetTester t,
    String name,
    Widget Function(DefaultAuthViewModel m) page, {
    bool dark = false,
    double scale = 1,
    Size size = const Size(390, 844),
    void Function(DefaultAuthViewModel m)? prepare,
    Future<void> Function()? then,
  }) async {
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await getIt.reset();
    registerTestServerConfig();
    final deps = await registerSetupDeps();
    addTearDown(() async {
      deps.settings.dispose();
      await getIt.reset();
      registerTestServerConfig();
    });
    final model = DefaultAuthViewModel(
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
    addTearDown(model.dispose);
    prepare?.call(model);
    await t.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: dark ? AppTheme.dark : AppTheme.light,
        locale: const Locale('vi'),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        localizationsDelegates: S.localizationsDelegates,
        supportedLocales: S.supportedLocales,
        home: ListenableBuilder(
          listenable: model,
          builder: (_, _) => page(model),
        ),
      ),
    );
    await t.pump(const Duration(milliseconds: 400));
    if (then != null) await then();
    await t.pump(const Duration(milliseconds: 400));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/a1_$name.png'),
    );
  }

  testWidgets('login', skip: !Platform.isMacOS, (t) async {
    await shot(t, 'login', (m) => AuthPage(model: m));
  });
  testWidgets('login dark', skip: !Platform.isMacOS, (t) async {
    await shot(t, 'login_dark', (m) => AuthPage(model: m), dark: true);
  });
  testWidgets('register', skip: !Platform.isMacOS, (t) async {
    await shot(
      t,
      'register',
      (m) => AuthPage(model: m),
      size: const Size(390, 900),
      prepare: (m) => m.goTo(AuthStep.register),
      then: () async {
        await t.enterText(find.byType(TextField).at(0), 'lan@gmail.com');
        await t.enterText(find.byType(TextField).at(1), 'maytrangngay7');
        await t.enterText(find.byType(TextField).at(2), 'maytrangngay7');
        await t.tap(find.bySemanticsLabel('Đồng ý điều khoản'));
        await t.pump();
      },
    );
  });
  testWidgets('register compact', skip: !Platform.isMacOS, (t) async {
    await shot(
      t,
      'register_compact',
      (m) => AuthPage(model: m),
      scale: 1.3,
      size: const Size(320, 1100),
      prepare: (m) => m.goTo(AuthStep.register),
    );
  });
  testWidgets('forgot', skip: !Platform.isMacOS, (t) async {
    await shot(
      t,
      'forgot',
      (m) => AuthPage(model: m),
      prepare: (m) => m.goTo(AuthStep.forgot),
    );
  });
  testWidgets('new password', skip: !Platform.isMacOS, (t) async {
    await shot(
      t,
      'reset',
      (m) => AuthPage(model: m),
      prepare: (m) => m
        ..startReset('a' * 64)
        ..email = 'minh@gmail.com',
    );
  });
  testWidgets('verify email', skip: !Platform.isMacOS, (t) async {
    await shot(
      t,
      'verify',
      (m) => SetupPage(model: m),
      prepare: (m) => m
        ..stage = AuthStage.setup
        ..email = 'lan@gmail.com',
    );
  });
  // The PIN is set up from inside the app now (checklist, Bảo mật); the
  // flow is drawn as on boards ObPin / ObPinConfirm / ObBiometric.
  Widget pinFlow(AuthViewModel m) =>
      PinSetupFlow(model: m, onSkip: () {}, onBack: () {});

  testWidgets('pin', skip: !Platform.isMacOS, (t) async {
    await shot(
      t,
      'pin',
      pinFlow,
      prepare: (m) => m.stage = AuthStage.unlocked,
      then: () async {
        for (final d in ['1', '2', '3', '4']) {
          await t.tap(find.bySemanticsLabel(d));
          await t.pump();
        }
      },
    );
  });
  Future<void> typePin(WidgetTester t) async {
    for (final d in ['1', '2', '3', '4', '5', '6']) {
      await t.tap(find.bySemanticsLabel(d));
      await t.pump();
    }
  }

  testWidgets('pin confirm', skip: !Platform.isMacOS, (t) async {
    await shot(
      t,
      'pin_confirm',
      pinFlow,
      prepare: (m) => m.stage = AuthStage.unlocked,
      then: () async {
        await typePin(t);
        await t.tap(find.text('Tiếp tục'));
        await t.pumpAndSettle();
        await typePin(t);
      },
    );
  });
  testWidgets('biometric', skip: !Platform.isMacOS, (t) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    try {
      await shot(
        t,
        'biometric',
        pinFlow,
        prepare: (m) => m
          ..stage = AuthStage.unlocked
          ..biometricAvailable = true,
        then: () async {
          await typePin(t);
          await t.tap(find.text('Tiếp tục'));
          await t.pumpAndSettle();
          await typePin(t);
          await t.tap(find.text('Xác nhận'));
          await t.pumpAndSettle();
        },
      );
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });
  testWidgets('lock', skip: !Platform.isMacOS, (t) async {
    await shot(
      t,
      'lock',
      (m) => LockPage(model: m, autoBiometric: false),
      prepare: (m) => m
        ..stage = AuthStage.locked
        ..name = 'Minh'
        ..biometricAvailable = true,
      then: () async {
        await t.tap(find.bySemanticsLabel('1'));
        await t.tap(find.bySemanticsLabel('2'));
        await t.pump();
      },
    );
  });

  testWidgets('welcome', skip: !Platform.isMacOS, (t) async {
    await shot(
      t,
      'welcome',
      (m) => AuthPage(model: m),
      prepare: (m) => m.step = AuthStep.welcome,
    );
  });
  testWidgets('welcome dark compact', skip: !Platform.isMacOS, (t) async {
    await shot(
      t,
      'welcome_compact',
      (m) => AuthPage(model: m),
      dark: true,
      scale: 1.3,
      size: const Size(320, 900),
      prepare: (m) => m.step = AuthStep.welcome,
    );
  });
  testWidgets('sign up choice', skip: !Platform.isMacOS, (t) async {
    await shot(
      t,
      'sign_up',
      (m) => AuthPage(model: m),
      prepare: (m) => m.step = AuthStep.signUp,
    );
  });

  Future<void> toQuestions(WidgetTester t) async {
    await t.tap(find.text('Xong'));
    await t.pumpAndSettle();
  }

  final today = DateTime(2026, 11, 5);

  testWidgets('a3 goals', skip: !Platform.isMacOS, (t) async {
    await shot(
      t,
      'a3_goals',
      (m) => SetupPage(model: m, today: today),
      prepare: (m) => m.stage = AuthStage.setup,
      then: () async {
        await toQuestions(t);
        await t.tap(find.text('Quản lý thu nhập và chi tiêu'));
        await t.tap(find.text('Tiết kiệm tiền'));
        await t.pump();
      },
    );
  });

  Future<void> toCurrency(WidgetTester t) async {
    await toQuestions(t);
    await t.tap(find.text('Để sau'));
    await t.pumpAndSettle();
  }

  testWidgets('a3 currency', skip: !Platform.isMacOS, (t) async {
    await shot(
      t,
      'a3_currency',
      (m) => SetupPage(model: m, today: today),
      prepare: (m) => m.stage = AuthStage.setup,
      then: () => toCurrency(t),
    );
  });

  Future<void> toIncome(WidgetTester t) async {
    await toCurrency(t);
    await t.tap(find.text('Tiếp tục'));
    await t.pumpAndSettle();
  }

  testWidgets('a3 income', skip: !Platform.isMacOS, (t) async {
    await shot(
      t,
      'a3_income',
      (m) => SetupPage(model: m, today: today),
      prepare: (m) => m.stage = AuthStage.setup,
      then: () async {
        await toIncome(t);
        await t.tap(find.text('10 – 20 triệu'));
        await t.pump();
      },
    );
  });

  Future<void> toSaving(WidgetTester t, {String kind = 'Mua nhà'}) async {
    await toIncome(t);
    await t.tap(find.text('10 – 20 triệu'));
    await t.pump();
    await t.tap(find.text('Tiếp tục'));
    await t.pumpAndSettle();
    await t.tap(find.text(kind));
    await t.pump();
    if (kind == 'Khác') {
      await t.enterText(find.byType(TextField).first, 'Mua laptop mới');
      await t.pump();
    }
    await t.enterText(find.byType(TextField).last, '60000000');
    await t.pump();
    await t.tap(find.text('Thời hạn'));
    await t.pumpAndSettle();
    await t.tap(find.text('5'));
    await t.pumpAndSettle();
  }

  testWidgets('a3 saving', skip: !Platform.isMacOS, (t) async {
    await shot(
      t,
      'a3_saving',
      (m) => SetupPage(model: m, today: today),
      prepare: (m) => m.stage = AuthStage.setup,
      then: () async {
        await toSaving(t);
        FocusManager.instance.primaryFocus?.unfocus();
        await t.pump();
      },
    );
  });

  testWidgets('a3 saving other', skip: !Platform.isMacOS, (t) async {
    await shot(
      t,
      'a3_saving_other',
      (m) => SetupPage(model: m, today: today),
      prepare: (m) => m.stage = AuthStage.setup,
      then: () async {
        await toSaving(t, kind: 'Khác');
        FocusManager.instance.primaryFocus?.unfocus();
        await t.pump();
      },
    );
  });

  testWidgets('a3 done', skip: !Platform.isMacOS, (t) async {
    await shot(
      t,
      'a3_done',
      (m) => SetupPage(model: m, today: today),
      prepare: (m) => m.stage = AuthStage.setup,
      then: () async {
        await toQuestions(t);
        for (var i = 0; i < 4; i++) {
          await t.tap(find.text('Để sau'));
          await t.pumpAndSettle();
        }
      },
    );
  });
  testWidgets('a3 done dark', skip: !Platform.isMacOS, (t) async {
    await shot(
      t,
      'a3_done_dark',
      (m) => SetupPage(model: m, today: today),
      dark: true,
      prepare: (m) => m.stage = AuthStage.setup,
      then: () async {
        await toQuestions(t);
        for (var i = 0; i < 4; i++) {
          await t.tap(find.text('Để sau'));
          await t.pumpAndSettle();
        }
      },
    );
  });

  // MOB-P6-004: the questions in dark, and the two densest ones at 320 pt with
  // 1.3× text.
  Future<void> a3Goals(WidgetTester t) async {
    await toQuestions(t);
    await t.tap(find.text('Quản lý thu nhập và chi tiêu'));
    await t.tap(find.text('Tiết kiệm tiền'));
    await t.pump();
  }

  Future<void> a3Income(WidgetTester t) async {
    await toIncome(t);
    await t.tap(find.text('10 – 20 triệu'));
    await t.pump();
  }

  Future<void> a3Saving(WidgetTester t, String kind) async {
    await toSaving(t, kind: kind);
    FocusManager.instance.primaryFocus?.unfocus();
    await t.pump();
  }

  void a3(
    String name,
    Future<void> Function(WidgetTester t) go, {
    bool dark = false,
    bool compact = false,
  }) {
    testWidgets('a3 $name', skip: !Platform.isMacOS, (t) async {
      await shot(
        t,
        'a3_$name',
        (m) => SetupPage(model: m, today: today),
        dark: dark,
        scale: compact ? 1.3 : 1,
        size: compact ? const Size(320, 1100) : const Size(390, 844),
        prepare: (m) => m.stage = AuthStage.setup,
        then: () => go(t),
      );
    });
  }

  Future<void> a3CurrencyUsd(WidgetTester t) async {
    await toCurrency(t);
    await t.tap(find.text('Đô la Mỹ'));
    await t.pump();
  }

  a3('goals_dark', a3Goals, dark: true);
  a3('currency_dark', a3CurrencyUsd, dark: true);
  a3('currency_compact', a3CurrencyUsd, compact: true);
  a3('income_dark', a3Income, dark: true);
  a3('saving_dark', (t) => a3Saving(t, 'Mua nhà'), dark: true);
  a3('saving_other_dark', (t) => a3Saving(t, 'Khác'), dark: true);
  a3('goals_compact', a3Goals, compact: true);
  a3('saving_other_compact', (t) => a3Saving(t, 'Khác'), compact: true);
}
