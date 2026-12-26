import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

import '../../../../core/season/season.dart';
import '../../../server_config/presentation/viewmodels/server_config_view_model.dart';
import '../../../settings/presentation/viewmodels/settings_view_model.dart';
import '../../domain/decor_tier_rules.dart';
import '../../domain/phone_traits.dart';
import '../../domain/season_calendar.dart';

/// Which holiday look the app wears, and how much of it this phone draws.
@lazySingleton
class SeasonViewModel extends ChangeNotifier {
  SeasonViewModel(
    SettingsViewModel settings,
    ServerConfigViewModel config,
    PhoneTraits phone,
  ) : this.withClock(settings, config, phone);

  @visibleForTesting
  SeasonViewModel.withClock(
    this._settings,
    this._config,
    this._phone, {
    this._now = DateTime.now,
  }) {
    _settings.addListener(_update);
    _config.addListener(_update);
  }

  /// Server key: the periods; an empty list turns decorations off for all.
  static const scheduleKey = 'season.schedule';

  final SettingsViewModel _settings;
  final ServerConfigViewModel _config;
  final PhoneTraits _phone;
  final DateTime Function() _now;

  PhoneSpecs? _specs;
  bool _saving = false;
  SeasonPeriod? _period;
  SeasonLook? _look;

  SeasonLook? get look => _look;

  /// At boot. Never throws and never holds the app back for long.
  Future<void> load() async {
    _specs = await _phone.specs().timeout(
      const Duration(milliseconds: 500),
      onTimeout: () => null,
    );
    await refresh();
  }

  /// The day, the region or battery saver may have changed while the app was
  /// away.
  Future<void> refresh() async {
    _saving = await _phone.saving().timeout(
      const Duration(milliseconds: 500),
      onTimeout: () => false,
    );
    _update();
  }

  /// The scene cannot keep up: show less of it for the rest of this holiday.
  Future<void> reportSlow() async {
    final period = _period;
    if (period == null || _saving) return;
    final tier = _tierIn(period);
    if (tier == DecorTier.still) return;
    await _settings.setDecorCap(encodeTierCap(period.id, lowerTier(tier)));
  }

  DecorTier _tierIn(SeasonPeriod period) {
    final guess = tierFor(_specs);
    final cap = decodeTierCap(_settings.decorCap, period.id);
    return cap != null && cap.index < guess.index ? cap : guess;
  }

  void _update() {
    final now = _now();
    final period = !_settings.festiveDecor
        ? null
        : currentSeason(
            _config.config?.texts(scheduleKey) ?? const [],
            now: now,
            language: _settings.language ?? 'vi',
            region: _phone.region(),
          );
    _period = period;
    final next = period == null
        ? null
        : SeasonLook(
            season: period.season,
            tier: _saving ? DecorTier.still : _tierIn(period),
            year: period.mainYear,
            mainDay: period.main == seasonDay(now),
          );
    if (next == _look) return;
    _look = next;
    notifyListeners();
  }

  @override
  void dispose() {
    _settings.removeListener(_update);
    _config.removeListener(_update);
    super.dispose();
  }
}
