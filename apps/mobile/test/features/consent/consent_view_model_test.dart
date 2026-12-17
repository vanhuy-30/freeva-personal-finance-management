import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/auth/domain/auth_repository.dart';
import 'package:mobile/features/consent/domain/consent_state.dart';
import 'package:mobile/features/consent/presentation/viewmodels/consent_view_model.dart';

import 'consent_fakes.dart';

void main() {
  late MemoryConsent repo;
  late FakeConsentSettings settings;
  late CountingProfile profile;
  late DefaultConsentViewModel model;

  void build(ConsentState initial) {
    repo = MemoryConsent(initial);
    settings = FakeConsentSettings();
    profile = CountingProfile();
    model = DefaultConsentViewModel(repo, settings, profile)..begin();
  }

  test(
    'required until the person agrees, then active with both switches',
    () async {
      build(stateOf(ConsentStatus.required));
      await model.load();
      expect(model.stage, ConsentStage.required);
      expect(settings.consentCache, isNull);

      expect(await model.agree(autoSuggest: true, diagnostics: false), isTrue);
      expect(model.stage, ConsentStage.active);
      expect(settings.consentCache, 'active:$consentVersion');
      expect(settings.diagnosticsEnabled, isFalse);
      expect(profile.loads, 1);
    },
  );

  test(
    'crash reports follow the Cải thiện app switch and nothing else',
    () async {
      build(stateOf(ConsentStatus.active));
      await model.load();
      await model.setChoice(ConsentPurpose.diagnostics, true);
      expect(settings.diagnosticsEnabled, isTrue);
      expect(profile.loads, 0);
      await model.setChoice(ConsentPurpose.autoSuggest, true);
      expect(profile.loads, 1);
      await model.setChoice(ConsentPurpose.diagnostics, false);
      expect(settings.diagnosticsEnabled, isFalse);
    },
  );

  test('withdrawing pauses, switches reports off and remembers it', () async {
    build(stateOf(ConsentStatus.active, autoSuggest: true, diagnostics: true));
    await model.load();
    expect(settings.diagnosticsEnabled, isTrue);

    expect(await model.withdraw(), isTrue);
    expect(model.stage, ConsentStage.paused);
    expect(settings.diagnosticsEnabled, isFalse);
    expect(settings.consentCache, 'paused');
    expect(repo.calls.last, 'withdraw');

    expect(await model.agree(autoSuggest: false, diagnostics: false), isTrue);
    expect(model.stage, ConsentStage.active);
  });

  test('a failed write returns false and keeps the old state', () async {
    build(stateOf(ConsentStatus.active, autoSuggest: true));
    await model.load();
    repo.failure = const AuthFailure(AuthError.network);
    expect(await model.setChoice(ConsentPurpose.autoSuggest, false), isFalse);
    expect(model.stage, ConsentStage.active);
    expect(model.state!.autoSuggest.granted, isTrue);
    expect(model.busy, isFalse);
  });

  test('offline: opens only from what this phone last learned', () async {
    build(stateOf(ConsentStatus.active));
    repo.failure = const AuthFailure(AuthError.network);

    await model.load();
    expect(model.stage, ConsentStage.failed);

    settings.consentCache = 'active:2020-01';
    await model.load();
    expect(model.stage, ConsentStage.failed, reason: 'older version');

    settings.consentCache = 'active:$consentVersion';
    await model.load();
    expect(model.stage, ConsentStage.active);

    settings.consentCache = 'paused';
    await model.load();
    expect(model.stage, ConsentStage.paused);
  });

  test('begin() forgets the last person', () async {
    build(stateOf(ConsentStatus.active));
    await model.load();
    model.begin();
    expect(model.stage, ConsentStage.loading);
    expect(model.state, isNull);
  });
}
