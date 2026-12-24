import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/di/injection.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/features/auth/data/auth_repository_impl.dart';
import 'package:mobile/features/auth/domain/auth_repository.dart';
import 'package:mobile/features/auth/domain/auth_use_cases.dart';
import 'package:mobile/features/auth/presentation/viewmodels/auth_view_model.dart';
import 'package:mobile/features/auth/presentation/widgets/pin_offer_host.dart';
import 'package:mobile/features/settings/data/settings_repository_impl.dart';
import 'package:mobile/features/settings/domain/settings_use_cases.dart';

import '../../support/server_config_fixture.dart';
import '../settings/fakes.dart';
import 'fakes.dart';

const _email = 'user@example.com';
const _password = 'password long enough';

/// One phone: the vault and the preferences outlive each app start.
class _Phone {
  final vault = MemoryVault();
  final preferences = MemoryPreferences();

  DefaultAuthViewModel start() {
    final model = DefaultAuthViewModel(
      DefaultAuthUseCases(
        AuthRepositoryImpl(
          FakeApi(),
          vault,
          FakeBiometrics(),
          testServerConfigModel(),
        ),
        testServerConfigModel(),
      ),
      settings: DefaultSettingsUseCases(SettingsRepositoryImpl(preferences)),
    );
    addTearDown(model.dispose);
    return model;
  }
}

void main() {
  late _Phone phone;
  late DefaultAuthViewModel model;

  setUp(() {
    phone = _Phone();
    model = phone.start();
  });

  Future<void> signInWithPin() async {
    await model.login(_email, _password);
    await model.setupPin('123456', '123456', false, 'unlock');
  }

  test('forgetting the PIN offers a new one after signing in again', () async {
    await signInWithPin();
    expect(model.pinLost, isFalse);
    await model.forgetDevice();
    expect(model.pinLost, isFalse);
    await model.login(_email, _password);
    expect(model.hasPin, isFalse);
    expect(model.pinLost, isTrue);

    await model.setupPin('654321', '654321', false, 'unlock');
    expect(model.pinLost, isFalse);
  });

  test('"Để sau" is remembered for the next sign-in', () async {
    await signInWithPin();
    await model.logout();
    await model.login(_email, _password);
    expect(model.pinLost, isTrue);
    await model.answerPinOffer(declined: true);
    expect(model.pinLost, isFalse);
    await model.logout();
    await model.login(_email, _password);
    expect(model.pinLost, isFalse);
  });

  test('an offer left open comes back when the app opens again', () async {
    await signInWithPin();
    await model.forgetDevice();
    await model.login(_email, _password);
    final reopened = phone.start();
    await reopened.initialize();
    expect(reopened.stage, AuthStage.unlocked);
    expect(reopened.pinLost, isTrue);
  });

  test('a PIN set by an older version counts', () async {
    await signInWithPin();
    phone.preferences.value = null;
    final updated = phone.start();
    await updated.initialize();
    await updated.logout();
    await updated.login(_email, _password);
    expect(updated.pinLost, isTrue);
  });

  test('someone who never had a PIN is not asked', () async {
    await model.login(_email, _password);
    await model.logout();
    await model.login(_email, _password);
    expect(model.pinLost, isFalse);
  });

  test('deleting the account ends it', () async {
    await signInWithPin();
    await model.deleteAccount(password: _password);
    expect(model.stage, AuthStage.signedOut);
    await model.login(_email, _password);
    expect(model.pinLost, isFalse);
  });

  group('the offer', () {
    Future<void> open(WidgetTester t) async {
      await getIt.reset();
      registerTestServerConfig();
      getIt.registerSingleton<AuthViewModel>(model);
      addTearDown(getIt.reset);
      model
        ..stage = AuthStage.unlocked
        ..pinLost = true;
      await t.pumpWidget(
        MaterialApp.router(
          theme: AppTheme.light,
          locale: const Locale('vi'),
          localizationsDelegates: S.localizationsDelegates,
          supportedLocales: S.supportedLocales,
          routerConfig: GoRouter(
            routes: [
              GoRoute(
                path: '/',
                builder: (_, __) =>
                    const PinOfferHost(child: Scaffold(body: Text('TAB'))),
              ),
              GoRoute(
                path: '/me/security/pin-setup',
                builder: (_, __) => const Scaffold(body: Text('PIN FORM')),
              ),
            ],
          ),
        ),
      );
      await t.pumpAndSettle();
    }

    testWidgets('opens the PIN form', (t) async {
      await open(t);
      expect(find.text('Đặt lại mã PIN?'), findsOneWidget);
      await t.tap(find.text('Đặt mã PIN'));
      await t.pumpAndSettle();
      expect(find.text('PIN FORM'), findsOneWidget);
      expect(model.pinLost, isFalse);
    });

    testWidgets('"Để sau" closes it for good', (t) async {
      await open(t);
      await t.tap(find.text('Để sau'));
      await t.pumpAndSettle();
      expect(find.text('Đặt lại mã PIN?'), findsNothing);
      expect(find.text('TAB'), findsOneWidget);
      expect(model.pinLost, isFalse);
    });
  });
}
