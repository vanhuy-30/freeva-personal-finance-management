import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/l10n/system_language.dart';
import 'package:mobile/features/auth/data/auth_repository_impl.dart';
import 'package:mobile/features/auth/domain/auth_repository.dart';
import 'package:mobile/features/auth/domain/auth_use_cases.dart';
import 'package:mobile/features/categories/domain/category_repository.dart';
import 'package:mobile/features/categories/domain/category_use_cases.dart';
import 'package:mobile/features/profile/domain/profile_use_cases.dart';
import 'package:mobile/features/profile/presentation/viewmodels/profile_view_model.dart';
import 'package:mobile/features/settings/data/settings_repository_impl.dart';
import 'package:mobile/features/settings/domain/app_preferences.dart';
import 'package:mobile/features/settings/domain/settings_repository.dart';
import 'package:mobile/features/settings/domain/settings_use_cases.dart';
import 'package:mobile/features/settings/presentation/viewmodels/settings_view_model.dart';

import '../../features/auth/fakes.dart';
import '../../features/auto_suggest/auto_suggest_fakes.dart';

import '../../features/profile/fakes.dart';
import '../../features/settings/fakes.dart';
import '../../support/server_config_fixture.dart';

class _Auth extends FakeAuth {
  @override
  Future<void> rememberName(String? value) async {}
}

class _NoCategories implements CategoryRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('phone language: vi stays vi, everything else is en', () {
    expect(resolveSystemLanguage(const [Locale('vi', 'VN')]), 'vi');
    expect(resolveSystemLanguage(const [Locale('en', 'US')]), 'en');
    expect(resolveSystemLanguage(const [Locale('ja'), Locale('vi')]), 'en');
    expect(resolveSystemLanguage(const []), 'en');
  });

  test('register sends the phone language; login does not', () async {
    final api = FakeApi();
    final repository = AuthRepositoryImpl(
      api,
      MemoryVault(),
      FakeBiometrics(),
      testServerConfigModel(),
      language: () => 'en',
    );
    final cases = DefaultAuthUseCases(repository, testServerConfigModel());
    await cases.submit(AuthAction.register, {
      'email': 'lan@example.com',
      'password': 'maytrangngay7',
      'termsAccepted': 'true',
    });
    expect(api.lastBody!['locale'], 'en');
    await cases.submit(AuthAction.login, {
      'email': 'lan@example.com',
      'password': 'maytrangngay7',
    });
    expect(api.lastBody!.containsKey('locale'), false);
  });

  test('without a profile the app follows the phone language', () {
    var phone = 'en';
    final repository = AuthRepositoryImpl(
      FakeApi(),
      MemoryVault(),
      FakeBiometrics(),
      testServerConfigModel(),
    );
    final profile = DefaultProfileViewModel(
      ProfileUseCases(MemoryProfiles(), testServerConfigModel()),
      FakeAuth()..stage = AuthStage.signedOut,
      exportCase(repository),
      language: () => phone,
    );
    expect(profile.locale, 'en');
    phone = 'vi';
    profile.followSystemLanguage();
    expect(profile.locale, 'vi');
    profile.dispose();
  });

  Future<(DefaultSettingsViewModel, DefaultProfileViewModel)> onPhone(
    MemoryPreferences preferences,
    FakeAuth auth, {
    MemoryProfiles? profiles,
  }) async {
    final repository = AuthRepositoryImpl(
      FakeApi(),
      MemoryVault(),
      FakeBiometrics(),
      testServerConfigModel(),
    );
    final settings = DefaultSettingsViewModel(
      DefaultSettingsUseCases(SettingsRepositoryImpl(preferences)),
      DefaultAuthUseCases(repository, testServerConfigModel()),
      RecordingAnalytics(),
    );
    await settings.load();
    final profile = DefaultProfileViewModel(
      ProfileUseCases(profiles ?? MemoryProfiles(), testServerConfigModel()),
      auth,
      exportCase(repository),
      settings: settings,
      language: () => 'en',
    );
    return (settings, profile);
  }

  String? kept(MemoryPreferences preferences) =>
      decodePreferences(preferences.value!).language;

  test(
    'MOB-P6-023 a locked phone keeps the language chosen in the app',
    () async {
      final preferences = MemoryPreferences()
        ..value = encodePreferences(const AppPreferences(language: 'vi'));
      final auth = FakeAuth()..stage = AuthStage.signedOut;
      final (_, profile) = await onPhone(preferences, auth);
      expect(profile.locale, 'vi');
      auth.stage = AuthStage.locked;
      auth.notifyListeners();
      profile.followSystemLanguage();
      expect(profile.locale, 'vi');
      profile.dispose();
    },
  );

  test('MOB-P6-023 sign-in after signing out keeps the language', () async {
    final preferences = MemoryPreferences();
    final auth = _Auth();
    final (_, profile) = await onPhone(preferences, auth);
    await pumpEventQueue();
    expect(profile.locale, 'vi');
    expect(kept(preferences), 'vi');

    auth.stage = AuthStage.signedOut;
    auth.notifyListeners();
    await pumpEventQueue();
    expect(profile.locale, 'vi');
    expect(kept(preferences), 'vi');

    auth.stage = AuthStage.unlocked;
    auth.notifyListeners();
    await pumpEventQueue();
    profile.edit(profile.saved!.copyWith(locale: 'en'));
    await profile.save();
    await pumpEventQueue();
    profile.dispose();
  });

  test('MOB-P6-023 a new account gets the language on screen', () async {
    final api = FakeApi();
    final preferences = MemoryPreferences()
      ..value = encodePreferences(const AppPreferences(language: 'vi'));
    final repository = AuthRepositoryImpl(
      api,
      MemoryVault(),
      FakeBiometrics(),
      testServerConfigModel(),
      settings: SettingsRepositoryImpl(preferences),
      language: () => 'en',
    );
    await DefaultAuthUseCases(repository, testServerConfigModel()).submit(
      AuthAction.register,
      {
        'email': 'lan@example.com',
        'password': 'maytrangngay7',
        'termsAccepted': 'true',
      },
    );
    expect(api.lastBody!['locale'], 'vi');
  });

  test('MOB-P6-023 a new language reloads the category names', () async {
    final server = testServerConfigModel();
    final categories = DefaultCategoryUseCases(_NoCategories(), server);
    var renames = 0;
    final listening = categories.changes.listen((_) => renames++);
    final profile = DefaultProfileViewModel(
      ProfileUseCases(MemoryProfiles(), server),
      _Auth(),
      exportCase(
        AuthRepositoryImpl(FakeApi(), MemoryVault(), FakeBiometrics(), server),
      ),
      categories: categories,
    );
    await pumpEventQueue();

    profile.edit(profile.draft!.copyWith(displayName: 'Lan Anh'));
    await profile.save();
    await pumpEventQueue();
    expect(renames, 0);

    final other = profile.saved!.locale == 'vi' ? 'en' : 'vi';
    profile.edit(profile.draft!.copyWith(locale: other));
    await profile.save();
    await pumpEventQueue();
    expect(renames, 1);
    await listening.cancel();
    profile.dispose();
  });
}
