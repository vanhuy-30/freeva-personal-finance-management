import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/analytics/analytics_event.dart';
import '../../../../core/sentry/diagnostics_gate.dart';
import '../../../../core/analytics/analytics_service.dart';
import '../../../auth/domain/auth_repository.dart';
import '../../../auth/domain/auth_use_cases.dart';
import '../../domain/app_preferences.dart';
import '../../domain/settings_use_cases.dart';

abstract class SettingsViewModel extends ChangeNotifier {
  AppThemePreference get theme;
  bool get onboardingCompleted;
  bool get balancesHidden;
  bool get sessionAlertsEnabled;
  bool get loading;
  SettingsFailure? get failure;
  bool get biometricHardware;
  bool get biometricEnabled;
  bool get biometricBusy;
  AuthFailure? get biometricFailure;

  /// Email this device signed in with (shown masked); null when unknown.
  String? get email;

  /// Monthly budget typed at first run (VND), kept on this device until the
  /// budget module exists; null when skipped.
  int? get budgetDraftMinor => null;

  /// "Để sau" was tapped on the checklist's PIN step.
  bool get pinStepSkipped => false;

  /// The "Bắt đầu nào" card was closed with ✕.
  bool get checklistHidden => false;

  /// The Overview's second row of quick actions is open.
  bool get quickActionsExpanded => false;

  /// Checklist steps answered "Không có".
  Set<String> get checklistSkipped => const {};

  /// "Nhập dữ liệu cũ" was already offered on this phone.
  bool get importOffered => false;

  /// "Cải thiện app" (MOB-P6-010): crash reports may be sent. Default off.
  bool get diagnosticsEnabled => false;

  /// Last known core consent on this phone: `active:<version>` or `paused`.
  String? get consentCache => null;

  /// The language last chosen in the app on this phone.
  String? get language => null;

  /// "Trang trí ngày lễ" (MOB-P6-027).
  bool get festiveDecor => true;

  /// A lower scene level kept for the current holiday.
  String? get decorCap => null;
  Future<void> setFestiveDecor(bool value) async {}
  Future<void> setDecorCap(String value) async {}
  Future<void> setLanguage(String value) async {}
  Future<void> setDiagnosticsEnabled(bool value) async {}
  Future<void> setConsentCache(String? value) async {}
  Future<void> skipPinStep() async {}
  Future<void> skipChecklistStep(String step) async {}
  Future<void> markImportOffered() async {}
  Future<void> hideChecklist() async {}
  Future<void> setQuickActionsExpanded(bool value) async {}
  Future<void> load();
  Future<void> refreshAccount();
  Future<void> setTheme(AppThemePreference value);
  Future<void> setBalancesHidden(bool value);
  Future<void> setSessionAlertsEnabled(bool value);
  void beginOnboarding();
  Future<bool> completeOnboarding();
  Future<void> refreshBiometrics();
  Future<void> setBiometricEnabled(bool enabled, String reason);
}

@LazySingleton(as: SettingsViewModel)
class DefaultSettingsViewModel extends SettingsViewModel {
  DefaultSettingsViewModel(this._cases, this._auth, this._analytics);

  final SettingsUseCases _cases;
  final AuthUseCases _auth;
  final AnalyticsService _analytics;
  AppPreferences _preferences = const AppPreferences();
  bool _started = false;
  bool _completedTracked = false;

  @override
  AppThemePreference get theme => _preferences.theme;
  @override
  bool get onboardingCompleted => _preferences.onboardingCompleted;
  @override
  bool get balancesHidden => _preferences.balancesHidden;
  @override
  bool get sessionAlertsEnabled => _preferences.sessionAlertsEnabled;
  @override
  int? get budgetDraftMinor => _preferences.budgetDraftMinor;
  @override
  bool loading = false;
  @override
  SettingsFailure? failure;
  @override
  bool biometricHardware = false;
  @override
  bool biometricEnabled = false;
  @override
  bool biometricBusy = false;
  @override
  AuthFailure? biometricFailure;
  @override
  String? email;

  @override
  Future<void> load() async {
    loading = true;
    notifyListeners();
    final result = await _cases.load();
    result.fold((error) => failure = error, (value) {
      _preferences = value;
      diagnosticsGate.allowed = value.diagnosticsEnabled;
      failure = null;
    });
    loading = false;
    notifyListeners();
  }

  @override
  Future<void> setTheme(AppThemePreference value) async {
    if (theme == value) return;
    await _update((p) => p.copyWith(theme: value));
  }

  @override
  Future<void> setBalancesHidden(bool value) async {
    if (balancesHidden == value) return;
    await _update((p) => p.copyWith(balancesHidden: value));
  }

  @override
  bool get pinStepSkipped => _preferences.pinStepSkipped;

  @override
  bool get checklistHidden => _preferences.checklistHidden;

  @override
  Future<void> skipPinStep() async {
    if (pinStepSkipped) return;
    await _update((p) => p.copyWith(pinStepSkipped: true));
  }

  @override
  Future<void> hideChecklist() async {
    if (checklistHidden) return;
    await _update((p) => p.copyWith(checklistHidden: true));
  }

  @override
  bool get quickActionsExpanded => _preferences.quickActionsExpanded;

  @override
  Set<String> get checklistSkipped => _preferences.checklistSkipped;

  @override
  bool get importOffered => _preferences.importOffered;

  @override
  bool get diagnosticsEnabled => _preferences.diagnosticsEnabled;

  @override
  String? get consentCache => _preferences.consentCache;

  @override
  String? get language => _preferences.language;

  @override
  Future<void> setLanguage(String value) async {
    if (language == value) return;
    await _update((p) => p.copyWith(language: value));
  }

  @override
  bool get festiveDecor => _preferences.festiveDecor;

  @override
  String? get decorCap => _preferences.decorCap;

  @override
  Future<void> setFestiveDecor(bool value) async {
    if (festiveDecor == value) return;
    await _update((p) => p.copyWith(festiveDecor: value));
  }

  @override
  Future<void> setDecorCap(String value) async {
    if (decorCap == value) return;
    await _update((p) => p.copyWith(decorCap: value));
  }

  @override
  Future<void> setDiagnosticsEnabled(bool value) async {
    diagnosticsGate.allowed = value;
    if (diagnosticsEnabled == value) return;
    await _update((p) => p.copyWith(diagnosticsEnabled: value));
  }

  @override
  Future<void> setConsentCache(String? value) async {
    if (consentCache == value) return;
    await _update((p) => p.copyWith(consentCache: value));
  }

  @override
  Future<void> skipChecklistStep(String step) async {
    if (checklistSkipped.contains(step)) return;
    await _update(
      (p) => p.copyWith(checklistSkipped: {...p.checklistSkipped, step}),
    );
  }

  @override
  Future<void> markImportOffered() async {
    if (importOffered) return;
    await _update((p) => p.copyWith(importOffered: true));
  }

  @override
  Future<void> setQuickActionsExpanded(bool value) async {
    if (quickActionsExpanded == value) return;
    await _update((p) => p.copyWith(quickActionsExpanded: value));
  }

  @override
  Future<void> setSessionAlertsEnabled(bool value) async {
    if (sessionAlertsEnabled == value) return;
    await _update((p) => p.copyWith(sessionAlertsEnabled: value));
  }

  Future<void>? _writing;

  /// One change at a time: two that read the same stored value would drop
  /// one of them.
  Future<void> _update(AppPreferences Function(AppPreferences) change) async {
    while (_writing != null) {
      await _writing;
    }
    final write = _apply(change);
    _writing = write.whenComplete(() => _writing = null);
    await write;
  }

  /// Applies [change] to the stored preferences, not to this copy: other
  /// writers (Welcome, the budget draft, session alerts) save them too.
  Future<void> _apply(AppPreferences Function(AppPreferences) change) async {
    final loaded = await _cases.load();
    final fresh = loaded.fold<AppPreferences?>((_) => null, (value) => value);
    if (fresh == null) {
      loaded.fold((error) => failure = error, (_) {});
      notifyListeners();
      return;
    }
    await _save(change(fresh));
  }

  Future<void> _save(AppPreferences next) async {
    final result = await _cases.save(next);
    result.fold((error) => failure = error, (saved) {
      _preferences = saved;
      failure = null;
    });
    notifyListeners();
  }

  @override
  void beginOnboarding() {
    if (_started || onboardingCompleted) return;
    _started = true;
    _analytics.track(AnalyticsEvent.onboardingStarted);
  }

  @override
  Future<bool> completeOnboarding() async {
    if (onboardingCompleted || loading) return onboardingCompleted;
    loading = true;
    notifyListeners();
    // Fresh copy: the first-run flow also writes the Welcome flag and the
    // budget draft, which this view model's copy may not have.
    final loaded = await _cases.load();
    final fresh = loaded.fold<AppPreferences?>((_) => null, (value) => value);
    if (fresh == null) {
      loaded.fold((error) => failure = error, (_) {});
      loading = false;
      notifyListeners();
      return false;
    }
    final result = await _cases.save(fresh.copyWith(onboardingCompleted: true));
    var savedOk = false;
    result.fold((error) => failure = error, (saved) {
      _preferences = saved;
      failure = null;
      savedOk = true;
      if (!_completedTracked) {
        _completedTracked = true;
        _analytics.track(AnalyticsEvent.onboardingCompleted);
      }
    });
    loading = false;
    notifyListeners();
    return savedOk;
  }

  @override
  Future<void> refreshAccount() async {
    final result = await _auth.accountEmail();
    email = result.getOrElse(() => null);
    notifyListeners();
  }

  @override
  Future<void> refreshBiometrics() async {
    final hardware = await _auth.biometricHardware();
    final enabled = await _auth.biometricEnabled();
    biometricHardware = hardware.getOrElse(() => false);
    biometricEnabled = enabled.getOrElse(() => false);
    notifyListeners();
  }

  @override
  Future<void> setBiometricEnabled(bool enabled, String reason) async {
    if (biometricBusy) return;
    biometricBusy = true;
    biometricFailure = null;
    notifyListeners();
    final result = await _auth.setBiometricEnabled(enabled, reason);
    result.fold(
      (error) => biometricFailure = error,
      (_) => biometricEnabled = enabled,
    );
    biometricBusy = false;
    notifyListeners();
  }
}
