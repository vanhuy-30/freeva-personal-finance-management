import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/settings/data/settings_repository_impl.dart';
import 'package:mobile/features/settings/domain/app_preferences.dart';
import 'package:mobile/features/settings/domain/settings_repository.dart';
import 'package:mobile/features/settings/domain/settings_use_cases.dart';

import 'fakes.dart';

void main() {
  test(
    'MOB-P6-017 settings stored before the onboarding rework still open',
    () {
      final old = decodePreferences(
        '{"theme":"dark","onboardingCompleted":true,"budgetAsked":true,'
        '"pendingGoal":{"clientId":"a","name":"Mua nhà"}}',
      );
      expect(old.theme, AppThemePreference.dark);
      expect(old.onboardingCompleted, isTrue);
      expect(encodePreferences(old), isNot(contains('pendingGoal')));
    },
  );

  test('preferences round-trip and reject unknown payloads', () {
    const saved = AppPreferences(
      theme: AppThemePreference.dark,
      onboardingCompleted: true,
    );
    // Written by older versions; an unknown key would reject every setting.
    expect(
      () => decodePreferences(
        '{"theme":"dark","onboardingCompleted":true,"hadPin":true}',
      ),
      returnsNormally,
    );
    expect(decodePreferences(encodePreferences(saved)).theme, saved.theme);
    expect(
      decodePreferences(encodePreferences(saved)).onboardingCompleted,
      isTrue,
    );
    expect(
      decodePreferences(
        encodePreferences(const AppPreferences(quickActionsExpanded: true)),
      ).quickActionsExpanded,
      isTrue,
    );
    const hidden = AppPreferences(
      balancesHidden: true,
      sessionAlertsEnabled: false,
      notificationPrompted: true,
      notificationsOptInTracked: true,
    );
    final firstRun = decodePreferences(
      encodePreferences(
        const AppPreferences(welcomeSeen: true, budgetDraftMinor: 10000000),
      ),
    );
    expect(firstRun.welcomeSeen, isTrue);
    expect(firstRun.budgetDraftMinor, 10000000);
    expect(
      decodePreferences(encodePreferences(saved)).budgetDraftMinor,
      isNull,
    );
    expect(
      () => decodePreferences(
        '{"theme":"dark","onboardingCompleted":false,"budgetDraftMinor":-1}',
      ),
      throwsFormatException,
    );
    final restored = decodePreferences(encodePreferences(hidden));
    expect(restored.balancesHidden, isTrue);
    expect(restored.sessionAlertsEnabled, isFalse);
    expect(restored.notificationPrompted, isTrue);
    expect(restored.notificationsOptInTracked, isTrue);
    final legacy = decodePreferences(
      '{"theme":"dark","onboardingCompleted":false}',
    );
    expect(legacy.theme, AppThemePreference.dark);
    expect(legacy.balancesHidden, isFalse);
    expect(legacy.sessionAlertsEnabled, isTrue);
    expect(
      () => decodePreferences(
        '{"theme":"light","onboardingCompleted":true,"balancesHidden":"yes"}',
      ),
      throwsFormatException,
    );
    expect(() => decodePreferences('{"theme":"neon"}'), throwsFormatException);
    expect(
      () => decodePreferences(
        '{"theme":"light","onboardingCompleted":true,"email":"a@b.c"}',
      ),
      throwsFormatException,
    );
  });

  test(
    'theme save keeps the onboarding flag and survives a new store read',
    () async {
      final vault = MemoryPreferences();
      final cases = DefaultSettingsUseCases(SettingsRepositoryImpl(vault));
      final loaded = await cases.load();
      final initial = loaded.getOrElse(() => const AppPreferences());
      expect(initial.theme, AppThemePreference.system);
      final saved = await cases.save(
        initial.copyWith(theme: AppThemePreference.dark),
      );
      expect(
        saved.getOrElse(() => const AppPreferences()).theme,
        AppThemePreference.dark,
      );
      final again = DefaultSettingsUseCases(SettingsRepositoryImpl(vault));
      final restored = (await again.load()).getOrElse(
        () => const AppPreferences(),
      );
      expect(restored.theme, AppThemePreference.dark);
      expect(restored.onboardingCompleted, isFalse);
    },
  );
}
