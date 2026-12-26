import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/season/season.dart';
import 'package:mobile/features/season/domain/decor_tier_rules.dart';
import 'package:mobile/features/season/domain/phone_traits.dart';
import 'package:mobile/features/season/presentation/viewmodels/season_view_model.dart';
import 'package:mobile/features/settings/presentation/viewmodels/settings_view_model.dart';

import '../../support/server_config_fixture.dart';

class _Settings extends ChangeNotifier implements SettingsViewModel {
  @override
  bool festiveDecor = true;
  @override
  String? decorCap;
  @override
  String? language = 'vi';

  @override
  Future<void> setFestiveDecor(bool value) async {
    festiveDecor = value;
    notifyListeners();
  }

  @override
  Future<void> setDecorCap(String value) async {
    decorCap = value;
    notifyListeners();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Phone implements PhoneTraits {
  bool hotOrSaving = false;
  @override
  Future<PhoneSpecs?> specs() async =>
      const PhoneSpecs(memoryMb: 7600, cores: 8);
  @override
  String? region() => 'US';
  @override
  Future<bool> saving() async => hotOrSaving;
}

void main() {
  late _Settings settings;
  late _Phone phone;
  late DateTime now;

  Future<SeasonViewModel> model([Object? schedule]) async {
    final value = SeasonViewModel.withClock(
      settings,
      testServerConfigModel({
        SeasonViewModel.scheduleKey:
            schedule ?? ['2027-01-27 2027-02-15 2027-02-06: tet'],
      }),
      phone,
      now: () => now,
    );
    await value.load();
    return value;
  }

  setUp(() {
    settings = _Settings();
    phone = _Phone();
    now = DateTime(2027, 2, 6, 8);
  });

  test('wears Tết, knows mùng 1, and takes it off after the holiday', () async {
    final season = await model();
    expect(
      season.look,
      const SeasonLook(
        season: Season.tet,
        tier: DecorTier.full,
        year: 2027,
        mainDay: true,
      ),
    );
    now = DateTime(2027, 2, 7);
    await season.refresh();
    expect(season.look?.mainDay, isFalse);
    now = DateTime(2027, 2, 16);
    await season.refresh();
    expect(season.look, isNull);
  });

  test('the setting and an empty schedule both turn it off', () async {
    final season = await model();
    var told = 0;
    season.addListener(() => told++);
    await settings.setFestiveDecor(false);
    expect(season.look, isNull);
    await settings.setFestiveDecor(true);
    expect(season.look?.season, Season.tet);
    expect(told, 2);
    expect((await model(<String>[])).look, isNull);
  });

  test('slow frames lower it step by step and it stays down', () async {
    final season = await model();
    await season.reportSlow();
    expect(season.look?.tier, DecorTier.light);
    await season.reportSlow();
    expect(season.look?.tier, DecorTier.still);
    await season.reportSlow();
    expect(season.look?.tier, DecorTier.still);
    expect((await model()).look?.tier, DecorTier.still);
    // Next year starts over.
    now = DateTime(2028, 1, 26);
    final next = await model(['2028-01-16 2028-02-04 2028-01-26: tet']);
    expect(next.look?.tier, DecorTier.full);
  });

  test('battery saver holds the scene still only while it is on', () async {
    final season = await model();
    phone.hotOrSaving = true;
    await season.refresh();
    expect(season.look?.tier, DecorTier.still);
    phone.hotOrSaving = false;
    await season.refresh();
    expect(season.look?.tier, DecorTier.full);
    expect(settings.decorCap, isNull);
  });
}
