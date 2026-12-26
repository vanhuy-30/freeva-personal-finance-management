import 'package:flutter/widgets.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/season/season_scope.dart';
import '../viewmodels/season_view_model.dart';

/// Puts the holiday look above the screens and checks it again whenever the
/// app comes back.
class SeasonHost extends StatefulWidget {
  const SeasonHost({required this.child, super.key});

  final Widget child;

  @override
  State<SeasonHost> createState() => _SeasonHostState();
}

class _SeasonHostState extends State<SeasonHost> with WidgetsBindingObserver {
  final SeasonViewModel _season = getIt<SeasonViewModel>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _season.refresh();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _season,
    builder: (context, child) => SeasonScope(
      look: _season.look,
      onSlow: _season.reportSlow,
      child: child!,
    ),
    child: widget.child,
  );
}
