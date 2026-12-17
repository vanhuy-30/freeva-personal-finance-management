import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/widgets/keyboard_dismiss.dart';

void main() {
  testWidgets('tap on blank space closes the keyboard, tap on field keeps it', (
    tester,
  ) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: KeyboardDismissOnTap(
          child: Scaffold(
            body: Column(
              children: [
                TextField(focusNode: focus),
                const Expanded(child: SizedBox.expand()),
              ],
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byType(TextField));
    await tester.pump();
    expect(focus.hasFocus, isTrue);

    await tester.tap(find.byType(TextField));
    await tester.pump();
    expect(focus.hasFocus, isTrue);

    await tester.tapAt(const Offset(200, 400));
    await tester.pump();
    expect(focus.hasFocus, isFalse);
  });

  testWidgets('onTapOutside handler unfocuses', (tester) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              TextField(focusNode: focus, onTapOutside: dismissKeyboard),
              ElevatedButton(onPressed: () {}, child: const Text('go')),
            ],
          ),
        ),
      ),
    );
    await tester.tap(find.byType(TextField));
    await tester.pump();
    expect(focus.hasFocus, isTrue);
    await tester.tap(find.text('go'));
    await tester.pump();
    expect(focus.hasFocus, isFalse);
  });
}
