enum AppThemePreference { light, dark, system }

enum LegalDocument { terms, privacy, all }

enum SettingsError { storage, invalidInput }

class SettingsFailure {
  const SettingsFailure(this.code);
  final SettingsError code;
}

class AppPreferences {
  const AppPreferences({
    this.theme = AppThemePreference.system,
    this.onboardingCompleted = false,
    this.balancesHidden = false,
    this.sessionAlertsEnabled = true,
    this.notificationPrompted = false,
    this.notificationsOptInTracked = false,
    this.welcomeSeen = false,
    this.budgetDraftMinor,
    this.dailyLogAsked = false,
    this.pinStepSkipped = false,
    this.checklistHidden = false,
    this.quickActionsExpanded = false,
    this.checklistSkipped = const {},
    this.importOffered = false,
    this.diagnosticsEnabled = false,
    this.consentCache,
    this.hadPin = false,
  });

  final AppThemePreference theme;
  final bool onboardingCompleted;
  final bool balancesHidden;
  final bool sessionAlertsEnabled;
  final bool notificationPrompted;
  final bool notificationsOptInTracked;

  /// The Welcome screen was shown once; later launches open on Đăng nhập.
  final bool welcomeSeen;

  /// Monthly budget typed during first-run setup, in minor units of the
  /// account currency. Kept on the device until the budget module
  /// (`BE-P2-E02`) can take it; null when skipped.
  final int? budgetDraftMinor;

  /// The Overview already offered the daily log reminder once.
  final bool dailyLogAsked;

  /// "Để sau" on the checklist's PIN step: the step counts as done.
  final bool pinStepSkipped;

  /// ✕ on the "Bắt đầu nào" card: it never shows again on this phone.
  final bool checklistHidden;

  /// The Overview shows the second row of quick actions.
  final bool quickActionsExpanded;

  /// Checklist steps answered "Không có" (`debt`, `assets`).
  final Set<String> checklistSkipped;

  /// "Nhập dữ liệu cũ" was offered after the first wallets were set up.
  final bool importOffered;

  /// MOB-P6-010 "Cải thiện app": crash reports may leave this phone. Off until
  /// the person agrees; kept here so it applies from the next cold start.
  final bool diagnosticsEnabled;

  /// What this phone last learned about core consent: `active:<version>` or
  /// `paused`. Lets the app open without network once the person has agreed.
  final String? consentCache;

  /// A PIN was set on this phone and the person has not given it up. Signing
  /// out erases the PIN; this is how the app knows to offer a new one.
  final bool hadPin;
  static const _keep = Object();

  AppPreferences copyWith({
    AppThemePreference? theme,
    bool? onboardingCompleted,
    bool? balancesHidden,
    bool? sessionAlertsEnabled,
    bool? notificationPrompted,
    bool? notificationsOptInTracked,
    bool? welcomeSeen,
    Object? budgetDraftMinor = _keep,
    bool? dailyLogAsked,
    bool? pinStepSkipped,
    bool? checklistHidden,
    bool? quickActionsExpanded,
    Set<String>? checklistSkipped,
    bool? importOffered,
    bool? diagnosticsEnabled,
    Object? consentCache = _keep,
    bool? hadPin,
  }) => AppPreferences(
    theme: theme ?? this.theme,
    onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
    balancesHidden: balancesHidden ?? this.balancesHidden,
    sessionAlertsEnabled: sessionAlertsEnabled ?? this.sessionAlertsEnabled,
    notificationPrompted: notificationPrompted ?? this.notificationPrompted,
    notificationsOptInTracked:
        notificationsOptInTracked ?? this.notificationsOptInTracked,
    welcomeSeen: welcomeSeen ?? this.welcomeSeen,
    budgetDraftMinor: identical(budgetDraftMinor, _keep)
        ? this.budgetDraftMinor
        : budgetDraftMinor as int?,
    dailyLogAsked: dailyLogAsked ?? this.dailyLogAsked,
    pinStepSkipped: pinStepSkipped ?? this.pinStepSkipped,
    checklistHidden: checklistHidden ?? this.checklistHidden,
    quickActionsExpanded: quickActionsExpanded ?? this.quickActionsExpanded,
    checklistSkipped: checklistSkipped ?? this.checklistSkipped,
    importOffered: importOffered ?? this.importOffered,
    diagnosticsEnabled: diagnosticsEnabled ?? this.diagnosticsEnabled,
    consentCache: identical(consentCache, _keep)
        ? this.consentCache
        : consentCache as String?,
    hadPin: hadPin ?? this.hadPin,
  );
}
