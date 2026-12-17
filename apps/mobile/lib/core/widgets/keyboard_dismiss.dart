import 'package:flutter/widgets.dart';

/// Closes the soft keyboard. Flutter does not unfocus a field on a tap
/// elsewhere on phones, so every field passes this to `onTapOutside`.
void dismissKeyboard([PointerDownEvent? _]) =>
    FocusManager.instance.primaryFocus?.unfocus();

/// Closes the keyboard when a tap lands on blank space (not on a button, a
/// list row or a field). Wrapped once around the whole app.
class KeyboardDismissOnTap extends StatelessWidget {
  const KeyboardDismissOnTap({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.translucent,
    onTap: dismissKeyboard,
    child: child,
  );
}
