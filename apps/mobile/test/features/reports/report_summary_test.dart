import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/money/compact_money.dart';
import 'package:mobile/features/auth/data/authorized_api.dart';
import 'package:mobile/features/auth/domain/auth_repository.dart';
import 'package:mobile/features/reports/data/report_repository_impl.dart';
import 'package:mobile/features/reports/domain/report.dart';
import 'package:mobile/features/reports/domain/report_breakdown.dart';
import 'package:mobile/features/reports/domain/report_period.dart';
import 'package:mobile/features/reports/domain/report_summary.dart';
import 'package:mobile/features/reports/domain/report_trend.dart';

BigInt b(int v) => BigInt.from(v);

ReportPeriod month(String from, String to) => ReportPeriod(
  kind: ReportPeriodKind.month,
  from: from,
  to: to,
  timezone: 'Asia/Ho_Chi_Minh',
  fiscalMonthStartDay: 1,
);

CashflowTotal total(int income, int expense, {String currency = 'VND'}) =>
    CashflowTotal(
      currency: currency,
      incomeMinor: b(income),
      expenseMinor: b(-expense),
      netMinor: b(income - expense),
    );

CashflowReport report(
  List<CashflowTotal> totals, {
  List<CashflowCategoryRow> rows = const [],
  ReportPeriod? period,
}) => CashflowReport(
  period: period ?? month('2026-10-01', '2026-10-31'),
  totals: totals,
  byCategory: rows,
  byAccount: const [],
);

CashflowCategoryRow row(
  String? id,
  String? name,
  int expense, {
  String? parent,
  String? parentName,
  int income = 0,
  int count = 1,
}) => CashflowCategoryRow(
  categoryId: id,
  parentId: parent,
  currency: 'VND',
  incomeMinor: b(income),
  expenseMinor: b(-expense),
  transactionCount: count,
  name: name,
  parentName: parentName,
);

void main() {
  group('summary figures', () {
    test(
      'average per day divides by days passed, then by the whole period',
      () {
        final p = month('2026-10-01', '2026-10-31');
        expect(averagePerDay(b(9320000), p, '2026-10-21'), b(443810));
        expect(averagePerDay(b(3100), p, '2026-11-20'), b(100));
        expect(averagePerDay(b(100), p, '2026-10-01'), b(100));
        expect(averagePerDay(b(100), p, '2026-09-30'), isNull);
      },
    );

    test('change is in basis points, rounds half away from zero and needs a before', () {
      expect(changeBps(b(9320000), b(9900000)), -586);
      expect(changeBps(b(150), b(100)), 5000);
      expect(changeBps(b(1), b(8)), -8750);
      expect(changeBps(b(1), b(3)), -6667);
      expect(changeBps(b(4), b(3)), 3333);
      expect(changeBps(b(5), b(0)), isNull);
      expect(changeBps(b(100), b(100)), 0);
    });

    test('summary reads one currency and leaves the others alone', () {
      final current = report([
        total(18500000, 9320000),
        total(50, 5, currency: 'USD'),
      ]);
      final before = report([total(0, 9900000)]);
      final vnd = reportSummary(current, 'VND', '2026-10-31', previous: before);
      expect(vnd.income, b(18500000));
      expect(vnd.remaining, b(9180000));
      expect(vnd.expenseChangeBps, -586);
      final usd = reportSummary(current, 'USD', '2026-10-31', previous: before);
      expect(usd.expenseChangeBps, isNull);
      expect(
        reportSummary(current, 'EUR', '2026-10-31').remaining,
        BigInt.zero,
      );
    });

    test(
      'compares income, saving, rate and average with the period before',
      () {
        final current = report([
          total(26000000, 19389000),
        ], period: month('2026-11-01', '2026-11-30'));
        final before = report([
          total(24500000, 17200000),
        ], period: month('2026-10-01', '2026-10-31'));
        final s = reportSummary(current, 'VND', '2026-11-21', previous: before);
        expect(s.savings, b(6611000));
        expect(s.savingsRateBps, 2543);
        expect(s.incomeChangeBps, 612); // 24,5m -> 26m: +6,12%
        expect(s.expenseChangeBps, 1273); // 17,2m -> 19,389m: +12,73%
        expect(s.savingsChangeBps, -944); // 7,3m -> 6,611m: -9,44%
        expect(s.savingsRateChangeBps, 2543 - 2980);
        // 19.389.000 over 21 days against 17.200.000 over 31 days.
        expect(s.averagePerDay, b(923286));
        expect(s.averageChangeBps, 6641);
        expect(s.walletBalance, isNull);
        expect(s.walletChangeBps, isNull);
      },
    );

    test('has no rate without income and no change from a zero before', () {
      final s = reportSummary(
        report([total(0, 500)]),
        'VND',
        '2026-10-31',
        previous: report([total(0, 0)]),
      );
      expect(s.savings, b(-500));
      expect(s.savingsRateBps, isNull);
      expect(s.incomeChangeBps, isNull);
      expect(s.expenseChangeBps, isNull);
      expect(s.savingsChangeBps, isNull);
      expect(s.savingsRateChangeBps, isNull);
      expect(s.averageChangeBps, isNull);
    });

    test('a saving that turns negative is a drop of more than 100 percent', () {
      final s = reportSummary(
        report([total(100, 150)]),
        'VND',
        '2026-10-31',
        previous: report([total(100, 50)]),
      );
      expect(s.savings, b(-50));
      expect(s.savingsChangeBps, -20000);
      expect(s.savingsRateBps, -5000);
      // From a negative saving to a positive one is an increase.
      final back = reportSummary(
        report([total(100, 50)]),
        'VND',
        '2026-10-31',
        previous: report([total(100, 150)]),
      );
      expect(back.savingsChangeBps, 20000);
    });

    test('nothing recorded the period before means no comparison at all', () {
      // A new account: last month is empty, the balance "before" is only the
      // opening balance.
      final current = CashflowReport(
        period: report(const []).period,
        totals: [total(0, 750)],
        byCategory: const [],
        byAccount: const [],
        walletBalances: [
          WalletBalance(
            currency: 'VND',
            endMinor: b(2250),
            previousEndMinor: b(3000),
          ),
        ],
      );
      for (final before in [
        report(const []),
        report([total(0, 0)]),
      ]) {
        final s = reportSummary(current, 'VND', '2026-10-31', previous: before);
        expect(s.walletBalance, b(2250));
        expect(s.expenseChangeBps, isNull);
        expect(s.averageChangeBps, isNull);
        expect(s.walletChangeBps, isNull);
      }
    });

    test('a custom range has no comparison at all', () {
      const range = ReportPeriod(
        kind: ReportPeriodKind.range,
        from: '2026-10-06',
        to: '2026-10-19',
        timezone: 'Asia/Ho_Chi_Minh',
        fiscalMonthStartDay: 1,
      );
      final s = reportSummary(
        CashflowReport(
          period: range,
          totals: [total(26000000, 19389000)],
          byCategory: const [],
          byAccount: const [],
          walletBalances: [
            WalletBalance(
              currency: 'VND',
              endMinor: b(48250000),
              previousEndMinor: b(41639000),
            ),
          ],
        ),
        'VND',
        '2026-11-21',
        previous: report([total(1, 1)]),
      );
      // The balance itself is still shown; only the comparison goes.
      expect(s.walletBalance, b(48250000));
      expect(s.savings, b(6611000));
      expect(s.savingsRateBps, isNotNull);
      expect(s.incomeChangeBps, isNull);
      expect(s.expenseChangeBps, isNull);
      expect(s.savingsChangeBps, isNull);
      expect(s.savingsRateChangeBps, isNull);
      expect(s.averageChangeBps, isNull);
      expect(s.walletChangeBps, isNull);
    });

    test(
      'wallet money: end of period, and a change only from a positive start',
      () {
        CashflowReport withBalance(int end, int before) => CashflowReport(
          period: month('2026-11-01', '2026-11-30'),
          totals: [total(1, 1)],
          byCategory: const [],
          byAccount: const [],
          walletBalances: [
            WalletBalance(
              currency: 'VND',
              endMinor: b(end),
              previousEndMinor: b(before),
            ),
            WalletBalance(
              currency: 'USD',
              endMinor: b(9),
              previousEndMinor: b(9),
            ),
          ],
        );
        final s = reportSummary(
          withBalance(48250000, 41639000),
          'VND',
          '2026-11-21',
          previous: report([total(1, 1)]),
        );
        expect(s.walletBalance, b(48250000));
        expect(s.walletChangeBps, 1588); // 41,639m -> 48,25m: +15,88%
        expect(
          reportSummary(
            withBalance(100, 0),
            'VND',
            '2026-11-21',
          ).walletChangeBps,
          isNull,
        );
        expect(
          reportSummary(
            withBalance(100, -50),
            'VND',
            '2026-11-21',
          ).walletChangeBps,
          isNull,
        );
        // A balance is shown even when the period before is unknown.
        expect(
          reportSummary(
            withBalance(100, 80),
            'VND',
            '2026-11-21',
          ).walletBalance,
          b(100),
        );
      },
    );

    test('savings rate rounds to the nearest basis point', () {
      expect(savingsRateBps(b(1), b(3)), 3333);
      expect(savingsRateBps(b(2), b(3)), 6667);
      expect(savingsRateBps(b(-1), b(3)), -3333);
      expect(savingsRateBps(b(0), b(3)), 0);
      expect(savingsRateBps(b(5), b(0)), isNull);
      expect(changeBps(b(-50), b(100)), -15000);
      expect(changeBps(b(5), b(0)), isNull);
    });

    test('picks the chosen currency, then the profile one, then the first', () {
      expect(pickCurrency(['USD', 'VND'], 'USD', 'VND'), 'USD');
      expect(pickCurrency(['USD', 'VND'], 'EUR', 'VND'), 'VND');
      expect(pickCurrency(['USD'], null, 'VND'), 'USD');
      expect(pickCurrency(const [], null, 'VND'), isNull);
    });
  });

  group('periods', () {
    test('steps a year and finds the previous range by its own length', () {
      const year = ReportPeriod(
        kind: ReportPeriodKind.year,
        from: '2026-01-01',
        to: '2026-12-31',
        timezone: 'UTC',
        fiscalMonthStartDay: 1,
      );
      expect(adjacentPeriod(year, -1)?.kind, ReportPeriodKind.year);
      expect(adjacentPeriod(year, -1)?.on, '2025-12-31');
      const range = ReportPeriod(
        kind: ReportPeriodKind.range,
        from: '2026-10-06',
        to: '2026-10-19',
        timezone: 'UTC',
        fiscalMonthStartDay: 1,
      );
      final before = previousPeriod(range)!;
      expect(before.from, '2026-09-22');
      expect(before.to, '2026-10-05');
      expect(
        previousPeriod(month('2026-10-01', '2026-10-31'))?.on,
        '2026-09-30',
      );
    });

    test('next is locked once the period holds or passes today', () {
      final p = month('2026-10-01', '2026-10-31');
      expect(reachesToday(p, '2026-10-23'), isTrue);
      expect(reachesToday(p, '2026-10-31'), isTrue);
      expect(reachesToday(p, '2026-11-01'), isFalse);
      expect(calendarDate(DateTime(2026, 3, 4)), '2026-03-04');
    });
  });

  group('breakdown', () {
    final rows = [
      row(
        'coffee',
        'Cà phê',
        1500,
        parent: 'food',
        parentName: 'Ăn uống',
        count: 3,
      ),
      row(
        'lunch',
        'Ăn trưa',
        2500,
        parent: 'food',
        parentName: 'Ăn uống',
        count: 2,
      ),
      row('rent', 'Nhà ở', 2400),
      row('bus', 'Đi lại', 1800),
      row('misc', 'Linh tinh', 900),
      row('gift', 'Quà', 600),
      row(null, null, 0, income: 5000),
    ];

    test('rolls leaves up to parents, keeps three and folds the rest', () {
      final result = reportBreakdown(
        report(const [], rows: rows),
        'VND',
        BreakdownKind.expense,
        top: 3,
      );
      expect(result.total, b(9700));
      expect(
        [for (final s in result.slices) s.name],
        ['Ăn uống', 'Nhà ở', 'Đi lại', null],
      );
      expect(result.slices.first.minor, b(4000));
      expect(result.slices.first.transactionCount, 5);
      expect(result.slices.last.categoryCount, 2);
      expect(result.slices.last.minor, b(1500));
      expect(result.slices.fold(0, (a, s) => a + s.percent), 100);
    });

    test('uncategorised income is "Khác"; other currencies are skipped', () {
      final income = reportBreakdown(
        report(const [], rows: rows),
        'VND',
        BreakdownKind.income,
        top: 3,
      );
      expect(income.slices.single.isOther, isTrue);
      expect(income.slices.single.percent, 100);
      final none = reportBreakdown(
        report(const [], rows: rows),
        'USD',
        BreakdownKind.expense,
        top: 3,
      );
      expect(none.slices, isEmpty);
      expect(none.total, BigInt.zero);
    });
  });

  group('trend', () {
    test('marks the last bar and averages every bar', () {
      TrendBucket bucket(String from, int expense) => TrendBucket(
        from: from,
        to: from,
        totals: [
          TrendTotal(
            currency: 'VND',
            incomeMinor: b(0),
            expenseMinor: b(-expense),
          ),
        ],
      );
      final series = trendSeries(
        TrendReport(
          kind: ReportPeriodKind.month,
          buckets: [
            bucket('2026-08-01', 300),
            bucket('2026-09-01', 0),
            bucket('2026-10-01', 400),
          ],
        ),
        'VND',
      );
      expect(series.bars.map((e) => e.current), [false, false, true]);
      expect(series.peak, b(400));
      expect(series.average, b(233));
      expect(series.averageCount, 3);
      expect(
        trendSeries(
          const TrendReport(kind: ReportPeriodKind.week, buckets: []),
          'VND',
        ).average,
        isNull,
      );
    });

    test('averages only from the first bar with spending', () {
      TrendBucket bucket(String from, int expense) => TrendBucket(
        from: from,
        to: from,
        totals: [
          TrendTotal(
            currency: 'VND',
            incomeMinor: b(0),
            expenseMinor: b(-expense),
          ),
        ],
      );
      TrendSeries of(List<int> expenses) => trendSeries(
        TrendReport(
          kind: ReportPeriodKind.month,
          buckets: [
            for (var i = 0; i < expenses.length; i++)
              bucket('2026-0${i + 1}-01', expenses[i]),
          ],
        ),
        'VND',
      );
      final three = of([0, 0, 0, 300, 0, 600]);
      expect(three.averageCount, 3);
      expect(three.average, b(300));
      // Only the month being viewed has data: nothing to average yet.
      final first = of([0, 0, 0, 0, 0, 1250]);
      expect(first.average, isNull);
      expect(of([0, 0, 0, 0, 0, 0]).average, isNull);
    });
  });

  group('same-day comparison', () {
    test('income, spending, saving and rate of the spec', () {
      final s = reportSummary(
        report([
          total(26000000, 22960000),
        ], period: month('2026-11-01', '2026-11-30')),
        'VND',
        '2026-11-21',
        previous: report([
          total(18500000, 14400000),
        ], period: month('2026-10-01', '2026-10-21')),
      );
      expect((s.incomeChangeBps, s.expenseChangeBps), (4054, 5944));
      expect(s.savingsChangeBps, -2585);
      expect((s.savingsRateBps, s.savingsRateChangeBps), (1169, -1047));
    });

    test('a running period is held against as many days of the last one', () {
      final query = comparableRange(
        month('2026-10-01', '2026-10-31'),
        month('2026-11-01', '2026-11-30'),
        '2026-11-21',
      );
      expect((query!.from, query.to), ('2026-10-01', '2026-10-21'));
    });

    test('a shorter previous period stops at its last day', () {
      final query = comparableRange(
        month('2026-02-01', '2026-02-28'),
        month('2026-03-01', '2026-03-31'),
        '2026-03-31',
      );
      expect((query!.from, query.to), ('2026-02-01', '2026-02-28'));
    });

    test('a finished period keeps the whole previous one', () {
      expect(
        comparableRange(
          month('2026-09-01', '2026-09-30'),
          month('2026-10-01', '2026-10-31'),
          '2026-11-21',
        ),
        isNull,
      );
    });

    test('the running bar stays out of the average', () {
      TrendBucket bucket(String from, String to, int expense) => TrendBucket(
        from: from,
        to: to,
        totals: [
          TrendTotal(
            currency: 'VND',
            incomeMinor: b(0),
            expenseMinor: b(-expense),
          ),
        ],
      );
      final series = trendSeries(
        TrendReport(
          kind: ReportPeriodKind.month,
          buckets: [
            bucket('2026-09-01', '2026-09-30', 200),
            bucket('2026-10-01', '2026-10-31', 400),
            bucket('2026-11-01', '2026-11-30', 9000),
          ],
        ),
        'VND',
        today: '2026-11-21',
      );
      expect(series.average, b(300));
      expect(series.averageCount, 2);
    });
  });

  group('compact money', () {
    const units = CompactUnits(thousand: 'k', million: 'tr', billion: 'tỷ');
    String short(int minor, [int digits = 0]) =>
        compactMoney(b(minor), digits, 'vi', units);

    test('keeps three significant digits', () {
      expect(short(9320000), '9,32tr');
      expect(short(10600000), '10,6tr');
      expect(short(7800000), '7,8tr');
      expect(short(450000), '450k');
      expect(short(1250000000), '1,25tỷ');
      expect(short(999), '999');
      expect(short(-2000000), '2tr');
    });

    test('rolls 999.9k up and reads minor digits', () {
      expect(short(999950), '1tr');
      expect(short(1250000, 2), '12,5k');
    });

    test('keeps cents below a thousand for currencies that have them', () {
      expect(short(1250, 2), '12,5');
      expect(short(125, 2), '1,25');
      expect(short(45075, 2), '451');
      expect(short(1200, 2), '12');
      expect(short(99999, 2), '1k');
    });
  });

  test('parses the trend response and category counts', () async {
    final api = _Api({
      'reports/trend?period=month&on=2026-10-31': {
        'kind': 'month',
        'buckets': [
          {
            'from': '2026-10-01',
            'to': '2026-10-31',
            'totals': [
              {'currency': 'VND', 'incomeMinor': '5', 'expenseMinor': '-7'},
            ],
          },
        ],
      },
    });
    final result = await ReportRepositoryImpl(api)
        .trend(ReportPeriodKind.month, on: '2026-10-31');
    final trend = result.getOrElse(() => throw StateError('failed'));
    expect(trend.buckets.single.expenseOf('VND'), b(7));
    expect(trend.buckets.single.expenseOf('USD'), BigInt.zero);
    final broken = await ReportRepositoryImpl(_Api({}))
        .trend(ReportPeriodKind.week);
    expect(broken.isLeft(), isTrue);
  });
}

class _Api implements AuthorizedApi {
  _Api(this.responses);

  final Map<String, Map<String, dynamic>> responses;

  @override
  Future<Either<AuthFailure, Map<String, dynamic>>> request(
    String method,
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? headers,
  }) async {
    final json = responses[path];
    return json == null
        ? left(const AuthFailure(AuthError.unavailable))
        : right(json);
  }
}
