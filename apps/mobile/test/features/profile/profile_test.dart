import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/time/device_time_zone.dart';
import 'package:mobile/features/auth/data/auth_repository_impl.dart';
import 'package:mobile/features/auth/domain/auth_repository.dart';
import 'package:mobile/features/auth/domain/auth_use_cases.dart';
import 'package:mobile/features/auth/presentation/viewmodels/auth_view_model.dart';
import 'package:mobile/features/onboarding/domain/onboarding_answers.dart';
import 'package:mobile/features/profile/data/profile_repository_impl.dart';
import 'package:mobile/features/profile/domain/declared_income.dart';
import 'package:mobile/features/profile/domain/profile.dart';
import 'package:mobile/features/profile/domain/profile_use_cases.dart';
import 'package:mobile/features/profile/presentation/viewmodels/profile_view_model.dart';

import '../auth/fakes.dart';
import 'fakes.dart';
import '../../support/server_config_fixture.dart';

void main() {
  test(
    'use case accepts days 1 and 28, rejects invalid fields without writes',
    () async {
      final repo = MemoryProfiles();
      final cases = ProfileUseCases(repo, testServerConfigModel());
      final options = (await repo.options()).getOrElse(
        () => throw StateError('options'),
      );
      for (final profile in [
        initial.copyWith(fiscalDay: 0),
        initial.copyWith(fiscalDay: 29),
        initial.copyWith(locale: 'fr'),
        initial.copyWith(currency: 'XXX'),
        initial.copyWith(timezone: '+07:00'),
      ]) {
        expect((await cases.save(profile, options)).isLeft(), true);
      }
      expect(repo.saves, 0);
      expect((await cases.save(initial, options)).isRight(), true);
      expect(
        (await cases.save(initial.copyWith(fiscalDay: 28), options)).isRight(),
        true,
      );
    },
  );
  test(
    'repository reads the display currency and PUTs null to clear it',
    () async {
      final api = Transport();
      final repo = ProfileRepositoryImpl(api);
      api.response = {
        'locale': 'vi',
        'defaultCurrencyCode': 'VND',
        'timezone': 'UTC',
        'fiscalMonthStartDay': 1,
        'version': 1,
        'displayCurrencyCode': 'USD',
      };
      expect(
        (await repo.load())
            .getOrElse(() => throw StateError(''))
            .displayCurrency,
        'USD',
      );
      api.response['displayCurrencyCode'] = null;
      expect(
        (await repo.load())
            .getOrElse(() => throw StateError(''))
            .displayCurrency,
        isNull,
      );
      api.response['displayCurrencyCode'] = 'usd';
      expect(
        (await repo.load())
            .getOrElse(() => throw StateError(''))
            .displayCurrency,
        isNull,
      );
      expect((await repo.saveDisplayCurrency(null)).isRight(), isTrue);
      expect(api.body, {'currencyCode': null});
      // The profile PUT never carries the display currency.
      expect((await repo.save(initial)).isRight(), isTrue);
      expect(api.body!.containsKey('displayCurrencyCode'), isFalse);
    },
  );
  test(
    'repository serializes integer day/version and rejects malformed response',
    () async {
      final api = Transport();
      final repo = ProfileRepositoryImpl(api);
      api.response = {
        'locale': 'en',
        'defaultCurrencyCode': 'USD',
        'timezone': 'UTC',
        'fiscalMonthStartDay': 28,
        'version': 2,
      };
      expect((await repo.save(initial)).isRight(), true);
      expect(api.body!['fiscalMonthStartDay'], isA<int>());
      expect(api.body!['version'], 1);
      api.response['fiscalMonthStartDay'] = 0;
      expect((await repo.load()).isLeft(), true);
      api.failure = const AuthFailure(AuthError.expired);
      expect(
        (await repo.load()).fold((e) => e.code, (_) => null),
        AuthError.expired,
      );
    },
  );
  test(
    'repository reads the confirmed state: date, null, or unknown',
    () async {
      final api = Transport();
      final repo = ProfileRepositoryImpl(api);
      final base = {
        'locale': 'vi',
        'defaultCurrencyCode': 'VND',
        'timezone': 'UTC',
        'fiscalMonthStartDay': 1,
        'version': 1,
      };
      Future<bool?> read(Map<String, dynamic> json) async {
        api.response = json;
        return (await repo.load())
            .getOrElse(() => throw StateError(''))
            .emailVerified;
      }

      expect(
        await read({...base, 'emailVerifiedAt': '2026-11-27T03:00:00.000Z'}),
        true,
      );
      expect(await read({...base, 'emailVerifiedAt': null}), false);
      // An older server sends nothing: unknown, so the screen shows no claim.
      expect(await read(base), isNull);
    },
  );

  test('declared income goes out as a band, can be set or cleared, and is read '
      'back with its midpoint', () async {
    final api = Transport();
    final repo = ProfileRepositoryImpl(api);
    final cases = ProfileUseCases(repo, testServerConfigModel());
    final band = DeclaredIncome(
      minMinor: BigInt.from(10000000),
      maxMinor: BigInt.from(20000000),
    );
    expect(band.midpointMinor, BigInt.from(15000000));
    expect(
      (await cases.saveOnboarding(OnboardingAnswers(declaredIncome: band)))
          .isRight(),
      true,
    );
    expect(api.body, {
      'declaredIncome': {'minMinor': '10000000', 'maxMinor': '20000000'},
    });
    api.method = null;
    expect(
      (await cases.saveOnboarding(
        OnboardingAnswers(
          declaredIncome: DeclaredIncome(minMinor: BigInt.zero),
        ),
      )).isLeft(),
      true,
    );
    expect(api.method, isNull);
    final top = DeclaredIncome(minMinor: BigInt.from(40000000));
    expect(top.midpointMinor, BigInt.from(50000000));
    expect((await cases.saveDeclaredIncome(top)).isRight(), true);
    expect(api.method, 'PUT');
    expect(api.path, 'profile/declared-income');
    expect(api.body, {
      'declaredIncome': {'minMinor': '40000000', 'maxMinor': null},
    });
    expect((await cases.saveDeclaredIncome(null)).isRight(), true);
    expect(api.body, {'declaredIncome': null});
    api.response = {
      'locale': 'vi',
      'defaultCurrencyCode': 'VND',
      'timezone': 'UTC',
      'fiscalMonthStartDay': 1,
      'version': 1,
      'goals': ['save'],
      'declaredIncome': {
        'minMinor': '0',
        'maxMinor': '5000000',
        'midpointMinor': '2500000',
      },
    };
    final loaded = (await repo.load()).getOrElse(() => throw StateError('x'));
    expect(loaded.declaredIncome!.maxMinor, BigInt.from(5000000));
    // An older server sends no currency.
    expect(loaded.declaredIncome!.currencyCode, isNull);
    expect(loaded.declaredIncome!.midpointMinor, BigInt.from(2500000));
    api.response = {
      ...api.response,
      'declaredIncome': {'minMinor': 'abc', 'maxMinor': null},
    };
    final bad = (await repo.load()).getOrElse(() => throw StateError('x'));
    expect(bad.declaredIncome, isNull);
  });
  test('MOB-P6-005 declared income keeps its currency; onboarding sends the '
      'picked currency', () async {
    final income = DeclaredIncome.fromJson({
      'minMinor': '100000',
      'maxMinor': '250000',
      'midpointMinor': '175000',
      'currencyCode': 'USD',
    })!;
    expect(income.currencyCode, 'USD');
    // The currency is the server's to set, never sent back with the band.
    expect(income.toJson(), {'minMinor': '100000', 'maxMinor': '250000'});
    expect(const OnboardingAnswers(currencyCode: 'USD').isEmpty, false);
    expect(const OnboardingAnswers(currencyCode: 'USD').toJson(), {
      'currencyCode': 'USD',
    });
    final api = Transport();
    final cases = ProfileUseCases(
      ProfileRepositoryImpl(api),
      testServerConfigModel(),
    );
    expect(
      (await cases.saveOnboarding(
        OnboardingAnswers(currencyCode: 'USD', declaredIncome: income),
      )).isRight(),
      true,
    );
    expect(api.body, {
      'currencyCode': 'USD',
      'declaredIncome': {'minMinor': '100000', 'maxMinor': '250000'},
    });
    api.method = null;
    // Only a currency the server lists.
    expect(
      (await cases.saveOnboarding(const OnboardingAnswers(currencyCode: 'GBP')))
          .isLeft(),
      true,
    );
    expect(api.method, isNull);
  });
  test('MOB-P6-005 declared income counts only in its own currency', () {
    const base = Profile(
      locale: 'vi',
      currency: 'VND',
      timezone: 'UTC',
      fiscalDay: 1,
      version: 1,
    );
    DeclaredIncome band(String? code) => DeclaredIncome(
      minMinor: BigInt.from(10000000),
      maxMinor: BigInt.from(20000000),
      currencyCode: code,
    );
    expect(base.incomeMidpointIn('VND'), isNull);
    expect(
      base.withDeclaredIncome(band('VND')).incomeMidpointIn('VND'),
      BigInt.from(15000000),
    );
    // An older server sends no currency: the profile currency.
    expect(
      base.withDeclaredIncome(band(null)).incomeMidpointIn('VND'),
      BigInt.from(15000000),
    );
    expect(
      base.withDeclaredIncome(band('VND')).incomeMidpointIn('USD'),
      isNull,
    );
    final moved = base.withDeclaredIncome(band('USD'));
    expect(moved.incomeMidpointIn('VND'), isNull);
    expect(moved.incomeMidpointIn('USD'), BigInt.from(15000000));
    expect(moved.declaredIncomeCurrency, 'USD');
  });
  test('bands come from the configured bounds', () {
    final bands = incomeBandsFrom([
      BigInt.from(5000000),
      BigInt.from(10000000),
      BigInt.from(10000000),
    ]);
    expect(bands.length, 3);
    expect(bands.first.minMinor, BigInt.zero);
    expect(bands.last.maxMinor, isNull);
    expect(bands.last.minMinor, BigInt.from(10000000));
  });
  test(
    'onboarding answers go out as a PATCH with only the set parts',
    () async {
      final api = Transport();
      final repo = ProfileRepositoryImpl(api);
      final cases = ProfileUseCases(repo, testServerConfigModel());
      expect(
        (await cases.saveOnboarding(
          const OnboardingAnswers(
            goals: [OnboardingGoal.save, OnboardingGoal.budget],
          ),
        )).isRight(),
        true,
      );
      expect(api.method, 'PATCH');
      expect(api.path, 'profile/onboarding');
      expect(api.body, {
        'goals': ['save', 'budget'],
      });
      api.method = null;
      expect(
        (await cases.saveOnboarding(const OnboardingAnswers())).isRight(),
        true,
      );
      expect(api.method, isNull);
      expect(
        (await cases.saveOnboarding(
          const OnboardingAnswers(
            goals: [OnboardingGoal.save, OnboardingGoal.save],
          ),
        )).isLeft(),
        true,
        reason: 'the same goal twice',
      );
    },
  );
  test(
    'reads displayName and sends it back on save (null clears it)',
    () async {
      final api = Transport();
      final repo = ProfileRepositoryImpl(api);
      api.response = {
        'displayName': '  Minh ',
        'locale': 'vi',
        'defaultCurrencyCode': 'VND',
        'timezone': 'UTC',
        'fiscalMonthStartDay': 1,
        'version': 1,
      };
      final loaded = (await repo.load()).getOrElse(() => throw StateError('x'));
      expect(loaded.displayName, 'Minh');
      await repo.save(loaded);
      expect(api.body!['displayName'], 'Minh');
      await repo.save(loaded.copyWith(displayName: null));
      expect(api.body!.containsKey('displayName'), isTrue);
      expect(api.body!['displayName'], isNull);
      api.response['displayName'] = null;
      expect(
        (await repo.load()).getOrElse(() => throw StateError('x')).displayName,
        isNull,
      );
    },
  );
  group('view model', () {
    late MemoryProfiles repo;
    late DefaultAuthViewModel auth;
    late DefaultProfileViewModel model;
    late FakeApi api;
    late FakeSharer sharer;
    late AuthRepositoryImpl authRepo;
    setUp(() async {
      api = FakeApi();
      sharer = FakeSharer();
      authRepo = AuthRepositoryImpl(
        api,
        MemoryVault(),
        FakeBiometrics(),
        testServerConfigModel(),
      );
      await authRepo.submit(AuthAction.login, {
        'email': 'user@example.com',
        'password': 'password long enough',
      });
      auth = DefaultAuthViewModel(
        DefaultAuthUseCases(authRepo, testServerConfigModel()),
      );
      auth.stage = AuthStage.unlocked;
      auth.hasPin = true;
      repo = MemoryProfiles();
      model = DefaultProfileViewModel(
        ProfileUseCases(repo, testServerConfigModel()),
        auth,
        exportCase(authRepo, sharer),
        language: () => 'vi',
      );
      await Future<void>.delayed(Duration.zero);
    });
    tearDown(() {
      model.dispose();
      auth.dispose();
    });
    test('follows the phone time zone when the server lists it', () async {
      DefaultProfileViewModel withZone(String? zone) => DefaultProfileViewModel(
        ProfileUseCases(repo, testServerConfigModel()),
        auth,
        exportCase(authRepo, sharer),
        deviceZone: _Zone(zone),
      );
      final before = repo.saves;
      final unknown = withZone('Mars/Base');
      await unknown.load();
      await pumpEventQueue();
      expect(unknown.saved!.timezone, 'Asia/Ho_Chi_Minh');
      expect(repo.saves, before);
      unknown.dispose();

      final travel = withZone('America/New_York');
      await travel.load();
      await pumpEventQueue();
      expect(travel.saved!.timezone, 'America/New_York');
      expect(travel.draft!.timezone, 'America/New_York');
      expect(repo.saves, before + 1);
      travel.dispose();

      final same = withZone('America/New_York');
      await same.load();
      await pumpEventQueue();
      expect(repo.saves, before + 1);
      same.dispose();
    });
    test('saves the display currency apart from the profile PUT', () async {
      await model.load();
      expect(model.saved!.overviewCurrency, model.saved!.currency);
      expect(await model.saveDisplayCurrency('USD'), isTrue);
      expect(repo.displayCurrencies, ['USD']);
      expect(model.saved!.displayCurrency, 'USD');
      expect(model.saved!.overviewCurrency, 'USD');
      expect(model.dirty, isFalse);
      expect(repo.saves, 0);

      expect(await model.saveDisplayCurrency('XXX'), isFalse);
      expect(repo.displayCurrencies, ['USD']);

      expect(await model.saveDisplayCurrency(null), isTrue);
      expect(model.saved!.overviewCurrency, model.saved!.currency);

      repo.failure = const AuthFailure(AuthError.network);
      expect(await model.saveDisplayCurrency('USD'), isFalse);
      expect(model.saved!.displayCurrency, isNull);
    });
    test(
      'the saved name is handed to the lock screen on load and on save',
      () async {
        repo.value = repo.value.copyWith(displayName: 'Minh');
        await model.load();
        expect(auth.name, 'Minh');
        model.draft = model.saved!.copyWith(displayName: ' Lan ');
        await model.save();
        expect(auth.name, 'Lan');
      },
    );
    test(
      'applies locale only after save, reloads saved fields and cancels edits',
      () async {
        model.edit(
          model.draft!.copyWith(
            locale: 'en',
            currency: 'USD',
            timezone: 'America/New_York',
            fiscalDay: 28,
          ),
        );
        expect(model.locale, 'vi');
        await model.save();
        expect(model.locale, 'en');
        expect(model.saved!.version, 2);
        expect(model.dirty, false);
        model.edit(model.draft!.copyWith(fiscalDay: 2));
        model.cancel();
        expect(model.draft!.fiscalDay, 28);
        await model.load();
        expect(model.draft!.timezone, 'America/New_York');
      },
    );
    test('failure preserves draft and duplicate saves cannot race', () async {
      repo.failure = const AuthFailure(AuthError.network);
      model.edit(model.draft!.copyWith(locale: 'en'));
      final pending = Completer<void>();
      repo.pending = pending.future;
      final saving = model.save();
      await model.save();
      expect(repo.saves, 1);
      pending.complete();
      await saving;
      expect(model.locale, 'vi');
      expect(model.draft!.locale, 'en');
      expect(model.failure!.code, AuthError.network);
      expect(model.loading, false);
    });
    test(
      'conflict requires reload; server values replace stale draft',
      () async {
        model.edit(model.draft!.copyWith(fiscalDay: 28));
        repo.failure = const AuthFailure(AuthError.conflict);
        await model.save();
        expect(model.failure!.code, AuthError.conflict);
        expect(model.saved!.fiscalDay, 1);
        repo.failure = null;
        repo.value = initial.copyWith(fiscalDay: 10);
        await model.load();
        expect(model.draft!.fiscalDay, 10);
        expect(model.dirty, false);
      },
    );
    test(
      'late save after lock never restores profile or applies locale',
      () async {
        model.edit(model.draft!.copyWith(locale: 'en'));
        final pending = Completer<void>();
        repo.pending = pending.future;
        final saving = model.save();
        auth.lock();
        pending.complete();
        await saving;
        expect(model.saved, null);
        expect(model.draft, null);
        expect(model.locale, 'vi');
      },
    );
    test(
      'late load after logout cannot leak previous account preferences',
      () async {
        final pending = Completer<void>();
        repo.pending = pending.future;
        repo.value = initial.copyWith(locale: 'en');
        final loading = model.load();
        await auth.forgetDevice();
        pending.complete();
        await loading;
        expect(model.saved, null);
        expect(model.locale, 'vi');
      },
    );
    test('expired session clears profile and returns to signed out', () async {
      repo.failure = const AuthFailure(AuthError.expired);
      await model.load();
      expect(auth.stage, AuthStage.signedOut);
      expect(model.saved, null);
      expect(model.loading, false);
    });
  });

  group('account export and delete', () {
    late FakeApi api;
    late MemoryVault vault;
    late AuthRepositoryImpl authRepo;
    late FakeSharer sharer;
    late DefaultAuthViewModel auth;
    late DefaultProfileViewModel model;
    setUp(() async {
      api = FakeApi();
      vault = MemoryVault();
      sharer = FakeSharer();
      authRepo = AuthRepositoryImpl(
        api,
        vault,
        FakeBiometrics(),
        testServerConfigModel(),
      );
      await authRepo.submit(AuthAction.login, {
        'email': 'user@example.com',
        'password': 'password long enough',
      });
      auth = DefaultAuthViewModel(
        DefaultAuthUseCases(authRepo, testServerConfigModel()),
      );
      auth.stage = AuthStage.unlocked;
      model = DefaultProfileViewModel(
        ProfileUseCases(MemoryProfiles(), testServerConfigModel()),
        auth,
        exportCase(authRepo, sharer),
        language: () => 'vi',
      );
      await Future<void>.delayed(Duration.zero);
    });
    tearDown(() {
      model.dispose();
      auth.dispose();
    });

    test('export shares the API body unchanged', () async {
      api.exportBody = '{"b":1,\n "a":[ 2 ]}';
      expect(await model.exportData(password: 'mk-bi-mat-7'), isTrue);
      expect(api.lastPath, 'account/export');
      expect(api.lastMethod, 'POST');
      expect(api.lastBody, {'password': 'mk-bi-mat-7'});
      expect(sharer.content, '{"b":1,\n "a":[ 2 ]}');
      expect(sharer.name, matches(RegExp(r'^freeva-export-\d{8}\.json$')));
      expect(model.exporting, isFalse);
      expect(model.failure, isNull);
    });

    test('dismissed share sheet is not a failure', () async {
      sharer.result = false;
      expect(await model.exportData(), isFalse);
      expect(model.failure, isNull);
    });

    test('network error on export keeps session and shares nothing', () async {
      api.failure = const AuthFailure(AuthError.network);
      expect(await model.exportData(), isFalse);
      expect(model.failure?.code, AuthError.network);
      expect(sharer.content, isNull);
      expect(vault.value, isNotNull);
    });

    test('share failure surfaces as a failure', () async {
      sharer.fail = true;
      expect(await model.exportData(), isFalse);
      expect(model.failure, isNotNull);
      expect(model.exporting, isFalse);
    });

    test('delete clears session and goes signed out', () async {
      await auth.deleteAccount(password: 'mk-bi-mat-7');
      expect(api.lastPath, 'account');
      expect(api.lastBody, {'password': 'mk-bi-mat-7'});
      expect(auth.stage, AuthStage.signedOut);
      expect(vault.value, isNull);
    });

    test(
      'network error on delete keeps everything and stays signed in',
      () async {
        api.failure = const AuthFailure(AuthError.network);
        await auth.deleteAccount();
        expect(auth.failure?.code, AuthError.network);
        expect(auth.stage, AuthStage.unlocked);
        expect(vault.value, isNotNull);
      },
    );

    test(
      'wrong password on delete keeps everything and stays signed in',
      () async {
        api.failure = const AuthFailure(AuthError.credentials);
        await auth.deleteAccount(password: 'sai');
        expect(auth.failure?.code, AuthError.credentials);
        expect(auth.stage, AuthStage.unlocked);
        expect(vault.value, isNotNull);
      },
    );

    test('server refusal on delete keeps everything', () async {
      api.failure = const AuthFailure(AuthError.unavailable);
      await auth.deleteAccount();
      expect(auth.stage, AuthStage.unlocked);
      expect(vault.value, isNotNull);
    });
  });
}

class _Zone implements DeviceTimeZone {
  _Zone(this.zone);
  final String? zone;

  @override
  Future<String?> current() async => zone;
}
