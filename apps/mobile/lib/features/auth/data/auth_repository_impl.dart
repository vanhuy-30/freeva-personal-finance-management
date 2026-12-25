import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:isolate';

import 'package:cryptography/cryptography.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

import '../../../core/l10n/system_language.dart';
import '../domain/auth_repository.dart';
import '../domain/session_notice.dart';
import 'apple_identity.dart';
import 'auth_api.dart';
import 'authorized_api.dart';
import 'auth_platform.dart';
import 'device_identity.dart';
import 'google_identity.dart';
import '../../server_config/domain/app_limits.dart';
import '../../settings/domain/settings_repository.dart';

@LazySingleton(as: AuthRepository)
class AuthRepositoryImpl implements AuthRepository, AuthorizedApi {
  AuthRepositoryImpl(
    this._api,
    this._vault,
    this._biometrics,
    this._limits, {
    this.settings,
    @ignoreParam DeviceIdentity? device,
    @ignoreParam AppleIdentity? apple,
    @ignoreParam GoogleIdentity? google,
    @ignoreParam String Function()? language,
    @ignoreParam DateTime Function()? clock,
    @ignoreParam Duration? probeTimeout,
  }) : _clock = clock ?? DateTime.now,
       _probeTimeout = probeTimeout ?? offlineProbeTimeout,
       _device = device ?? const PlatformDeviceIdentity(),
       _apple = apple ?? const PlatformAppleIdentity(),
       _google = google ?? const PlatformGoogleIdentity(),
       _language = language ?? systemLanguage;

  /// How long a phone may unlock without reaching the server, counted from
  /// the last time the server confirmed the session.
  static const offlineUnlockWindow = Duration(days: 3);

  /// A clock this far behind the latest time seen is treated as set back.
  static const clockSkewTolerance = Duration(minutes: 5);

  /// How long the unlock check waits before falling back to offline unlock
  /// (only when that is allowed; otherwise the normal 45 s applies).
  static const offlineProbeTimeout = Duration(seconds: 4);

  static const _markPersistGap = Duration(minutes: 15);

  final DateTime Function() _clock;
  final Duration _probeTimeout;

  /// Last time the server confirmed this session (epoch ms). Memory first:
  /// it reaches the vault with the next save that happens anyway, so unlock
  /// and foreground add no storage writes.
  int? _verifiedAtMs;

  bool _endedNaturally = false;
  @override
  bool get sessionEndedNaturally => _endedNaturally;

  /// Latest clock reading seen (epoch ms); never goes down except after a
  /// server-confirmed check heals it.
  int _maxSeenMs = 0;

  final AppleIdentity _apple;
  final GoogleIdentity _google;

  /// The phone's language, sent when an account is created.
  final String Function() _language;
  final SettingsRepository? settings;

  /// Sent with a sign-in so the server keeps one session per phone.
  final DeviceIdentity _device;

  /// `security.pinMaxAttempts` (server config). The app shows the PIN screen
  /// only with config loaded (`ServerConfigBoundary`).
  final AppLimitsSource _limits;
  int get _maxPinAttempts => _limits.requireLimits.pinMaxAttempts;
  final AuthApi _api;
  final AuthVault _vault;
  final DeviceBiometrics _biometrics;
  Map<String, dynamic>? _record;

  Future<Either<AuthFailure, T>> _guard<T>(Future<T> Function() work) async {
    try {
      return right(await work());
    } on AuthFailure catch (failure) {
      return left(failure);
    } catch (_) {
      return left(const AuthFailure(AuthError.storage));
    }
  }

  int get _nowMs => _clock().millisecondsSinceEpoch;

  /// Reads the marks from a stored record (restore) into memory.
  void _adopt(Map<String, dynamic> record) {
    _verifiedAtMs = record['verifiedAt'] as int?;
    _maxSeenMs = record['maxSeenAt'] as int? ?? 0;
  }

  void _touchClock() {
    final now = _nowMs;
    if (now > _maxSeenMs) _maxSeenMs = now;
  }

  /// The server just confirmed the session: start a fresh window and heal a
  /// clock that was once set ahead.
  void _confirmed() {
    _endedNaturally = false;
    _verifiedAtMs = _maxSeenMs = _nowMs;
  }

  /// Offline unlock is allowed only with a recent server check, a live
  /// session and a clock that did not go back. Memory only, no I/O.
  bool _offlineUnlockAllowed() {
    final verified = _verifiedAtMs;
    final expiresAt = _record?['expiresAt'] as String?;
    if (verified == null || expiresAt == null) return false;
    final now = _nowMs;
    if (now < _maxSeenMs - clockSkewTolerance.inMilliseconds) return false;
    final effective = now > _maxSeenMs ? now : _maxSeenMs;
    return effective < DateTime.parse(expiresAt).millisecondsSinceEpoch &&
        effective - verified <= offlineUnlockWindow.inMilliseconds;
  }

  Future<void> _save(Map<String, dynamic> record) async {
    _touchClock();
    final stamped = {
      ...record,
      if (_verifiedAtMs != null) 'verifiedAt': _verifiedAtMs,
      'maxSeenAt': _maxSeenMs,
    };
    await _vault.write(jsonEncode(stamped));
    _record = stamped;
  }

  /// Drops the session. [natural] marks one that simply reached its end date;
  /// [keepFlag] leaves that mark alone (a second call finding nothing left).
  Future<void> _clear({bool natural = false, bool keepFlag = false}) async {
    if (!keepFlag) _endedNaturally = natural;
    await _vault.clearSeenSessions();
    _record = null;
    _verifiedAtMs = null;
    _maxSeenMs = 0;
    await _vault.clear();
  }

  Future<String> _token() async {
    final record = _record;
    if (record == null) {
      await _clear(keepFlag: true);
      throw const AuthFailure(AuthError.expired);
    }
    if (!DateTime.parse(record['expiresAt'] as String).isAfter(_clock())) {
      await _clear(natural: true);
      throw const AuthFailure(AuthError.expired);
    }
    return record['accessToken'] as String;
  }

  Future<Map<String, dynamic>> _authorized(
    String method,
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? headers,
    Duration? timeout,
  }) async {
    final token = await _token();
    try {
      final call = _api.request(
        method,
        path,
        token: token,
        body: body,
        headers: headers,
      );
      final result = await (timeout == null
          ? call
          : call.timeout(
              timeout,
              onTimeout: () => throw const AuthFailure(AuthError.network),
            ));
      // Any good answer proves the session is alive; remembered in memory.
      _verifiedAtMs = _nowMs;
      return result;
    } on AuthFailure catch (failure) {
      if (failure.code == AuthError.expired &&
          _record?['accessToken'] == token) {
        // A 401 on or after the end date is the session simply running out.
        final natural = !DateTime.parse(_record!['expiresAt'] as String)
            .isAfter(_clock());
        await _clear(natural: natural);
      }
      rethrow;
    }
  }

  /// The unlock-time check of the session. A refused (revoked) session still
  /// signs out. With no network it unlocks only inside the offline window.
  Future<void> _confirmSession() async {
    _touchClock();
    final offlineOk = _offlineUnlockAllowed();
    try {
      await _authorized(
        'GET',
        'sessions',
        timeout: offlineOk ? _probeTimeout : null,
      );
      final stored = _record?['verifiedAt'] as int?;
      _confirmed();
      // Skip the storage write when the stored mark is already about right;
      // a stale stored mark only shortens the offline window.
      if (stored == null ||
          (_verifiedAtMs! - stored).abs() > _markPersistGap.inMilliseconds) {
        await _save(_record!);
      }
    } on AuthFailure catch (failure) {
      if (failure.code != AuthError.network) rethrow;
      if (!offlineOk) throw const AuthFailure(AuthError.offlineRequired);
    }
  }

  @override
  Future<Either<AuthFailure, Map<String, dynamic>>> request(
    String method,
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? headers,
  }) => _guard(() => _authorized(method, path, body: body, headers: headers));

  @override
  Future<Either<AuthFailure, AuthStage>> restore() => _guard(() async {
    final stored = await _vault.read();
    if (stored == null) return AuthStage.signedOut;
    _record = jsonDecode(stored) as Map<String, dynamic>;
    _adopt(_record!);
    _touchClock();
    await _token();
    return AuthStage.locked;
  });
  @override
  Future<Either<AuthFailure, bool>> signInWithApple({
    required bool termsAccepted,
  }) => _signInWithProvider('apple', termsAccepted, _identifyApple);

  Future<(String, Map<String, dynamic>)> _identifyApple(String nonce) async {
    final apple = await _apple.credential(nonce);
    return (
      apple.idToken,
      <String, dynamic>{
        if (apple.authorizationCode case final code?) 'authorizationCode': code,
      },
    );
  }

  @override
  Future<Either<AuthFailure, bool>> signInWithGoogle({
    required bool termsAccepted,
  }) => _signInWithProvider('google', termsAccepted, _identifyGoogle);

  Future<(String, Map<String, dynamic>)> _identifyGoogle(String nonce) async {
    final google = await _google.credential(nonce);
    return (
      google.idToken,
      <String, dynamic>{
        if (google.serverAuthCode case final code?) 'authorizationCode': code,
      },
    );
  }

  /// The shared OAuth flow (BE-P1-003): ask the server for a challenge, let
  /// [identify] get the provider's ID token for its nonce (plus any extra
  /// fields for the login body), then trade the token for a session.
  Future<Either<AuthFailure, bool>> _signInWithProvider(
    String provider,
    bool termsAccepted,
    Future<(String, Map<String, dynamic>)> Function(String nonce) identify, {
    String? expectedEmail,
  }) => _guard(() async {
    final challenge = await _api.request(
      'POST',
      'auth/oauth/challenges',
      body: {'provider': provider},
    );
    final challengeToken = challenge['challengeToken'];
    final nonce = challenge['nonce'];
    if (challengeToken is! String || nonce is! String) {
      throw const AuthFailure(AuthError.unavailable);
    }
    final (idToken, extra) = await identify(nonce);
    final email = idTokenEmail(idToken);
    if (expectedEmail != null && email != null && email != expectedEmail) {
      throw const AuthFailure(AuthError.otherAccount);
    }
    final device = await _device.describe();
    final result = await _api.request(
      'POST',
      'auth/oauth/login',
      body: {
        'provider': provider,
        'challengeToken': challengeToken,
        'idToken': idToken,
        if (termsAccepted) 'termsAccepted': true,
        'locale': await _shownLanguage(),
        if (device != null) 'device': device,
        ...extra,
      },
    );
    _checkSession(result);
    _confirmed();
    await _save({
      'accessToken': result['accessToken'],
      'tokenType': result['tokenType'],
      'expiresAt': result['expiresAt'],
      'sessionId': result['sessionId'],
      'attempts': 0,
      'biometrics': false,
      // Shown (masked) on Cá nhân; may be an Apple relay address.
      'email': email,
      'provider': provider,
    });
    return result['created'] == true;
  });

  /// What a new account gets: the language on screen.
  Future<String> _shownLanguage() async {
    final stored = await settings?.load();
    return stored?.fold((_) => null, (p) => p.language) ?? _language();
  }

  /// A session answer the app can use, else [AuthError.unavailable].
  static void _checkSession(Map<String, dynamic> result) {
    final token = result['accessToken'];
    if (result['tokenType'] != 'Bearer' ||
        token is! String ||
        !RegExp(r'^[a-f0-9]{64}$').hasMatch(token)) {
      throw const AuthFailure(AuthError.unavailable);
    }
    DateTime.parse(result['expiresAt'] as String);
  }

  @override
  Future<Either<AuthFailure, Unit>> submit(
    AuthAction action,
    Map<String, String> fields,
  ) => _guard(() async {
    final path = switch (action) {
      AuthAction.login => 'login',
      AuthAction.register => 'register',
      AuthAction.requestVerification => 'email-verifications',
      AuthAction.verifyEmail => 'verify-email',
      AuthAction.requestReset => 'password-resets',
      AuthAction.checkReset => 'reset-password/check',
      AuthAction.resetPassword => 'reset-password',
    };
    final body = <String, dynamic>{...fields};
    if (action == AuthAction.register) {
      body['termsAccepted'] = true;
      body['locale'] = await _shownLanguage();
    }
    if (action == AuthAction.login) {
      final device = await _device.describe();
      if (device != null) body['device'] = device;
    }
    final result = await _api.request('POST', 'auth/$path', body: body);
    if (action == AuthAction.login) {
      _checkSession(result);
      _confirmed();
      await _save({
        ...result,
        'attempts': 0,
        'biometrics': false,
        // Shown (masked) on Cá nhân; the profile API never returns it.
        'email': fields['email'],
      });
      _keepPasswordCheck(fields['password']);
    }
    if (action == AuthAction.resetPassword) await _clear();
    return unit;
  });
  Future<void>? _storingCheck;

  /// Done once the password check of the last sign-in is on the phone.
  @visibleForTesting
  Future<void> get passwordCheckStored => _storingCheck ?? Future.value();

  /// Keeps a hash of [password] for the offline lock screen. In the
  /// background: the slow hash must not hold up signing in.
  void _keepPasswordCheck(String? password) {
    final token = _record?['accessToken'];
    if (password == null || token == null) return;
    _storingCheck = () async {
      try {
        final (salt, hash) = await _secretCheck(password);
        // Signed out, signed in again or a PIN was set meanwhile.
        if (_record?['accessToken'] != token || _record!['pinHash'] != null) {
          return;
        }
        // Not through [_save]: its late assignment could bring back a record
        // cleared during the write.
        final next = {..._record!, 'passwordSalt': salt, 'passwordHash': hash};
        _record = next;
        await _vault.write(jsonEncode(next));
      } on Object {
        // Offline sign-in then needs the network once more.
      }
    }();
  }

  Future<String> _hash(String secret, String salt) =>
      Isolate.run(() => derivePinHash(secret, salt));

  /// A fresh salt and the slow hash of a PIN or password.
  Future<(String, String)> _secretCheck(String secret) async {
    final random = Random.secure();
    final salt = base64Encode(List.generate(32, (_) => random.nextInt(256)));
    return (salt, await _hash(secret, salt));
  }

  @override
  Future<Either<AuthFailure, Unit>> setupPin(
    String pin,
    bool biometrics,
    String reason,
  ) => _guard(() async {
    await _token();
    if (!RegExp(r'^\d{6}$').hasMatch(pin) || _record!['pinHash'] != null) {
      throw const AuthFailure(AuthError.invalidInput);
    }
    if (biometrics &&
        (!await _biometrics.available() ||
            !await _biometrics.authenticate(reason))) {
      throw const AuthFailure(AuthError.unavailable);
    }
    final (salt, hash) = await _secretCheck(pin);
    await _authorized('GET', 'sessions');
    // The PIN takes the password's place on the lock screen.
    await _save({
      ..._record!
        ..remove('passwordSalt')
        ..remove('passwordHash'),
      'salt': salt,
      'pinHash': hash,
      'biometrics': biometrics,
    });
    return unit;
  });
  @override
  Future<Either<AuthFailure, bool>> pinSet() =>
      _guard(() async => _record?['pinHash'] != null);
  @override
  Future<Either<AuthFailure, Unit>> unlockPin(String pin) => _guard(() async {
    await _token();
    await _checkPin(pin);
    await _confirmSession();
    return unit;
  });

  Future<void> _checkPin(String pin) =>
      _checkSecret(pin, 'salt', 'pinHash', AuthError.wrongPin);

  /// Counts the attempt before the slow hash, so killing the app cannot reset
  /// it; the last allowed miss signs the device out.
  Future<void> _checkSecret(
    String secret,
    String saltKey,
    String hashKey,
    AuthError wrong,
  ) async {
    final attempts = (_record!['attempts'] as int) + 1;
    await _save({..._record!, 'attempts': attempts});
    if (attempts > _maxPinAttempts) {
      await _clear();
      throw const AuthFailure(AuthError.expired);
    }
    final actual = await _hash(secret, _record![saltKey] as String);
    final expected = _record![hashKey] as String;
    var difference = actual.length ^ expected.length;
    for (var i = 0; i < actual.length && i < expected.length; i++) {
      difference |= actual.codeUnitAt(i) ^ expected.codeUnitAt(i);
    }
    if (difference != 0) {
      if (attempts >= _maxPinAttempts) {
        await _clear();
        throw const AuthFailure(AuthError.expired);
      }
      throw AuthFailure(wrong);
    }
    await _save({..._record!, 'attempts': 0});
  }

  @override
  Future<Either<AuthFailure, bool>> reauthenticate({
    String? password,
    String reason = '',
  }) async {
    final record = _record;
    if (record == null) return left(const AuthFailure(AuthError.expired));
    final email = record['email'] as String?;
    final provider = record['provider'] as String?;
    final Either<AuthFailure, Object> result;
    if (provider != null) {
      result = await _signInWithProvider(
        provider,
        false,
        provider == 'apple' ? _identifyApple : _identifyGoogle,
        expectedEmail: email,
      );
    } else if (email == null || password == null || password.isEmpty) {
      return left(const AuthFailure(AuthError.invalidInput));
    } else {
      result = await submit(AuthAction.login, {
        'email': email,
        'password': password,
      });
    }
    return result.fold(
      (failure) async => failure.code == AuthError.network
          ? await _unlockOffline(password, reason)
          : left(failure),
      (_) async => right(true),
    );
  }

  /// Same window as offline PIN unlock. Records from before the password
  /// check was kept need the network once.
  Future<Either<AuthFailure, bool>> _unlockOffline(
    String? password,
    String reason,
  ) => _guard(() async {
    await _token();
    _touchClock();
    if (!_offlineUnlockAllowed()) {
      throw const AuthFailure(AuthError.offlineRequired);
    }
    if (_record!['provider'] != null) {
      if (!await _biometrics.authenticateOwner(reason)) {
        throw const AuthFailure(AuthError.cancelled);
      }
    } else {
      if (_record!['passwordHash'] == null) {
        throw const AuthFailure(AuthError.offlineRequired);
      }
      await _checkSecret(
        password!,
        'passwordSalt',
        'passwordHash',
        AuthError.credentials,
      );
    }
    return false;
  });

  @override
  Future<Either<AuthFailure, String?>> signInProvider() =>
      _guard(() async => _record?['provider'] as String?);

  @override
  Future<Either<AuthFailure, Unit>> changePin(String oldPin, String newPin) =>
      _guard(() async {
        await _token();
        if (!RegExp(r'^\d{6}$').hasMatch(newPin) ||
            _record!['pinHash'] == null) {
          throw const AuthFailure(AuthError.invalidInput);
        }
        await _checkPin(oldPin);
        final (salt, hash) = await _secretCheck(newPin);
        await _save({..._record!, 'salt': salt, 'pinHash': hash});
        return unit;
      });

  @override
  Future<Either<AuthFailure, Unit>> changePassword(
    String current,
    String next,
  ) => _guard(() async {
    await _authorized(
      'POST',
      'auth/change-password',
      body: {'currentPassword': current, 'newPassword': next},
    );
    if (_record != null && _record!['pinHash'] == null) {
      // The old password must stop working at once.
      await _save({..._record!..remove('passwordHash')});
      _keepPasswordCheck(next);
    }
    return unit;
  });

  @override
  Future<Either<AuthFailure, Unit>> revokeOthers() => _guard(() async {
    for (final session in await _loadSessions()) {
      if (session.current) continue;
      await _authorized(
        'DELETE',
        'sessions/${Uri.encodeComponent(session.id)}',
      );
    }
    return unit;
  });

  @override
  Future<Either<AuthFailure, Unit>> unlockBiometric(String reason) =>
      _guard(() async {
        await _token();
        if (_record!['biometrics'] != true ||
            (_record!['attempts'] as int) >= _maxPinAttempts ||
            !await _biometrics.available() ||
            !await _biometrics.authenticate(reason)) {
          throw const AuthFailure(AuthError.unavailable);
        }
        await _confirmSession();
        return unit;
      });
  @override
  Future<Either<AuthFailure, bool>> biometricAvailable() => _guard(
    () async =>
        await _biometrics.available() &&
        (_record?['pinHash'] == null || _record?['biometrics'] == true),
  );
  @override
  Future<Either<AuthFailure, bool>> biometricHardware() =>
      _guard(_biometrics.available);
  @override
  Future<Either<AuthFailure, String?>> accountEmail() =>
      _guard(() async => _record?['email'] as String?);

  @override
  Future<Either<AuthFailure, Unit>> rememberName(String? name) =>
      _guard(() async {
        final record = _record;
        if (record == null) return unit;
        final trimmed = name?.trim();
        final next = {...record}..remove('name');
        if (trimmed != null && trimmed.isNotEmpty) next['name'] = trimmed;
        if (next['name'] != record['name']) await _save(next);
        return unit;
      });

  @override
  Future<Either<AuthFailure, String?>> savedName() =>
      _guard(() async => _record?['name'] as String?);

  @override
  Future<Either<AuthFailure, bool>> biometricEnabled() =>
      _guard(() async => _record?['biometrics'] == true);
  @override
  Future<Either<AuthFailure, Unit>> setBiometricEnabled(
    bool enabled,
    String reason,
  ) => _guard(() async {
    await _token();
    if (_record!['pinHash'] == null) {
      throw const AuthFailure(AuthError.invalidInput);
    }
    if (enabled &&
        (!await _biometrics.available() ||
            !await _biometrics.authenticate(reason))) {
      throw const AuthFailure(AuthError.unavailable);
    }
    await _save({..._record!, 'biometrics': enabled});
    return unit;
  });
  @override
  Future<Either<AuthFailure, List<AuthSession>>> sessions() =>
      _guard(_loadSessions);

  @override
  Future<Either<AuthFailure, SessionNoticeDecision>> observeSessions() =>
      _guard(() async {
        final sessions = await _loadSessions();
        final seen = await _readSeen();
        final decision = decideSessionNotice(
          seenIds: seen,
          sessions: [
            for (final session in sessions)
              (id: session.id, current: session.current),
          ],
        );
        await _vault.writeSeenSessions(jsonEncode(decision.seenIds));
        return decision;
      });

  Future<List<AuthSession>> _loadSessions() async {
    final response = await _authorized('GET', 'sessions');
    return (response['sessions'] as List)
        .map(
          (s) => AuthSession(
            s['id'] as String,
            DateTime.parse(s['createdAt'] as String),
            DateTime.parse(s['expiresAt'] as String),
            s['current'] as bool,
            lastUsedAt: switch (s['lastUsedAt']) {
              final String at => DateTime.parse(at),
              _ => null,
            },
            deviceName: s['deviceName'] as String?,
            platform: s['platform'] as String?,
            osVersion: s['osVersion'] as String?,
          ),
        )
        .toList();
  }

  Future<List<String>> _readSeen() async {
    final raw = await _vault.readSeenSessions();
    if (raw == null || raw.isEmpty) return const [];
    final decoded = jsonDecode(raw);
    if (decoded is! List || decoded.any((item) => item is! String)) {
      throw const AuthFailure(AuthError.storage);
    }
    return List<String>.from(decoded);
  }

  @override
  Future<Either<AuthFailure, Unit>> revoke(String? id) => _guard(() async {
    await _authorized(
      'DELETE',
      id == null ? 'sessions' : 'sessions/${Uri.encodeComponent(id)}',
    );
    if (id == null || id == _record?['sessionId']) await _clear();
    return unit;
  });
  @override
  Future<Either<AuthFailure, Unit>> logout() => _guard(() async {
    await _authorized('POST', 'auth/logout');
    await _clear();
    return unit;
  });
  @override
  Future<Either<AuthFailure, Unit>> forgetDevice() => _guard(() async {
    await _clear();
    return unit;
  });

  @override
  Future<Either<AuthFailure, String>> exportAccount({String? password}) =>
      _guard(() async {
        final token = await _token();
        try {
          return await _api.requestText(
            'POST',
            'account/export',
            token: token,
            body: {if (password != null) 'password': password},
          );
        } on AuthFailure catch (failure) {
          if (failure.code == AuthError.expired &&
              _record?['accessToken'] == token) {
            await _clear();
          }
          rethrow;
        }
      });
  @override
  Future<Either<AuthFailure, List<int>>> exportTransactionsCsv(String query) =>
      _guard(() async {
        final token = await _token();
        try {
          return await _api.requestBytes(
            'GET',
            'transactions/export.csv${query.isEmpty ? '' : '?$query'}',
            token: token,
          );
        } on AuthFailure catch (failure) {
          if (failure.code == AuthError.expired &&
              _record?['accessToken'] == token) {
            await _clear();
          }
          rethrow;
        }
      });
  @override
  Future<Either<AuthFailure, Unit>> deleteAccount({String? password}) =>
      _guard(() async {
        await _authorized(
          'DELETE',
          'account',
          body: {if (password != null) 'password': password},
        );
        await _clear();
        return unit;
      });
}

// Keep the KDF off the UI isolate so the privacy cover remains responsive.
Future<String> derivePinHash(String pin, String salt) async {
  final key =
      await Pbkdf2(
        macAlgorithm: Hmac.sha256(),
        iterations: 600000,
        bits: 256,
      ).deriveKey(
        secretKey: SecretKey(utf8.encode(pin)),
        nonce: base64Decode(salt),
      );
  return base64Encode(await key.extractBytes());
}

/// The `email` claim of an Apple or Google ID token, read without checking the
/// signature (the server already did); null when absent or unreadable. Only
/// for showing on Cá nhân.
String? idTokenEmail(String idToken) {
  try {
    final parts = idToken.split('.');
    if (parts.length != 3) return null;
    final payload = utf8.decode(
      base64Url.decode(base64Url.normalize(parts[1])),
    );
    final email = (jsonDecode(payload) as Map<String, dynamic>)['email'];
    return email is String && email.isNotEmpty ? email.toLowerCase() : null;
  } on Object {
    return null;
  }
}
