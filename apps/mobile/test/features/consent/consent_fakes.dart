import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';
import 'package:mobile/features/auth/domain/auth_repository.dart';
import 'package:mobile/features/consent/domain/consent_repository.dart';
import 'package:mobile/features/consent/domain/consent_state.dart';
import 'package:mobile/features/consent/presentation/viewmodels/consent_view_model.dart';
import 'package:mobile/features/profile/presentation/viewmodels/profile_view_model.dart';
import 'package:mobile/features/settings/presentation/viewmodels/settings_view_model.dart';

final agreedAt = DateTime(2026, 12, 16, 9);

ConsentState stateOf(
  ConsentStatus status, {
  bool autoSuggest = false,
  bool diagnostics = false,
}) => ConsentState(
  version: consentVersion,
  status: status,
  core: ConsentChoice(
    granted: status != ConsentStatus.paused && status != ConsentStatus.required,
    at: status == ConsentStatus.required ? null : agreedAt,
  ),
  autoSuggest: ConsentChoice(granted: autoSuggest, at: agreedAt),
  diagnostics: ConsentChoice(granted: diagnostics, at: agreedAt),
);

class MemoryConsent implements ConsentRepository {
  MemoryConsent(this.state);
  ConsentState state;
  AuthFailure? failure;
  final calls = <String>[];

  Either<AuthFailure, ConsentState> _answer() =>
      failure == null ? right(state) : left(failure!);

  @override
  Future<Either<AuthFailure, ConsentState>> load() async {
    calls.add('load');
    return _answer();
  }

  @override
  Future<Either<AuthFailure, ConsentState>> agree({
    required bool autoSuggest,
    required bool diagnostics,
  }) async {
    calls.add('agree:$autoSuggest:$diagnostics');
    if (failure == null) {
      state = stateOf(
        ConsentStatus.active,
        autoSuggest: autoSuggest,
        diagnostics: diagnostics,
      );
    }
    return _answer();
  }

  @override
  Future<Either<AuthFailure, ConsentState>> setChoice(
    ConsentPurpose purpose,
    bool granted,
  ) async {
    calls.add('${purpose.wire}:$granted');
    if (failure == null) {
      state = stateOf(
        ConsentStatus.active,
        autoSuggest: purpose == ConsentPurpose.autoSuggest
            ? granted
            : state.autoSuggest.granted,
        diagnostics: purpose == ConsentPurpose.diagnostics
            ? granted
            : state.diagnostics.granted,
      );
    }
    return _answer();
  }

  @override
  Future<Either<AuthFailure, ConsentState>> withdraw() async {
    calls.add('withdraw');
    if (failure == null) state = stateOf(ConsentStatus.paused);
    return _answer();
  }
}

class FakeConsentSettings extends ChangeNotifier implements SettingsViewModel {
  @override
  bool diagnosticsEnabled = false;
  @override
  String? consentCache;

  @override
  Future<void> setDiagnosticsEnabled(bool value) async =>
      diagnosticsEnabled = value;
  @override
  Future<void> setConsentCache(String? value) async => consentCache = value;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class CountingProfile extends ChangeNotifier implements ProfileViewModel {
  int loads = 0;
  @override
  Future<void> load() async => loads++;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Screen stub: fixed state, writes succeed and change it.
class StubConsentViewModel extends ConsentViewModel {
  StubConsentViewModel(this.stage, [this.state]);
  @override
  ConsentStage stage;
  @override
  ConsentState? state;
  @override
  bool busy = false;
  final calls = <String>[];

  @override
  void begin() {}
  @override
  Future<void> load() async => calls.add('load');
  @override
  Future<bool> agree({
    required bool autoSuggest,
    required bool diagnostics,
  }) async {
    calls.add('agree:$autoSuggest:$diagnostics');
    state = stateOf(
      ConsentStatus.active,
      autoSuggest: autoSuggest,
      diagnostics: diagnostics,
    );
    stage = ConsentStage.active;
    notifyListeners();
    return true;
  }

  @override
  Future<bool> setChoice(ConsentPurpose purpose, bool granted) async {
    calls.add('${purpose.wire}:$granted');
    state = stateOf(
      ConsentStatus.active,
      autoSuggest: purpose == ConsentPurpose.autoSuggest
          ? granted
          : state!.autoSuggest.granted,
      diagnostics: purpose == ConsentPurpose.diagnostics
          ? granted
          : state!.diagnostics.granted,
    );
    notifyListeners();
    return true;
  }

  @override
  Future<bool> withdraw() async {
    calls.add('withdraw');
    state = stateOf(ConsentStatus.paused);
    stage = ConsentStage.paused;
    notifyListeners();
    return true;
  }
}
