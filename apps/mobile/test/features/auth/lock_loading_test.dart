import 'dart:async';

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

/// Unlock calls that stay open until the test finishes them.
class _SlowModel extends DefaultAuthViewModel {
  _SlowModel(super.useCases);

  var pin = Completer<void>();
  var biometricCalls = 0;

  @override
  Future<void> unlockPin(String pin) async {
    loading = true;
    notifyListeners();
    await this.pin.future;
    loading = false;
    failure = const AuthFailure(AuthError.wrongPin);
    notifyListeners();
  }

  @override
  Future<void> unlockBiometric(String reason) async => biometricCalls++;

  @override
  Future<void> refreshBiometric() async {}
}

void main() {
  late _SlowModel model;
  setUp(() async {
    await getIt.reset();
    registerTestServerConfig();
    model =
        _SlowModel(
            DefaultAuthUseCases(
              AuthRepositoryImpl(
                FakeApi(),
                MemoryVault(),
                FakeBiometrics(),
                testServerConfigModel(),
              ),
              testServerConfigModel(),
            ),
          )
          ..ready = true
          ..stage = AuthStage.locked
          ..name = 'Minh'
          ..biometricAvailable = true;
  });
  tearDown(() async {
    model.dispose();
    await getIt.reset();
    registerTestServerConfig();
  });

  Widget app({bool auto = false}) => MaterialApp(
    locale: const Locale('vi'),
    localizationsDelegates: S.localizationsDelegates,
    supportedLocales: S.supportedLocales,
    // The gate rebuilds the page on every model change; so does this.
    home: ListenableBuilder(
      listenable: model,
      builder: (_, _) => LockPage(model: model, autoBiometric: auto),
    ),
  );

  Future<void> typePin(WidgetTester t) async {
    for (final d in '123456'.split('')) {
      await t.tap(find.bySemanticsLabel(d));
      await t.pump();
    }
  }

  testWidgets('six digits show the loading dots and lock the keypad', (
    t,
  ) async {
    await t.runAsync(() async => model.pin = Completer<void>());
    await t.pumpWidget(app());
    await typePin(t);
    expect(t.widget<PinDots>(find.byType(PinDots)).busy, isTrue);
    expect(t.widget<PinDots>(find.byType(PinDots)).length, 6);
    expect(t.widget<PinKeypad>(find.byType(PinKeypad)).enabled, isFalse);
    await t.runAsync(() async => model.pin.complete());
    await t.pumpAndSettle();
    expect(t.widget<PinDots>(find.byType(PinDots)).busy, isFalse);
    expect(t.widget<PinDots>(find.byType(PinDots)).length, 0);
    expect(t.widget<PinKeypad>(find.byType(PinKeypad)).enabled, isTrue);
  });

  testWidgets('Face ID opens by itself once, not when switched off', (t) async {
    await t.pumpWidget(app(auto: true));
    await t.pump();
    expect(model.biometricCalls, 1);
    model.biometricAvailable = false;
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(app(auto: true));
    await t.pump();
    expect(model.biometricCalls, 1);
  });
}
