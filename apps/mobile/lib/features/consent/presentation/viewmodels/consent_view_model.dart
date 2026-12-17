import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

import '../../../auth/domain/auth_repository.dart';
import '../../../profile/presentation/viewmodels/profile_view_model.dart';
import '../../../settings/presentation/viewmodels/settings_view_model.dart';
import '../../domain/consent_repository.dart';
import '../../domain/consent_state.dart';

/// Where the consent gate stands. `loading` and `failed` only happen before the
/// first answer; after that the last known stage stays while a call runs.
enum ConsentStage { loading, required, active, paused, failed }

/// Consent (MOB-P6-010): the gate after unlock, the Quyền riêng tư switches and
/// "Ngừng cho phép xử lý dữ liệu". Every write returns false after leaving the
/// old state in place, so the page can show a toast.
abstract class ConsentViewModel extends ChangeNotifier {
  ConsentStage get stage;

  /// Last answer from the server; null until [load] succeeds (the app may open
  /// from the cached answer when offline).
  ConsentState? get state;
  bool get busy;

  /// Starts over for a new gate (sign-in, resume). Keeps nothing from the last
  /// person.
  void begin();
  Future<void> load();
  Future<bool> agree({required bool autoSuggest, required bool diagnostics});
  Future<bool> setChoice(ConsentPurpose purpose, bool granted);
  Future<bool> withdraw();
}

@LazySingleton(as: ConsentViewModel)
class DefaultConsentViewModel extends ConsentViewModel {
  DefaultConsentViewModel(this._repository, this._settings, this._profile);

  final ConsentRepository _repository;
  final SettingsViewModel _settings;
  final ProfileViewModel _profile;

  @override
  ConsentStage stage = ConsentStage.loading;
  @override
  ConsentState? state;
  @override
  bool busy = false;

  @override
  void begin() {
    stage = ConsentStage.loading;
    state = null;
    busy = false;
  }

  @override
  Future<void> load() async {
    final result = await _repository.load();
    await result.fold(_offline, _apply);
  }

  /// Offline (or the server is down): trust what this phone last learned, but
  /// only an agreement to the version this build shows.
  Future<void> _offline(AuthFailure failure) async {
    final cached = _settings.consentCache;
    stage = switch (cached) {
      'paused' => ConsentStage.paused,
      'active:$consentVersion' => ConsentStage.active,
      _ => ConsentStage.failed,
    };
    notifyListeners();
  }

  Future<void> _apply(ConsentState value) async {
    state = value;
    stage = switch (value.status) {
      ConsentStatus.required => ConsentStage.required,
      ConsentStatus.active => ConsentStage.active,
      ConsentStatus.paused => ConsentStage.paused,
    };
    final cache = switch (value.status) {
      ConsentStatus.active => 'active:${value.version}',
      ConsentStatus.paused => 'paused',
      ConsentStatus.required => null,
    };
    // Crash reports go out only while core consent stands and the switch is on.
    await _settings.setDiagnosticsEnabled(
      value.status == ConsentStatus.active && value.diagnostics.granted,
    );
    await _settings.setConsentCache(cache);
    notifyListeners();
  }

  Future<bool> _write(
    Future<Either<AuthFailure, ConsentState>> Function() call, {
    bool refreshProfile = false,
  }) async {
    if (busy) return false;
    busy = true;
    notifyListeners();
    final result = await call();
    busy = false;
    final value = result.fold((_) => null, (value) => value);
    if (value == null) {
      notifyListeners();
      return false;
    }
    await _apply(value);
    // Gợi ý thông minh is also a profile field; keep both in step.
    if (refreshProfile) await _profile.load();
    return true;
  }

  @override
  Future<bool> agree({required bool autoSuggest, required bool diagnostics}) =>
      _write(
        () => _repository.agree(
          autoSuggest: autoSuggest,
          diagnostics: diagnostics,
        ),
        refreshProfile: true,
      );

  @override
  Future<bool> setChoice(ConsentPurpose purpose, bool granted) => _write(
    () => _repository.setChoice(purpose, granted),
    refreshProfile: purpose == ConsentPurpose.autoSuggest,
  );

  @override
  Future<bool> withdraw() => _write(_repository.withdraw, refreshProfile: true);
}
