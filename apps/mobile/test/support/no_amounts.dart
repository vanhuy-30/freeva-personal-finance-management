import 'package:flutter_test/flutter_test.dart';

/// Nothing on screen, drawn or spoken, still reads like a grouped amount.
void expectNoAmounts(WidgetTester t) {
  final amount = RegExp(r'\d\.\d{3}');
  final handle = t.ensureSemantics();
  expect(find.textContaining(amount, findRichText: true), findsNothing);
  expect(find.bySemanticsLabel(amount), findsNothing);
  handle.dispose();
}
