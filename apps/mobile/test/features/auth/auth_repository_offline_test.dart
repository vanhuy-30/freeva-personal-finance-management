// Every PIN or password check runs the real 600k-round KDF, which can pass the
// default 30s timeout on a busy CI runner.
@Timeout(Duration(minutes: 2))
library;

import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/auth/data/auth_repository_impl.dart';
import 'package:mobile/features/auth/domain/auth_repository.dart';

import '../../support/server_config_fixture.dart';
import 'fakes.dart';

/// Offline unlock: 3-day window, hard session expiry, clock-rollback guard.
void main() {
  late MemoryVault vault;
  late FakeApi api;
  late FakeBiometrics biometrics;
  late DateTime now;
  late AuthRepositoryImpl repository;

  AuthRepositoryImpl build() => AuthRepositoryImpl(
    api,
    vault,
    biometrics,
    testServerConfigModel(),
    clock: () => now,
    probeTimeout: const Duration(milliseconds: 50),
  );

  setUp(() {
    vault = MemoryVault();
    api = FakeApi();
    biometrics = FakeBiometrics();
    now = DateTime.now();
    repository = build();
  });

  Future<void> signInWithPin({bool bio = false}) async {
    expect(
      (await repository.submit(AuthAction.login, {
        'email': 'user@example.com',
        'password': 'password long enough',
      })).isRight(),
      true,
    );
    expect(
      (await repository.setupPin('123456', bio, 'unlock')).isRight(),
      true,
    );
  }

  /// A fresh process: new repository over the same vault, session restored.
  Future<AuthRepositoryImpl> restart() async {
    final next = build();
    await next.restore();
    return next;
  }

  Map<String, dynamic> record() =>
      jsonDecode(vault.value!) as Map<String, dynamic>;

  AuthError? code<T>(dynamic result) =>
      (result as dynamic).fold((f) => f.code as AuthError?, (_) => null);

  void goOffline() => api.failure = const AuthFailure(AuthError.network);

  test('online unlock stamps verifiedAt and maxSeenAt on the record', () async {
    await signInWithPin();
    now = now.add(const Duration(hours: 5));
    final next = await restart();
    expect((await next.unlockPin('123456')).isRight(), true);
    final stored = record();
    expect(stored['verifiedAt'], now.millisecondsSinceEpoch);
    expect(stored['maxSeenAt'], now.millisecondsSinceEpoch);
  });

  test('offline within 3 days unlocks with PIN and with biometrics', () async {
    await signInWithPin(bio: true);
    now = now.add(const Duration(days: 2, hours: 23));
    goOffline();
    final next = await restart();
    expect((await next.unlockPin('123456')).isRight(), true);
    expect((await next.unlockBiometric('unlock')).isRight(), true);
  });

  test(
    'exactly 3 days still unlocks; one second more needs the network',
    () async {
      await signInWithPin();
      final verified = record()['verifiedAt'] as int;
      goOffline();
      now = DateTime.fromMillisecondsSinceEpoch(verified)
          .add(const Duration(days: 3));
      expect((await (await restart()).unlockPin('123456')).isRight(), true);
      now = now.add(const Duration(seconds: 1));
      final next = await restart();
      expect(code(await next.unlockPin('123456')), AuthError.offlineRequired);
      // Still signed in with the PIN, not a failed attempt beyond the check.
      expect(vault.value, isNotNull);
      expect(record()['attempts'], 0);
    },
  );

  test('a session past expiresAt is the existing hard expiry', () async {
    await signInWithPin();
    now = now.add(const Duration(days: 8));
    goOffline();
    final next = build();
    expect(code(await next.restore()), AuthError.expired);
    expect(vault.value, isNull);
  });

  test('a record from before this change needs the network once', () async {
    await signInWithPin();
    final stored = record()
      ..remove('verifiedAt')
      ..remove('maxSeenAt');
    vault.value = jsonEncode(stored);
    goOffline();
    final next = await restart();
    expect(code(await next.unlockPin('123456')), AuthError.offlineRequired);
    expect(vault.value, isNotNull);
    api.failure = null;
    expect((await next.unlockPin('123456')).isRight(), true);
    expect(record()['verifiedAt'], now.millisecondsSinceEpoch);
    expect(record()['maxSeenAt'], now.millisecondsSinceEpoch);
  });

  test(
    'the clock moved back past 5 minutes counts as expired offline',
    () async {
      await signInWithPin();
      now = now.add(const Duration(hours: 1));
      final seen = await restart();
      expect((await seen.unlockPin('123456')).isRight(), true); // maxSeen = +1h
      goOffline();
      final seenAt = now;
      now = seenAt.subtract(const Duration(minutes: 6));
      expect(
        code(await (await restart()).unlockPin('123456')),
        AuthError.offlineRequired,
      );
      // Inside the tolerance it is only clock noise.
      now = seenAt.subtract(const Duration(minutes: 4));
      expect((await (await restart()).unlockPin('123456')).isRight(), true);
    },
  );

  test(
    'after a rollback the network check resets the marks to the clock',
    () async {
      await signInWithPin();
      now = now.add(const Duration(hours: 1));
      await (await restart()).unlockPin('123456');
      now = now.subtract(const Duration(hours: 1, minutes: 30));
      final next = await restart();
      expect((await next.unlockPin('123456')).isRight(), true); // online
      expect(record()['verifiedAt'], now.millisecondsSinceEpoch);
      expect(record()['maxSeenAt'], now.millisecondsSinceEpoch);
    },
  );

  test(
    'a hanging network falls back fast only when offline is allowed',
    () async {
      await signInWithPin();
      final eligible = await restart();
      api.pending = Completer<void>().future; // never answers
      expect((await eligible.unlockPin('123456')).isRight(), true);
      now = now.add(const Duration(days: 4)); // past the window, session alive
      final stale = await restart();
      // Out of the window there is no short probe: a slow answer is awaited.
      api.pending = Future<void>.delayed(const Duration(milliseconds: 200));
      expect((await stale.unlockPin('123456')).isRight(), true);
    },
  );

  test('a wrong PIN offline is wrongPin, never a network error', () async {
    await signInWithPin();
    goOffline();
    final next = await restart();
    expect(code(await next.unlockPin('000000')), AuthError.wrongPin);
    expect(record()['attempts'], 1);
  });

  test(
    'a good response advances verifiedAt in memory without writing',
    () async {
      await signInWithPin();
      final next = await restart();
      final writes = vault.writes;
      now = now.add(const Duration(hours: 2));
      await next.request('GET', 'profile');
      expect(vault.writes, writes);
      // The mark rides along with the next save, e.g. the next unlock attempt.
      await next.unlockPin('123456');
      expect(record()['verifiedAt'], now.millisecondsSinceEpoch);
    },
  );

  group('MOB-P6-023 a phone without a PIN, offline', () {
    const password = 'password long enough';

    Future<void> signIn() async {
      expect(
        (await repository.submit(AuthAction.login, {
          'email': 'user@example.com',
          'password': password,
        })).isRight(),
        true,
      );
      await repository.passwordCheckStored;
    }

    bool? online(dynamic result) =>
        (result as dynamic).fold((_) => null, (bool value) => value) as bool?;

    test('the password is checked on the phone, inside the window', () async {
      await signIn();
      expect(vault.value, isNot(contains(password)));
      now = now.add(const Duration(days: 2));
      goOffline();
      final next = await restart();
      final wrong = await next.reauthenticate(password: 'not the password');
      expect(code(wrong), AuthError.credentials);
      expect(record()['attempts'], 1);
      expect(online(await next.reauthenticate(password: password)), false);
      expect(record()['attempts'], 0);
    });

    test('with a network the server still decides', () async {
      await signIn();
      final next = await restart();
      api.failure = const AuthFailure(AuthError.credentials);
      expect(
        code(await next.reauthenticate(password: password)),
        AuthError.credentials,
      );
      api.failure = null;
      expect(online(await next.reauthenticate(password: password)), true);
    });

    test('past the window it needs the network and stays signed in', () async {
      await signIn();
      goOffline();
      now = now.add(const Duration(days: 4));
      final next = await restart();
      expect(
        code(await next.reauthenticate(password: password)),
        AuthError.offlineRequired,
      );
      expect(vault.value, isNotNull);
    });

    test('too many wrong passwords sign the phone out, like a PIN', () async {
      await signIn();
      goOffline();
      final next = await restart();
      final max = testLimits().pinMaxAttempts;
      for (var i = 1; i < max; i++) {
        await next.reauthenticate(password: 'guess $i');
      }
      expect(
        code(await next.reauthenticate(password: 'last guess')),
        AuthError.expired,
      );
      expect(vault.value, isNull);
    });

    test('a PIN replaces the stored password check', () async {
      await signIn();
      await repository.setupPin('123456', false, 'unlock');
      expect(record(), isNot(contains('passwordHash')));
    });

    test('a changed password is the one checked offline', () async {
      await signIn();
      await repository.changePassword(password, 'a newer password 2');
      await repository.passwordCheckStored;
      goOffline();
      final next = await restart();
      expect(
        code(await next.reauthenticate(password: password)),
        AuthError.credentials,
      );
      expect(
        online(await next.reauthenticate(password: 'a newer password 2')),
        false,
      );
    });

    test('Apple and Google accounts use the phone\'s own lock', () async {
      await signIn();
      vault.value = jsonEncode({...record(), 'provider': 'apple'});
      goOffline();
      final next = await restart();
      biometrics.ownerAccepted = false;
      expect(
        code(await next.reauthenticate(reason: 'why')),
        AuthError.cancelled,
      );
      biometrics.ownerAccepted = true;
      expect(online(await next.reauthenticate(reason: 'why')), false);
      expect(biometrics.ownerReason, 'why');
    });
  });
}
