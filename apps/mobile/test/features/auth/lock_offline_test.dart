import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/di/injection.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/widgets/pin_pad.dart';
import 'package:mobile/features/auth/data/auth_repository_impl.dart';
import 'package:mobile/features/auth/domain/auth_repository.dart';
import 'package:mobile/features/auth/domain/auth_use_cases.dart';
import 'package:mobile/features/auth/presentation/pages/lock_page.dart';
import 'package:mobile/features/auth/presentation/viewmodels/auth_view_model.dart';

import '../../support/server_config_fixture.dart';
import 'fakes.dart';

/// The lock screen when the offline window is over: a clear message, never a
/// wrong-PIN error, and the keypad stays usable.
void main() {
  late DefaultAuthViewModel model;
  late FakeApi api;
  late FakeBiometrics biometrics;
  late DateTime now;

  setUp(() async {
    await getIt.reset();
    registerTestServerConfig();
    api = FakeApi();
    biometrics = FakeBiometrics();
    final vault = MemoryVault();
    now = DateTime.now();
    AuthRepositoryImpl build() => AuthRepositoryImpl(
      api,
      vault,
      biometrics,
      testServerConfigModel(),
      clock: () => now,
    );
    final first = build();
    await first.submit(AuthAction.login, {
      'email': 'user@example.com',
      'password': 'password long enough',
    });
    await first.setupPin('123456', true, 'unlock');
    // Four days on, no network: past the 3-day window.
    now = now.add(const Duration(days: 4));
    api.failure = const AuthFailure(AuthError.network);
    final repository = build();
    model =
        DefaultAuthViewModel(
            DefaultAuthUseCases(repository, testServerConfigModel()),
          )
          ..ready = true
          ..stage = AuthStage.locked
          ..biometricAvailable = true;
    await repository.restore();
  });
  tearDown(() async {
    model.dispose();
    await getIt.reset();
    registerTestServerConfig();
  });

  Widget app() => MaterialApp(
    locale: const Locale('vi'),
    localizationsDelegates: S.localizationsDelegates,
    supportedLocales: S.supportedLocales,
    home: ListenableBuilder(
      listenable: model,
      builder: (_, _) => LockPage(model: model),
    ),
  );

  testWidgets('PIN: asks for the network, no wrong-PIN error, keypad open', (
    t,
  ) async {
    await t.pumpWidget(app());
    await t.runAsync(() async {
      await model.unlockPin('123456');
    });
    await t.pumpAndSettle();
    expect(find.text('Cần kết nối mạng để mở khóa'), findsOneWidget);
    expect(find.textContaining('PIN không đúng'), findsNothing);
    expect(model.loading, isFalse);
    expect(model.stage, AuthStage.locked);
    expect(t.widget<PinDots>(find.byType(PinDots)).error, isFalse);
    expect(t.widget<PinKeypad>(find.byType(PinKeypad)).enabled, isTrue);
  });

  testWidgets('Face ID: the message still shows (not hidden as a cancel)', (
    t,
  ) async {
    await t.pumpWidget(app());
    // Through the page: it marks a Face ID try "quiet" (no banner).
    await t.tap(find.bySemanticsLabel('Dùng sinh trắc học'));
    await t.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 200)),
    );
    await t.pumpAndSettle();
    expect(find.text('Cần kết nối mạng để mở khóa'), findsOneWidget);
    expect(model.biometricPrompt, isFalse);
    expect(t.widget<PinKeypad>(find.byType(PinKeypad)).enabled, isTrue);
  });
}
