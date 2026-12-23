import 'package:flutter/material.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/widgets/error_retry.dart';
import '../pages/consent_page.dart';
import '../pages/paused_page.dart';
import '../viewmodels/consent_view_model.dart';
import '../../../../core/widgets/freeva_loading_screen.dart';

/// Sits under the unlock gate (MOB-P6-010): nothing of the app shows until the
/// person has agreed to this version of the consent, and while they have
/// stopped allowing processing only "Freeva đang tạm dừng" shows. Asks again on
/// resume so a change made on another phone shows up.
class ConsentGate extends StatefulWidget {
  const ConsentGate({required this.child, super.key});
  final Widget child;

  @override
  State<ConsentGate> createState() => _ConsentGateState();
}

class _ConsentGateState extends State<ConsentGate> with WidgetsBindingObserver {
  final ConsentViewModel _model = getIt<ConsentViewModel>();

  /// From "Cho phép lại": the consent screen instead of the paused one.
  bool _reviewing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _model.begin();
    _model.load();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _model.load();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _model,
    builder: (context, _) {
      switch (_model.stage) {
        case ConsentStage.active:
          return widget.child;
        case ConsentStage.required:
          return const ConsentPage();
        case ConsentStage.paused:
          return _reviewing
              ? ConsentPage(onBack: () => setState(() => _reviewing = false))
              : PausedPage(
                  onAllowAgain: () => setState(() => _reviewing = true),
                );
        case ConsentStage.loading:
          return const Scaffold(body: FreevaLoadingScreen());
        case ConsentStage.failed:
          final s = S.of(context);
          return Scaffold(
            body: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Center(
                  child: ErrorRetry(
                    title: s.consentLoadErrorTitle,
                    message: s.consentLoadErrorBody,
                    onRetry: _model.load,
                  ),
                ),
              ),
            ),
          );
      }
    },
  );
}
