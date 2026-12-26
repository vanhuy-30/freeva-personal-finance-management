import 'package:mobile/core/l10n/system_language.dart';

import 'dart:convert';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/auth/data/apple_identity.dart';
import 'package:mobile/features/auth/data/auth_api.dart';
import 'package:mobile/features/auth/data/auth_repository_impl.dart';
import 'package:mobile/features/auth/data/device_identity.dart';
import 'package:mobile/features/auth/domain/auth_repository.dart';
import 'package:mobile/features/auth/domain/auth_use_cases.dart';
import 'package:mobile/features/auth/presentation/viewmodels/auth_view_model.dart';

import '../../support/server_config_fixture.dart';
import 'fakes.dart';

/// MOB-P6-006: Sign in with Apple, repository and view model.
void main() {
  String token(Map<String, Object?> claims) {
    String part(Object value) =>
        base64Url.encode(utf8.encode(jsonEncode(value))).replaceAll('=', '');
    return '${part({'alg': 'RS256'})}.${part(claims)}.sig';
  }

  group('repository', () {
    late _ScriptedApi api;
    late _Apple apple;
    late MemoryVault vault;
    AuthRepositoryImpl repository({Map<String, Object?>? device}) =>
        AuthRepositoryImpl(
          api,
          vault,
          FakeBiometrics(),
          testServerConfigModel(),
          device: _Device(device),
          apple: apple,
        );

    setUp(() {
      api = _ScriptedApi();
      apple = _Apple(token({'email': 'Me@PrivateRelay.AppleID.com'}));
      vault = MemoryVault();
    });

    test(
      'asks a challenge, gives Apple its nonce, signs in and keeps the session',
      () async {
        final device = {'id': 'd', 'platform': 'ios'};
        final result = await repository(device: device)
            .signInWithApple(termsAccepted: true);
        expect(result, right<AuthFailure, bool>(true));
        expect(apple.nonces, ['nonce-1']);
        expect(api.paths, ['auth/oauth/challenges', 'auth/oauth/login']);
        expect(api.bodies.first, {'provider': 'apple'});
        expect(api.bodies.last, {
          'provider': 'apple',
          'challengeToken': 'c' * 64,
          'idToken': apple.idTokenValue,
          'termsAccepted': true,
          'locale': systemLanguage(),
          'device': device,
          'authorizationCode': 'apple-code',
        });
        final saved = jsonDecode(vault.value!) as Map<String, dynamic>;
        expect(saved['accessToken'], 'a' * 64);
        expect(saved['email'], 'me@privaterelay.appleid.com');
      },
    );

    test('from Đăng nhập the terms flag is left out', () async {
      api.created = false;
      final result = await repository().signInWithApple(termsAccepted: false);
      expect(result, right<AuthFailure, bool>(false));
      expect(api.bodies.last.containsKey('termsAccepted'), isFalse);
      expect(api.bodies.last.containsKey('device'), isFalse);
      expect(api.bodies.last['authorizationCode'], 'apple-code');
    });

    test('without a code from Apple the sign-in still goes through', () async {
      apple.code = null;
      final result = await repository().signInWithApple(termsAccepted: true);
      expect(result, right<AuthFailure, bool>(true));
      expect(api.bodies.last.containsKey('authorizationCode'), isFalse);
    });

    test('a closed sheet signs in nothing', () async {
      apple.failure = const AuthFailure(AuthError.cancelled);
      final result = await repository().signInWithApple(termsAccepted: true);
      expect(result.fold((f) => f.code, (_) => null), AuthError.cancelled);
      expect(api.paths, ['auth/oauth/challenges']);
      expect(vault.value, isNull);
    });

    test('a bad session answer is refused and nothing is kept', () async {
      api.loginAnswer = {'accessToken': 'short', 'tokenType': 'Bearer'};
      final result = await repository().signInWithApple(termsAccepted: true);
      expect(result.fold((f) => f.code, (_) => null), AuthError.unavailable);
      expect(vault.value, isNull);
    });

    test('the email claim is read for display only', () {
      expect(idTokenEmail(token({'email': 'A@B.C'})), 'a@b.c');
      expect(idTokenEmail(token({})), isNull);
      expect(idTokenEmail('not-a-token'), isNull);
    });
  });

  group('view model', () {
    late _AppleCases cases;
    late DefaultAuthViewModel model;
    setUp(() {
      cases = _AppleCases();
      model = DefaultAuthViewModel(cases, appleSignIn: () => true);
    });

    test('availability comes from the flag callback', () {
      expect(model.appleSignInAvailable, isTrue);
      expect(DefaultAuthViewModel(cases).appleSignInAvailable, isFalse);
    });

    test(
      'a new account goes to setup with the email verified step skipped',
      () async {
        cases.result = right(true);
        await model.signInWithApple(signUp: true);
        expect(cases.terms, [true]);
        expect(model.stage, AuthStage.setup);
        expect(model.emailVerifiedAtSignUp, isTrue);
        expect(model.failure, isNull);
      },
    );

    test('an existing account is signed in', () async {
      cases.result = right(false);
      await model.signInWithApple(signUp: false);
      expect(cases.terms, [false]);
      expect(model.stage, AuthStage.unlocked);
      expect(model.emailVerifiedAtSignUp, isFalse);
    });

    test('closing the sheet shows nothing', () async {
      cases.result = left(const AuthFailure(AuthError.cancelled));
      await model.signInWithApple(signUp: true);
      expect(model.failure, isNull);
      expect(model.stage, AuthStage.signedOut);
    });

    test(
      'no account from Đăng nhập moves to Tạo tài khoản with the note',
      () async {
        cases.result = left(const AuthFailure(AuthError.termsRequired));
        await model.signInWithApple(signUp: false);
        expect(model.step, AuthStep.signUp);
        expect(model.failure?.code, AuthError.termsRequired);
      },
    );

    test('an email with a password account stays an error', () async {
      cases.result = left(const AuthFailure(AuthError.emailInUse));
      model.goTo(AuthStep.signUp);
      await model.signInWithApple(signUp: true);
      expect(model.step, AuthStep.signUp);
      expect(model.failure?.code, AuthError.emailInUse);
      expect(model.stage, AuthStage.signedOut);
    });
  });
}

class _ScriptedApi implements AuthApi {
  final paths = <String>[];
  final bodies = <Map<String, dynamic>>[];
  bool created = true;
  Map<String, dynamic>? loginAnswer;

  @override
  Future<Map<String, dynamic>> request(
    String method,
    String path, {
    Map<String, dynamic>? body,
    String? token,
    Map<String, String>? headers,
  }) async {
    paths.add(path);
    bodies.add(body ?? const {});
    return switch (path) {
      'auth/oauth/challenges' => {
        'challengeToken': 'c' * 64,
        'nonce': 'nonce-1',
        'expiresAt': '2026-12-12T10:00:00Z',
      },
      'auth/oauth/login' =>
        loginAnswer ??
            {
              'accessToken': 'a' * 64,
              'tokenType': 'Bearer',
              'expiresAt': '2026-12-19T10:00:00Z',
              'sessionId': 's',
              'created': created,
            },
      _ => {},
    };
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Apple implements AppleIdentity {
  _Apple(this.idTokenValue);
  final String idTokenValue;
  final nonces = <String>[];
  AuthFailure? failure;

  String? code = 'apple-code';

  @override
  Future<AppleCredential> credential(String nonce) async {
    nonces.add(nonce);
    if (failure != null) throw failure!;
    return AppleCredential(idToken: idTokenValue, authorizationCode: code);
  }
}

class _Device implements DeviceIdentity {
  _Device(this.value);
  final Map<String, Object?>? value;
  @override
  Future<Map<String, Object?>?> describe() async => value;
}

class _AppleCases implements AuthUseCases {
  Either<AuthFailure, bool> result = right(false);
  final terms = <bool>[];

  @override
  Future<Either<AuthFailure, bool>> biometricAvailable() async => right(false);

  @override
  Future<Either<AuthFailure, bool>> signInWithApple({
    required bool termsAccepted,
  }) async {
    terms.add(termsAccepted);
    return result;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
