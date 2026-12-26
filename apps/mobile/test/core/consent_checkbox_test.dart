import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/core/widgets/consent_checkbox.dart';

void main() {
  testWidgets('a screen reader hears an enabled, tappable box', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('vi'),
        localizationsDelegates: S.localizationsDelegates,
        supportedLocales: S.supportedLocales,
        home: Scaffold(
          body: ConsentCheckbox(
            checked: false,
            onChanged: (_) {},
            onTerms: () {},
            onPrivacy: () {},
          ),
        ),
      ),
    );
    final s = S.of(tester.element(find.byType(ConsentCheckbox)));
    expect(
      tester.getSemantics(find.bySemanticsLabel(s.consentLabel)),
      matchesSemantics(
        label: s.consentLabel,
        hasCheckedState: true,
        hasEnabledState: true,
        isEnabled: true,
        hasTapAction: true,
      ),
    );
    semantics.dispose();
  });
}
