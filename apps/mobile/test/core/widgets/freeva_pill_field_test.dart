import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/theme/lucide_icons.g.dart';
import 'package:mobile/core/widgets/freeva_pill_field.dart';

import 'widget_test_app.dart';

void main() {
  testWidgets(
    'Next from a password field goes to the next field, not the eye button',
    (tester) async {
      await tester.pumpWidget(
        testApp(
          const Column(
            children: [
              FreevaPillField(
                label: 'Mật khẩu',
                icon: LucideIcons.lock,
                obscure: true,
                textInputAction: TextInputAction.next,
              ),
              FreevaPillField(
                label: 'Nhập lại mật khẩu',
                icon: LucideIcons.lock,
                obscure: true,
              ),
            ],
          ),
        ),
      );
      await tester.tap(find.byType(TextField).first);
      await tester.pump();
      await tester.testTextInput.receiveAction(TextInputAction.next);
      await tester.pump();

      final fields = tester
          .widgetList<TextField>(find.byType(TextField))
          .toList();
      final editable = tester
          .widgetList<EditableText>(find.byType(EditableText))
          .toList();
      expect(fields, hasLength(2));
      expect(editable[1].focusNode.hasFocus, isTrue);
    },
  );
}
