import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/season/frame_watch.dart';
import 'package:mobile/core/season/season.dart';
import 'package:mobile/features/season/domain/decor_tier_rules.dart';
import 'package:mobile/features/season/domain/season_calendar.dart';

const _tet = '2027-01-27 2027-02-15 2027-02-06: tet';

Season? _on(
  DateTime now, {
  List<String> schedule = const [_tet],
  String language = 'vi',
  String? region = 'VN',
}) => currentSeason(
  schedule,
  now: now,
  language: language,
  region: region,
)?.season;

void main() {
  test('a period runs from the first day through the last, local time', () {
    expect(_on(DateTime(2027, 1, 26, 23, 59)), isNull);
    expect(_on(DateTime(2027, 1, 27)), Season.tet);
    expect(_on(DateTime(2027, 2, 15, 23, 59)), Season.tet);
    expect(_on(DateTime(2027, 2, 16)), isNull);
    expect(_on(DateTime(2027, 2, 6), schedule: const []), isNull);
  });

  test('rows this version cannot read are skipped', () {
    expect(
      _on(
        DateTime(2027, 2, 6),
        schedule: const [
          'soon: tet',
          '2027-02-01 2027-02-28 2027-02-14: valentine',
          _tet,
        ],
      ),
      Season.tet,
    );
  });

  test('who sees which holiday', () {
    bool sees(Season season, String language, String? region) =>
        seasonIsFor(season, language: language, region: region);
    for (final season in [Season.newYear, Season.christmas]) {
      expect(sees(season, 'en', 'US'), isTrue);
    }
    for (final season in [Season.tet, Season.midAutumn]) {
      expect(sees(season, 'vi', 'US'), isTrue);
      expect(sees(season, 'en', 'VN'), isTrue);
      expect(sees(season, 'en', 'US'), isFalse);
      expect(sees(season, 'en', null), isFalse);
    }
    for (final season in [Season.reunification, Season.national]) {
      expect(sees(season, 'en', 'VN'), isTrue);
      expect(sees(season, 'vi', 'US'), isFalse);
      expect(sees(season, 'vi', null), isFalse);
    }
  });

  test('first guess at the phone', () {
    DecorTier android(int memory, {int cores = 8, bool low = false}) =>
        tierFor(PhoneSpecs(memoryMb: memory, cores: cores, lowMemory: low));
    expect(android(2800), DecorTier.still);
    expect(android(3700), DecorTier.light);
    expect(android(5700), DecorTier.light);
    expect(android(7400), DecorTier.full);
    expect(android(7400, cores: 4), DecorTier.still);
    expect(android(7400, low: true), DecorTier.still);
    expect(
      tierFor(const PhoneSpecs(memoryMb: 2900, cores: 6, apple: true)),
      DecorTier.light,
    );
    expect(
      tierFor(const PhoneSpecs(memoryMb: 3700, cores: 6, apple: true)),
      DecorTier.full,
    );
    expect(tierFor(null), DecorTier.light);
  });

  test('a lowered tier belongs to one holiday of one year', () {
    final stored = encodeTierCap('tet 2027-01-27', DecorTier.light);
    expect(decodeTierCap(stored, 'tet 2027-01-27'), DecorTier.light);
    expect(decodeTierCap(stored, 'tet 2028-01-16'), isNull);
    expect(decodeTierCap(null, 'tet 2027-01-27'), isNull);
  });

  group('frame watch', () {
    const fast = Duration(milliseconds: 8), slow = Duration(milliseconds: 40);
    bool run(FrameWatch watch, int frames, int slowEvery) {
      var reported = false;
      for (var i = 0; i < frames; i++) {
        final late = slowEvery > 0 && i % slowEvery == 0;
        if (watch.add(late ? slow : fast)) reported = true;
      }
      return reported;
    }

    test('smooth, or a rare slow frame: fine', () {
      expect(run(FrameWatch(), 900, 0), isFalse);
      expect(run(FrameWatch(), 900, 15), isFalse);
    });

    test('one slow window is forgiven, two in a row are not', () {
      final watch = FrameWatch();
      expect(run(watch, FrameWatch.window, 2), isFalse);
      expect(run(watch, FrameWatch.window, 0), isFalse);
      expect(run(watch, FrameWatch.window, 2), isFalse);
      expect(run(watch, FrameWatch.window, 2), isTrue);
    });
  });
}
