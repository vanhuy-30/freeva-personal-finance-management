import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/auth/data/auth_repository_impl.dart';
import 'package:mobile/features/auth/domain/auth_repository.dart';
import 'package:mobile/features/auth/domain/auth_use_cases.dart';
import 'package:mobile/features/auth/presentation/viewmodels/auth_view_model.dart';
import 'package:mobile/features/settings/data/settings_repository_impl.dart';
import 'package:mobile/features/settings/domain/settings_use_cases.dart';

import '../settings/fakes.dart';
import 'fakes.dart';
import '../../support/server_config_fixture.dart';

void main() {
  late FakeApi api;
  late MemoryVault vault;
  late DefaultAuthViewModel model;
  const password = 'correct horse battery 7';
  setUp(() {
    api = FakeApi();
    vault = MemoryVault();
    model = DefaultAuthViewModel(
      DefaultAuthUseCases(
        AuthRepositoryImpl(
          api,
          vault,
          FakeBiometrics(),
          testServerConfigModel(),
        ),
        testServerConfigModel(),
      ),
    );
  });
  tearDown(() => model.dispose());

  test(
    'sign in normalizes the email and opens the app without a PIN',
    () async {
      await model.login(' User@Example.com ', password);
      expect(api.lastPath, 'auth/login');
      expect(api.lastBody, {'email': 'user@example.com', 'password': password});
      expect(model.stage, AuthStage.unlocked);
      expect(model.hasPin, false);
    },
  );

  test(
    'sign up registers with the terms flag, signs in, and lands in setup',
    () async {
      await model.register(
        'new@example.com',
        password,
        password,
        termsAccepted: true,
      );
      expect(api.calls, 2);
      expect(api.lastPath, 'auth/login');
      expect(model.stage, AuthStage.setup);
      expect(model.email, 'new@example.com');
      await model.resendVerification();
      expect(api.lastPath, 'auth/email-verifications');
      expect(model.notice, AuthNotice.verificationSent);
    },
  );

  test(
    'sign up sends nothing without terms, a digit, or a matching repeat',
    () async {
      await model.register(
        'a@example.com',
        password,
        password,
        termsAccepted: false,
      );
      expect(model.failure?.code, AuthError.invalidInput);
      await model.register(
        'a@example.com',
        'correct horse battery',
        'correct horse battery',
        termsAccepted: true,
      );
      expect(model.failure?.code, AuthError.invalidInput);
      await model.register(
        'a@example.com',
        password,
        'other',
        termsAccepted: true,
      );
      expect(model.failure?.code, AuthError.passwordMismatch);
      expect(api.calls, 0);
      expect(model.stage, AuthStage.signedOut);
    },
  );

  test('a failed registration never signs in', () async {
    api.failure = const AuthFailure(AuthError.rateLimited, retryAfter: 60);
    await model.register(
      'a@example.com',
      password,
      password,
      termsAccepted: true,
    );
    expect(api.calls, 1);
    expect(model.stage, AuthStage.signedOut);
  });

  test(
    'a register that times out but did reach the server still signs in',
    () async {
      final flaky = _RegisterTimesOutApi();
      final flakyModel = DefaultAuthViewModel(
        DefaultAuthUseCases(
          AuthRepositoryImpl(
            flaky,
            vault,
            FakeBiometrics(),
            testServerConfigModel(),
          ),
          testServerConfigModel(),
        ),
      );
      addTearDown(flakyModel.dispose);
      flakyModel.registerDraft
        ..email = 'new@example.com'
        ..password = password;
      await flakyModel.register(
        'new@example.com',
        password,
        password,
        termsAccepted: true,
      );
      expect(flaky.paths, ['auth/register', 'auth/login']);
      expect(flakyModel.stage, AuthStage.setup);
      expect(flakyModel.failure, isNull);
      expect(flakyModel.registerDraft.password, isEmpty);
    },
  );

  test('a register that times out and finds no account keeps the network error '
      'and the typed form', () async {
    final flaky = _RegisterTimesOutApi(accountExists: false);
    final flakyModel = DefaultAuthViewModel(
      DefaultAuthUseCases(
        AuthRepositoryImpl(
          flaky,
          vault,
          FakeBiometrics(),
          testServerConfigModel(),
        ),
        testServerConfigModel(),
      ),
    );
    addTearDown(flakyModel.dispose);
    flakyModel.registerDraft.password = password;
    await flakyModel.register(
      'new@example.com',
      password,
      password,
      termsAccepted: true,
    );
    expect(flakyModel.stage, AuthStage.signedOut);
    expect(flakyModel.failure?.code, AuthError.network);
    expect(flakyModel.registerDraft.password, password);
  });

  test('signing up with an email that has an account says so', () async {
    final taken = _TakenEmailApi();
    final takenModel = DefaultAuthViewModel(
      DefaultAuthUseCases(
        AuthRepositoryImpl(
          taken,
          vault,
          FakeBiometrics(),
          testServerConfigModel(),
        ),
        testServerConfigModel(),
      ),
    );
    addTearDown(takenModel.dispose);
    await takenModel.register(
      'taken@example.com',
      password,
      password,
      termsAccepted: true,
    );
    expect(takenModel.stage, AuthStage.signedOut);
    expect(takenModel.failure?.code, AuthError.emailTaken);
  });

  test('setup can be skipped, leaving no PIN, or finished with one', () async {
    await model.register(
      'a@example.com',
      password,
      password,
      termsAccepted: true,
    );
    model.finishSetup();
    expect(model.stage, AuthStage.unlocked);
    expect(model.hasPin, false);
    await model.setupPin('123456', '123456', false, 'unlock');
    expect(model.hasPin, true);
    model.lock();
    expect(model.stage, AuthStage.locked);
  });

  test(
    'forgot password says "sent" and the reset link signs back in',
    () async {
      model.goTo(AuthStep.forgot);
      await model.requestReset('User@Example.com');
      expect(api.lastPath, 'auth/password-resets');
      expect(model.notice, AuthNotice.resetSent);
      model.startReset('a' * 64);
      expect(model.step, AuthStep.reset);
      await model.resetPassword('', password, password);
      expect(api.lastPath, 'auth/reset-password');
      expect(api.lastBody?['token'], 'a' * 64);
      expect(model.step, AuthStep.login);
      expect(model.notice, AuthNotice.passwordChanged);
    },
  );

  test(
    'Welcome shows on a fresh install, once, and never after sign-out',
    () async {
      final cases = DefaultSettingsUseCases(
        SettingsRepositoryImpl(MemoryPreferences()),
      );
      DefaultAuthViewModel fresh() => DefaultAuthViewModel(
        DefaultAuthUseCases(
          AuthRepositoryImpl(
            api,
            vault,
            FakeBiometrics(),
            testServerConfigModel(),
          ),
          testServerConfigModel(),
        ),
        settings: cases,
      );
      final first = fresh();
      addTearDown(first.dispose);
      await first.initialize();
      expect(first.step, AuthStep.welcome);
      await first.leaveWelcome(AuthStep.signUp);
      expect(first.step, AuthStep.signUp);
      final second = fresh();
      addTearDown(second.dispose);
      await second.initialize();
      expect(second.step, AuthStep.login);
    },
  );

  test(
    'the name for the lock screen survives a restart and a sign-out clears it',
    () async {
      await model.login('a@example.com', password);
      await model.rememberName(' Minh ');
      expect(model.name, 'Minh');
      final restarted = DefaultAuthViewModel(
        DefaultAuthUseCases(
          AuthRepositoryImpl(
            api,
            vault,
            FakeBiometrics(),
            testServerConfigModel(),
          ),
          testServerConfigModel(),
        ),
      );
      addTearDown(restarted.dispose);
      await restarted.initialize();
      expect(restarted.name, 'Minh');
      await restarted.logout();
      expect(restarted.name, isNull);
    },
  );
}

/// `auth/register` drops the connection (the API was asleep). With
/// [accountExists] the server still made the account, so sign-in works.
class _RegisterTimesOutApi extends FakeApi {
  _RegisterTimesOutApi({this.accountExists = true});

  final bool accountExists;
  final paths = <String>[];

  @override
  Future<Map<String, dynamic>> request(
    String method,
    String path, {
    Map<String, dynamic>? body,
    String? token,
    Map<String, String>? headers,
  }) {
    paths.add(path);
    if (path == 'auth/register') {
      throw const AuthFailure(AuthError.network);
    }
    if (path == 'auth/login' && !accountExists) {
      throw const AuthFailure(AuthError.credentials);
    }
    return super.request(
      method,
      path,
      body: body,
      token: token,
      headers: headers,
    );
  }
}

/// `auth/register` is refused with EMAIL_TAKEN and the sign-in is refused too:
/// the email already has an account with another password.
class _TakenEmailApi extends FakeApi {
  @override
  Future<Map<String, dynamic>> request(
    String method,
    String path, {
    Map<String, dynamic>? body,
    String? token,
    Map<String, String>? headers,
  }) {
    if (path == 'auth/register') throw const AuthFailure(AuthError.emailTaken);
    if (path == 'auth/login') throw const AuthFailure(AuthError.credentials);
    return super.request(
      method,
      path,
      body: body,
      token: token,
      headers: headers,
    );
  }
}
