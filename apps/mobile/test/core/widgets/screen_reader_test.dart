import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/theme/lucide_icons.g.dart';
import 'package:mobile/core/widgets/freeva_icon_button.dart';
import 'package:mobile/core/widgets/freeva_nav_parts.dart';
import 'package:mobile/core/widgets/settings_row.dart';

import 'widget_test_app.dart';

void main() {
  testWidgets('MOB-P6-022 icon buttons say their name once', (t) async {
    final handle = t.ensureSemantics();
    await t.pumpWidget(
      testApp(
        Column(
          children: [
            const Text('Tài sản ròng'),
            FreevaIconButton(
              icon: LucideIcons.eye,
              label: 'Ẩn số dư',
              onPressed: () {},
            ),
            NavAddButton(label: 'Ghi giao dịch', onTap: () {}),
          ],
        ),
      ),
    );
    for (final label in ['Ẩn số dư', 'Ghi giao dịch']) {
      final data = t
          .getSemantics(find.bySemanticsLabel(label))
          .getSemanticsData();
      expect(data.label, label);
      expect(data.tooltip, isEmpty);
      expect(data.flagsCollection.isButton, isTrue);
      expect(data.hasAction(SemanticsAction.tap), isTrue);
    }
    handle.dispose();
  });

  testWidgets('MOB-P6-022 a settings row is one button with its value', (
    t,
  ) async {
    final handle = t.ensureSemantics();
    await t.pumpWidget(
      testApp(
        SettingsRow(
          icon: LucideIcons.tag,
          title: 'Ngôn ngữ',
          value: 'Tiếng Việt',
          onTap: () {},
        ),
      ),
    );
    final data = t
        .getSemantics(find.bySemanticsLabel('Ngôn ngữ\nTiếng Việt'))
        .getSemanticsData();
    expect(data.flagsCollection.isButton, isTrue);
    expect(data.hasAction(SemanticsAction.tap), isTrue);
    handle.dispose();
  });

  testWidgets('MOB-P6-022 a switch row says its name with its state', (
    t,
  ) async {
    final handle = t.ensureSemantics();
    await t.pumpWidget(
      testApp(
        SettingsRow.toggle(
          icon: LucideIcons.bell,
          title: 'Thông báo',
          on: true,
          onChanged: (_) {},
        ),
      ),
    );
    final data = t
        .getSemantics(find.bySemanticsLabel('Thông báo'))
        .getSemanticsData();
    expect(data.flagsCollection.isToggled, Tristate.isTrue);
    expect(data.flagsCollection.isButton, isFalse);
    handle.dispose();
  });
}
