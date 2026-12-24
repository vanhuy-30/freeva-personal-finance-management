import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/di/injection.dart';
import 'package:mobile/features/auth/domain/auth_repository.dart';
import 'package:mobile/features/goals/presentation/viewmodels/goal_view_model.dart';
import 'package:mobile/features/notifications/domain/notification_models.dart';
import 'package:mobile/features/notifications/presentation/viewmodels/notification_view_model.dart';
import 'package:mobile/features/profile/presentation/pages/profile_page.dart';
import 'package:mobile/features/settings/presentation/pages/security_page.dart';
import 'package:mobile/features/settings/presentation/pages/sessions_page.dart';
import 'package:mobile/features/settings/presentation/pages/money_settings_page.dart';
import 'package:mobile/features/settings/presentation/pages/settings_page.dart';
import 'package:mobile/features/tags/domain/tag_use_cases.dart';
import 'package:mobile/features/wallets/presentation/viewmodels/wallet_view_model.dart';

import '../../core/widgets/widget_test_app.dart' show loadTestFonts;
import '../goals/goal_stub.dart' show FakeGoalUseCases;
import '../notifications/fake_notification_view_model.dart';
import '../wallets/d1_stub.dart' show StubWalletViewModel;
import 'g1_harness.dart';
import 'g2_test.dart' show FakeTags;

// macOS only. Update: flutter test --update-goldens test/features/settings/g1_golden_test.dart
void main() {
  setUpAll(loadTestFonts);
  tearDown(() => getIt.reset());

  Future<void> shot(
    WidgetTester t,
    Widget Function(G1 g) page,
    String name, {
    bool dark = false,
    double scale = 1,
    Size size = const Size(390, 1500),
    Future<void> Function()? then,
    bool? emailVerified,
  }) async {
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final g = (await t.runAsync(
      () => G1.create(
        budgetDraft: 15000000,
        goals: const ['save', 'budget'],
        emailVerified: emailVerified,
      ),
    ))!;
    addTearDown(g.dispose);
    final notifications = FakeNotificationViewModel();
    for (final kind in NotificationKind.values) {
      await notifications.setKindEnabled(kind, false);
    }
    getIt.registerSingleton<NotificationViewModel>(notifications);
    final wallets = StubWalletViewModel();
    final goals = GoalViewModel(FakeGoalUseCases(), wallets, g.profile, g.auth);
    await t.runAsync(goals.load);
    getIt
      ..registerSingleton<WalletViewModel>(wallets)
      ..registerSingleton<GoalViewModel>(goals)
      ..registerSingleton<TagUseCases>(FakeTags());
    await t.pumpWidget(g.app(page(g), dark: dark, scale: scale, ios: true));
    await t.pump(const Duration(milliseconds: 400));
    await t.pump(const Duration(milliseconds: 400));
    if (then != null) await then();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/g1_$name.png'),
    );
  }

  testWidgets('me', skip: !Platform.isMacOS, (t) async {
    await shot(t, (_) => const SettingsPage(), 'me');
  });
  testWidgets('me dark', skip: !Platform.isMacOS, (t) async {
    await shot(t, (_) => const SettingsPage(), 'me_dark', dark: true);
  });
  testWidgets('me compact', skip: !Platform.isMacOS, (t) async {
    await shot(
      t,
      (_) => const SettingsPage(),
      'me_compact',
      scale: 1.3,
      size: const Size(320, 2000),
    );
  });
  testWidgets('theme sheet', skip: !Platform.isMacOS, (t) async {
    await shot(
      t,
      (_) => const SettingsPage(),
      'theme',
      size: const Size(390, 844),
      then: () async {
        await t.tap(find.text('Giao diện'));
        await t.pump(const Duration(milliseconds: 400));
        await t.pump();
        await t.pump(const Duration(seconds: 1));
        await t.pump(const Duration(seconds: 1));
      },
    );
  });
  testWidgets('logout popup', skip: !Platform.isMacOS, (t) async {
    await shot(
      t,
      (_) => const SettingsPage(),
      'logout',
      size: const Size(390, 2200),
      then: () async {
        await t.tap(find.text('Đăng xuất'));
        await t.pump(const Duration(milliseconds: 400));
        await t.pump(const Duration(milliseconds: 400));
      },
    );
  });
  testWidgets('money settings', skip: !Platform.isMacOS, (t) async {
    await shot(
      t,
      (_) => const MoneySettingsPage(),
      'money',
      size: const Size(390, 844),
    );
  });
  testWidgets('purposes sheet', skip: !Platform.isMacOS, (t) async {
    await shot(
      t,
      (_) => const MoneySettingsPage(),
      'purpose',
      size: const Size(390, 844),
      then: () async {
        await t.tap(find.text('Mục đích sử dụng'));
        await t.pumpAndSettle();
        await t.tap(find.text('Chi tiêu và ngân sách'));
        await t.tap(find.text('Trả nợ'));
        await t.pumpAndSettle();
      },
    );
  });
  testWidgets('profile', skip: !Platform.isMacOS, (t) async {
    await shot(
      t,
      (_) => const ProfilePage(),
      'profile',
      size: const Size(390, 844),
    );
  });
  testWidgets('profile email not confirmed', skip: !Platform.isMacOS, (
    t,
  ) async {
    await shot(
      t,
      (_) => const ProfilePage(),
      'profile_unverified',
      size: const Size(390, 844),
      emailVerified: false,
    );
  });
  testWidgets(
    'profile email not confirmed, dark 1.3x',
    skip: !Platform.isMacOS,
    (t) async {
      await shot(
        t,
        (_) => const ProfilePage(),
        'profile_unverified_scale',
        dark: true,
        scale: 1.3,
        size: const Size(320, 900),
        emailVerified: false,
      );
    },
  );
  testWidgets('delete account popup', skip: !Platform.isMacOS, (t) async {
    await shot(
      t,
      (g) {
        g.api.failure = const AuthFailure(AuthError.credentials);
        return const DeleteAccountHost();
      },
      'delete_account',
      size: const Size(390, 844),
      then: () async {
        await t.tap(find.text('Xoá tài khoản'));
        await t.pumpAndSettle();
        await t.enterText(find.byType(TextField).last, 'matkhau');
        await t.pump();
        await t.tap(find.text('Xóa vĩnh viễn'));
        await t.pumpAndSettle();
      },
    );
  });
  testWidgets(
    'delete account popup with an error, dark 1.3x',
    skip: !Platform.isMacOS,
    (t) async {
      await shot(
        t,
        (g) {
          g.api.failure = const AuthFailure(AuthError.credentials);
          return const DeleteAccountHost();
        },
        'delete_account_error',
        dark: true,
        scale: 1.3,
        size: const Size(320, 900),
        then: () async {
          await t.ensureVisible(find.text('Xoá tài khoản'));
          await t.tap(find.text('Xoá tài khoản'));
          await t.pumpAndSettle();
          await t.enterText(find.byType(TextField).last, 'matkhau');
          await t.pump();
          await t.tap(find.text('Xóa vĩnh viễn'));
          await t.pumpAndSettle();
        },
      );
    },
  );
  testWidgets('security', skip: !Platform.isMacOS, (t) async {
    await shot(
      t,
      (_) => const SecurityPage(),
      'security',
      size: const Size(390, 844),
    );
  });
  testWidgets('sessions', skip: !Platform.isMacOS, (t) async {
    await shot(
      t,
      (_) => const SessionsPage(),
      'sessions',
      size: const Size(390, 844),
    );
  });
}
