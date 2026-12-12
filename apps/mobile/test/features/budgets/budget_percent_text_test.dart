import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mobile/features/budgets/presentation/widgets/budget_progress_card.dart';

void main() {
  setUpAll(() => initializeDateFormatting('vi'));

  test('budget percent uses the locale decimal mark', () {
    expect(budgetPercentText(40, 'vi'), '0,4');
    expect(budgetPercentText(40, 'en'), '0.4');
  });

  test('whole percents have no decimals', () {
    expect(budgetPercentText(0, 'vi'), '0');
    expect(budgetPercentText(8000, 'vi'), '80');
    expect(budgetPercentText(12550, 'vi'), '125,5');
  });
}
