import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/l10n/system_language.dart';
import 'package:mobile/features/auth/data/auth_repository_impl.dart';
import 'package:mobile/features/auth/domain/auth_repository.dart';
import 'package:mobile/features/auth/domain/auth_use_cases.dart';
import 'package:mobile/features/profile/domain/profile_use_cases.dart';
import 'package:mobile/features/profile/presentation/viewmodels/profile_view_model.dart';

import '../../features/auth/fakes.dart';
import '../../features/auto_suggest/auto_suggest_fakes.dart';

import '../../features/profile/fakes.dart';
import '../../support/server_config_fixture.dart';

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
}
