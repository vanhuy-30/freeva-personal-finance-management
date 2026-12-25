import 'package:mobile/core/l10n/system_language.dart';

import 'dart:convert';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/auth/data/auth_api.dart';
import 'package:mobile/features/auth/data/auth_repository_impl.dart';
import 'package:mobile/features/auth/data/device_identity.dart';
import 'package:mobile/features/auth/data/google_identity.dart';
import 'package:mobile/features/auth/domain/auth_repository.dart';
import 'package:mobile/features/auth/domain/auth_use_cases.dart';
import 'package:mobile/features/auth/presentation/viewmodels/auth_view_model.dart';

import '../../support/server_config_fixture.dart';
import 'fakes.dart';

/// Sign in with Google, repository and view model.
void main() {
  String token(Map<String, Object?> claims) {
    String part(Object value) =>
        base64Url.encode(utf8.encode(jsonEncode(value))).replaceAll('=', '');
    return '${part({'alg': 'RS256'})}.${part(claims)}.sig';
  }

  group('repository', () {
    late _ScriptedApi api;
    late _Google google;
    late MemoryVault vault;
    AuthRepositoryImpl repository() => AuthRepositoryImpl(
      api,
      vault,
      FakeBiometrics(),
      testServerConfigModel(),
      device: _Device(),
      google: google,
    );

    setUp(() {
      api = _ScriptedApi();
      google = _Google(token({'email': 'Me@Gmail.com'}));
      vault = MemoryVault();
    });

    test(
      'asks a challenge, gives Google its nonce and keeps the session',
      () async {
        final result = await repository().signInWithGoogle(termsAccepted: true);
        expect(result, right<AuthFailure, bool>(true));
        expect(google.nonces, ['nonce-1']);
        expect(api.paths, ['auth/oauth/challenges', 'auth/oauth/login']);
        expect(api.bodies.first, {'provider': 'google'});
        expect(api.bodies.last, {
          'provider': 'google',
          'challengeToken': 'c' * 64,
          'idToken': google.idTokenValue,
          'termsAccepted': true,
          'locale': systemLanguage(),
          'authorizationCode': 'google-code',
        });
        final saved = jsonDecode(vault.value!) as Map<String, dynamic>;
        expect(saved['accessToken'], 'a' * 64);
        expect(saved['email'], 'me@gmail.com');
      },
    );

    test('from Đăng nhập the terms flag is left out', () async {
      api.created = false;
      final result = await repository().signInWithGoogle(termsAccepted: false);
      expect(result, right<AuthFailure, bool>(false));
      expect(api.bodies.last.containsKey('termsAccepted'), isFalse);
    });

    test('without a code from Google the sign-in still goes through', () async {
      google.code = null;
      final result = await repository().signInWithGoogle(termsAccepted: true);
      expect(result, right<AuthFailure, bool>(true));
      expect(api.bodies.last.containsKey('authorizationCode'), isFalse);
    });

    test('closing the sheet is cancelled and nothing is saved', () async {
      google.failure = const AuthFailure(AuthError.cancelled);
      final result = await repository().signInWithGoogle(termsAccepted: true);
      expect(result.fold((f) => f.code, (_) => null), AuthError.cancelled);
      expect(api.paths, ['auth/oauth/challenges']);
      expect(vault.value, isNull);
    });
  });

  group('view model', () {
    late _GoogleCases cases;
    late DefaultAuthViewModel model;
    setUp(() {
      cases = _GoogleCases();
      model = DefaultAuthViewModel(cases, googleSignIn: () => true);
    });

    test('availability comes from the flag callback', () {
      expect(model.googleSignInAvailable, isTrue);
      expect(DefaultAuthViewModel(cases).googleSignInAvailable, isFalse);
    });

    test('a new account goes to setup with the email step skipped', () async {
      cases.result = right(true);
      await model.signInWithGoogle(signUp: true);
      expect(cases.terms, [true]);
      expect(model.stage, AuthStage.setup);
      expect(model.emailVerifiedAtSignUp, isTrue);
    });

    test('closing the sheet shows nothing', () async {
      cases.result = left(const AuthFailure(AuthError.cancelled));
      await model.signInWithGoogle(signUp: true);
      expect(model.failure, isNull);
      expect(model.stage, AuthStage.signedOut);
    });

    test('no account from Đăng nhập moves to Tạo tài khoản', () async {
      cases.result = left(const AuthFailure(AuthError.termsRequired));
      await model.signInWithGoogle(signUp: false);
      expect(model.step, AuthStep.signUp);
      expect(model.failure?.code, AuthError.termsRequired);
    });
  });
}

class _ScriptedApi implements AuthApi {
  final paths = <String>[];
  final bodies = <Map<String, dynamic>>[];
  bool created = true;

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
      'auth/oauth/login' => {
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

class _Google implements GoogleIdentity {
  _Google(this.idTokenValue);
  final String idTokenValue;
  final nonces = <String>[];
  AuthFailure? failure;
  String? code = 'google-code';

  @override
  Future<GoogleCredential> credential(String nonce) async {
    nonces.add(nonce);
    if (failure != null) throw failure!;
    return GoogleCredential(idToken: idTokenValue, serverAuthCode: code);
  }
}

class _Device implements DeviceIdentity {
  @override
  Future<Map<String, Object?>?> describe() async => null;
}

class _GoogleCases implements AuthUseCases {
  Either<AuthFailure, bool> result = right(false);
  final terms = <bool>[];

  @override
  Future<Either<AuthFailure, bool>> biometricAvailable() async => right(false);

  @override
  Future<Either<AuthFailure, bool>> signInWithGoogle({
    required bool termsAccepted,
  }) async {
    terms.add(termsAccepted);
    return result;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
