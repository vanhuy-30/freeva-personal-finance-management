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
import 'package:mobile/features/settings/domain/app_preferences.dart';
import 'package:mobile/features/settings/domain/settings_repository.dart';
import 'package:mobile/features/settings/domain/settings_use_cases.dart';

import '../../support/server_config_fixture.dart';
import '../settings/fakes.dart';
import 'fakes.dart';

const _email = 'user@example.com';
const _password = 'password long enough 1';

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

  test('every sign-in on a phone without a PIN offers one', () async {
    await model.login(_email, _password);
    expect(model.pinOffer, isTrue);
    model.answerPinOffer();
    expect(model.pinOffer, isFalse);
    await model.logout();
    await model.login(_email, _password);
    expect(model.pinOffer, isTrue);
  });

  test('setting a PIN closes the offer', () async {
    await signInWithPin();
    expect(model.pinOffer, isFalse);
  });

  test('unlocking with the password offers again', () async {
    await model.login(_email, _password);
    model.answerPinOffer();
    model.lock();
    await model.reauthenticate(password: _password);
    expect(model.stage, AuthStage.unlocked);
    expect(model.pinOffer, isTrue);
  });

  test('a new account is not asked; its checklist starts fresh', () async {
    phone.preferences.value = encodePreferences(
      const AppPreferences(
        pinStepSkipped: true,
        checklistHidden: true,
        checklistSkipped: {'wallet'},
      ),
    );
    await model.register(_email, _password, _password, termsAccepted: true);
    expect(model.stage, AuthStage.setup);
    expect(model.pinOffer, isFalse);
    model.finishSetup();
    await pumpEventQueue();
    final saved = decodePreferences(phone.preferences.value!);
    expect(saved.pinStepSkipped, isFalse);
    expect(saved.checklistHidden, isFalse);
    expect(saved.checklistSkipped, isEmpty);
  });

  group('the offer', () {
    Future<void> open(WidgetTester t) async {
      await getIt.reset();
      registerTestServerConfig();
      getIt.registerSingleton<AuthViewModel>(model);
      addTearDown(getIt.reset);
      model
        ..stage = AuthStage.unlocked
        ..pinOffer = true;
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
      expect(find.text('Đăng nhập nhanh hơn?'), findsOneWidget);
      await t.tap(find.text('Đặt mã PIN'));
      await t.pumpAndSettle();
      expect(find.text('PIN FORM'), findsOneWidget);
      expect(model.pinOffer, isFalse);
    });

    testWidgets('"Để sau" closes it', (t) async {
      await open(t);
      await t.tap(find.text('Để sau'));
      await t.pumpAndSettle();
      expect(find.text('Đăng nhập nhanh hơn?'), findsNothing);
      expect(find.text('TAB'), findsOneWidget);
      expect(model.pinOffer, isFalse);
    });
  });
}
