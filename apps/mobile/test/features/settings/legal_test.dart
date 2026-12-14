import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/features/settings/domain/app_preferences.dart';
import 'package:mobile/features/settings/domain/legal_markdown.dart';
import 'package:mobile/features/settings/presentation/pages/legal_page.dart';

void main() {
  test('the app copies are the published docs/legal texts', () {
    for (final name in [
      'terms-of-service',
      'terms-of-service.en',
      'privacy-policy',
      'privacy-policy.en',
    ]) {
      expect(
        File('assets/legal/$name.md').readAsStringSync(),
        File('../../docs/legal/$name.md').readAsStringSync(),
        reason: 'copy docs/legal/$name.md to assets/legal/',
      );
    }
  });

  test('markdown blocks: headings, paragraphs, lists, tables, bold', () {
    final blocks = parseLegalMarkdown('''
# TITLE

**Phiên bản:** 1.0  
**Ngày:** 01/01/2027

## 1. Mục

- một
- hai

1. đầu
2. sau

| A | B |
|---|---|
| x | y |
''');
    expect(blocks[0], isA<LegalHeading>());
    expect((blocks[1] as LegalParagraph).lines, hasLength(2));
    expect((blocks[2] as LegalHeading).level, 2);
    expect((blocks[3] as LegalList).items, ['một', 'hai']);
    final ordered = blocks[4] as LegalList;
    expect(ordered.ordered, isTrue);
    expect(ordered.items.first, '1. đầu');
    final table = blocks[5] as LegalTable;
    expect(table.header, ['A', 'B']);
    expect(table.rows.single, ['x', 'y']);
    expect(legalSpans('a **b** c').map((s) => s.bold), [false, true, false]);
  });

  testWidgets('the terms page shows the official text', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('vi'),
        localizationsDelegates: S.localizationsDelegates,
        supportedLocales: S.supportedLocales,
        home: LegalPage(document: LegalDocument.terms),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('ĐIỀU KHOẢN SỬ DỤNG FREEVA'), findsOneWidget);
    expect(find.textContaining('Bản nháp'), findsNothing);
  });

  testWidgets('English app language shows the English text', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: S.localizationsDelegates,
        supportedLocales: S.supportedLocales,
        home: LegalPage(document: LegalDocument.privacy),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('FREEVA PRIVACY POLICY'), findsOneWidget);
  });
}
