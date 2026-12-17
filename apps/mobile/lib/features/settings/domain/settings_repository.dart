import 'dart:convert';

import 'package:dartz/dartz.dart';

import 'app_preferences.dart';

abstract class SettingsRepository {
  Future<Either<SettingsFailure, AppPreferences>> load();
  Future<Either<SettingsFailure, AppPreferences>> save(AppPreferences value);
}

const _preferenceKeys = {
  'theme',
  'onboardingCompleted',
  'balancesHidden',
  'sessionAlertsEnabled',
  'notificationPrompted',
  'notificationsOptInTracked',
  'welcomeSeen',
  'budgetDraftMinor',
  'pendingGoal',
  'dailyLogAsked',
  'budgetAsked',
  'pinStepSkipped',
  'checklistHidden',
  'quickActionsExpanded',
  'checklistSkipped',
  'importOffered',
  'diagnosticsEnabled',
  'consentCache',
};

AppPreferences decodePreferences(String raw) {
  final decoded = jsonDecode(raw);
  if (decoded is! Map) throw const FormatException('preferences');
  final json = Map<String, dynamic>.from(decoded);
  if (json.keys.any((key) => !_preferenceKeys.contains(key))) {
    throw const FormatException('preferences');
  }
  final themeName = json['theme'];
  final completed = json['onboardingCompleted'];
  final theme = AppThemePreference.values.where(
    (item) => item.name == themeName,
  );
  if (theme.length != 1 || completed is! bool) {
    throw const FormatException('preferences');
  }
  return AppPreferences(
    theme: theme.single,
    onboardingCompleted: completed,
    balancesHidden: _preferenceFlag(json, 'balancesHidden', false),
    sessionAlertsEnabled: _preferenceFlag(json, 'sessionAlertsEnabled', true),
    notificationPrompted: _preferenceFlag(json, 'notificationPrompted', false),
    notificationsOptInTracked: _preferenceFlag(
      json,
      'notificationsOptInTracked',
      false,
    ),
    welcomeSeen: _preferenceFlag(json, 'welcomeSeen', false),
    budgetDraftMinor: _preferenceNumber(json, 'budgetDraftMinor'),
    pendingGoal: _preferenceStrings(json, 'pendingGoal'),
    dailyLogAsked: _preferenceFlag(json, 'dailyLogAsked', false),
    budgetAsked: _preferenceFlag(json, 'budgetAsked', false),
    pinStepSkipped: _preferenceFlag(json, 'pinStepSkipped', false),
    checklistHidden: _preferenceFlag(json, 'checklistHidden', false),
    quickActionsExpanded: _preferenceFlag(json, 'quickActionsExpanded', false),
    checklistSkipped: _preferenceList(json, 'checklistSkipped'),
    importOffered: _preferenceFlag(json, 'importOffered', false),
    diagnosticsEnabled: _preferenceFlag(json, 'diagnosticsEnabled', false),
    consentCache: _preferenceText(json, 'consentCache'),
  );
}

String? _preferenceText(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value == null) return null;
  if (value is! String) throw const FormatException('preferences');
  return value;
}

Map<String, String>? _preferenceStrings(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value == null) return null;
  if (value is! Map || value.values.any((v) => v is! String)) {
    throw const FormatException('preferences');
  }
  return {for (final e in value.entries) '${e.key}': e.value as String};
}

Set<String> _preferenceList(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value == null) return const {};
  if (value is! List || value.any((v) => v is! String)) {
    throw const FormatException('preferences');
  }
  return {for (final v in value) v as String};
}

int? _preferenceNumber(Map<String, dynamic> json, String key) {
  final value = json[key];
  if (value == null) return null;
  if (value is! int || value < 0) throw const FormatException('preferences');
  return value;
}

bool _preferenceFlag(Map<String, dynamic> json, String key, bool fallback) {
  if (!json.containsKey(key)) return fallback;
  final value = json[key];
  if (value is! bool) throw const FormatException('preferences');
  return value;
}

String encodePreferences(AppPreferences value) => jsonEncode({
  'theme': value.theme.name,
  'onboardingCompleted': value.onboardingCompleted,
  'balancesHidden': value.balancesHidden,
  'sessionAlertsEnabled': value.sessionAlertsEnabled,
  'notificationPrompted': value.notificationPrompted,
  'notificationsOptInTracked': value.notificationsOptInTracked,
  'welcomeSeen': value.welcomeSeen,
  if (value.budgetDraftMinor != null)
    'budgetDraftMinor': value.budgetDraftMinor,
  if (value.pendingGoal != null) 'pendingGoal': value.pendingGoal,
  if (value.dailyLogAsked) 'dailyLogAsked': true,
  if (value.budgetAsked) 'budgetAsked': true,
  if (value.pinStepSkipped) 'pinStepSkipped': true,
  if (value.checklistHidden) 'checklistHidden': true,
  if (value.quickActionsExpanded) 'quickActionsExpanded': true,
  if (value.checklistSkipped.isNotEmpty)
    'checklistSkipped': value.checklistSkipped.toList()..sort(),
  if (value.importOffered) 'importOffered': true,
  if (value.diagnosticsEnabled) 'diagnosticsEnabled': true,
  if (value.consentCache != null) 'consentCache': value.consentCache,
});
