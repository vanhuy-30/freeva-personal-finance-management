import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/core/theme/theme_context.dart';
import 'package:mobile/core/theme/tokens.g.dart';
import 'package:mobile/features/budgets/domain/pace.dart';
import 'package:mobile/features/budgets/presentation/widgets/budget_limit_row.dart';
import 'package:mobile/features/budgets/presentation/widgets/pace_labels.dart';

void main() {
  testWidgets('MOB-P6-022 one colour for one level of use; red tags only for '
      'what happened', (t) async {
    late BuildContext context;
    await t.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Builder(
          builder: (c) {
            context = c;
            return const SizedBox();
          },
        ),
      ),
    );
    final c = context.colors;
    expect(budgetUseColor(c, 7999), c.roleProgress);
    expect(budgetUseColor(c, 8800), FreevaPrimitive.amber500);
    expect(budgetUseColor(c, 10000), FreevaPrimitive.amber500);
    expect(budgetUseColor(c, 10001), c.statusDanger);
    Color tag(PaceLabel label) => paceColors(context, label).$2;
    expect(tag(PaceLabel.onTrack), c.statusSuccess);
    expect(tag(PaceLabel.fast), c.statusWarning);
    expect(tag(PaceLabel.likelyOver), c.statusWarning);
    expect(tag(PaceLabel.over), c.statusDanger);
    expect(tag(PaceLabel.short), c.statusDanger);
  });
}
