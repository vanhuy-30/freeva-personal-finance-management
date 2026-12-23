import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

import '../../../notifications/domain/notification_models.dart';
import '../../../notifications/domain/notification_use_cases.dart';
import '../../../settings/domain/settings_use_cases.dart';

/// Follow-up of the first run on Tổng quan: offers the daily log reminder once
/// after the first transaction to people who picked "Chi tiêu và ngân sách".
@lazySingleton
class FirstRunNudgesViewModel extends ChangeNotifier {
  FirstRunNudgesViewModel(this._settings, this._notifications);

  final SettingsUseCases _settings;
  final NotificationUseCases _notifications;

  bool _checking = false;
  bool _askingLog = false;

  /// Called after each Overview load; may set [askDailyLog].
  Future<void> check({
    required bool trackGoal,
    required bool hasTransactions,
  }) async {
    if (_checking || _askingLog || !trackGoal || !hasTransactions) return;
    _checking = true;
    try {
      final prefs = (await _settings.load()).fold((_) => null, (p) => p);
      if (prefs == null || prefs.dailyLogAsked) return;
      // "Asked" lives on this phone only; the reminder itself is on the
      // account. After a reinstall it may already be on: do not ask again.
      final on = await _reminderOn();
      if (on == null) return;
      if (on) {
        await _settings.save(prefs.copyWith(dailyLogAsked: true));
        return;
      }
      _askingLog = true;
      notifyListeners();
    } finally {
      _checking = false;
    }
  }

  /// Whether the account has the daily reminder on; null when that could
  /// not be read (offline), so nothing is asked or remembered this time.
  Future<bool?> _reminderOn() async {
    final result = await _notifications.preferences();
    return result.fold<bool?>(
      (_) => null,
      (p) => p.toggle(NotificationKind.dailyLog)?.enabled ?? false,
    );
  }

  /// True while the reminder sheet should open (once).
  bool get askDailyLog => _askingLog;

  /// The reminder sheet was answered or closed: never offer it again.
  Future<void> dailyLogAnswered() async {
    _askingLog = false;
    final prefs = (await _settings.load()).fold((_) => null, (p) => p);
    if (prefs != null && !prefs.dailyLogAsked) {
      await _settings.save(prefs.copyWith(dailyLogAsked: true));
    }
    notifyListeners();
  }
}
