import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/theme/lucide_icons.g.dart';
import 'package:mobile/core/widgets/first_use.dart';
import 'package:mobile/core/widgets/freeva_button.dart';

import 'widget_test_app.dart';

void main() {
  Widget page({Widget? extra, VoidCallback? onAction}) => testApp(
    FirstUse(
      icon: LucideIcons.tag,
      title: 'Chưa có nhãn',
      body: 'Nhãn gom các giao dịch lại.',
      action: 'Thêm nhãn',
      onAction: onAction ?? () {},
      extra: extra,
    ),
  );

  testWidgets('MOB-P6-022 text in the middle, the main button at the bottom', (
    t,
  ) async {
    var taps = 0;
    await t.pumpWidget(
      page(extra: const Text('extra'), onAction: () => taps++),
    );
    final screen = t.getSize(find.byType(FirstUse));
    final button = t.getRect(find.byType(FreevaButton));
    expect(button.bottom, closeTo(screen.height - 28, 1));
    expect(button.left, 20);
    expect(find.text('extra'), findsOneWidget);
    await t.tap(find.text('Thêm nhãn'));
    expect(taps, 1);
  });

  testWidgets('MOB-P6-022 scrolls instead of overflowing on a short screen', (
    t,
  ) async {
    t.view.physicalSize = const Size(320, 260);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(page());
    expect(t.takeException(), isNull);
  });
}
