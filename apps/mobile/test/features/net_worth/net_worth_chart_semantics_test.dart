import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/net_worth/domain/net_worth_history.dart';
import 'package:mobile/features/net_worth/presentation/widgets/net_worth_chart.dart';

import '../../core/widgets/widget_test_app.dart';

void main() {
  testWidgets('MOB-P6-022 a net worth below zero is read with its minus', (
    t,
  ) async {
    NetWorthPoint point(String day, int net) => NetWorthPoint(
      asOf: day,
      assetsMinor: BigInt.zero,
      liabilitiesMinor: BigInt.zero,
      netWorthMinor: BigInt.from(net),
      investmentMinor: null,
    );
    await t.pumpWidget(
      testApp(
        NetWorthChart(
          series: NetWorthSeries(
            window: NetWorthWindow.month,
            currency: 'VND',
            points: [
              point('2026-10-31', 13000000),
              point('2026-11-10', -198000000),
            ],
          ),
          digits: 0,
          hidden: false,
          selected: 1,
          onSelect: (_) {},
        ),
      ),
    );
    expect(find.bySemanticsLabel(RegExp('đến −198')), findsOneWidget);
  });

  testWidgets('MOB-P6-023 hidden amounts are read as hidden, not left out', (
    t,
  ) async {
    NetWorthPoint point(String day) => NetWorthPoint(
      asOf: day,
      assetsMinor: BigInt.zero,
      liabilitiesMinor: BigInt.zero,
      netWorthMinor: BigInt.from(13000000),
      investmentMinor: null,
    );
    await t.pumpWidget(
      testApp(
        NetWorthChart(
          series: NetWorthSeries(
            window: NetWorthWindow.month,
            currency: 'VND',
            points: [point('2026-10-31'), point('2026-11-10')],
          ),
          digits: 0,
          hidden: true,
          selected: 1,
          onSelect: (_) {},
        ),
      ),
    );
    expect(find.bySemanticsLabel(RegExp('từ Đã ẩn đến Đã ẩn')), findsOneWidget);
  });
}
