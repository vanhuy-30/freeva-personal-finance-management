import 'package:flutter/widgets.dart';

import 'season.dart';

/// The holiday look, above the navigator so the loading screen and Overview
/// share it. Null outside a holiday or when decorations are off.
class SeasonScope extends InheritedWidget {
  const SeasonScope({
    required this.look,
    this.onSlow,
    required super.child,
    super.key,
  });

  final SeasonLook? look;

  /// The scene cannot keep up on this phone: show less of it.
  final VoidCallback? onSlow;

  static SeasonLook? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SeasonScope>()?.look;

  static void reportSlow(BuildContext context) =>
      context.getInheritedWidgetOfExactType<SeasonScope>()?.onSlow?.call();

  @override
  bool updateShouldNotify(SeasonScope old) => old.look != look;
}
