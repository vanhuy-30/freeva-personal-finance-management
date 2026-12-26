import 'package:flutter/material.dart';
import 'package:mobile/core/theme/lucide_icons.g.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/theme/tokens.g.dart';
import '../../domain/auth_repository.dart';
import '../pages/auth_page.dart';
import '../pages/lock_page.dart';
import '../pages/password_lock_page.dart';
import '../pages/setup_page.dart';
import '../viewmodels/auth_view_model.dart';
import '../../../../core/widgets/freeva_loading_screen.dart';

/// How long the app may stay in the background before it asks for the PIN,
/// Face ID or the sign-in again. Short trips (a message, a bank app for an OTP) resume where
/// the person was; the screen is still covered while away.
const appLockDelay = Duration(minutes: 15);

class AuthGate extends StatefulWidget {
  const AuthGate({
    required this.child,
    this.lockAfter = appLockDelay,
    this.clock = DateTime.now,
    super.key,
  });
  final Widget child;
  final Duration lockAfter;

  /// Tests pass their own clock.
  final DateTime Function() clock;
  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> with WidgetsBindingObserver {
  late final AuthViewModel _model;
  bool _covered = false;

  /// When the app left the foreground; null while it is in front.
  DateTime? _leftAt;
  @override
  void initState() {
    super.initState();
    _model = getIt<AuthViewModel>();
    WidgetsBinding.instance.addObserver(this);
    _model.initialize();
  }

  /// `inactive` is not "left the app": iOS reports it while a system dialog
  /// (the notification-permission prompt) or the control centre is up, and
  /// covering the app then blanked the screen behind the prompt and locked
  /// the session. Only a real trip to the background covers the app (the
  /// app-switcher snapshot is covered natively too, AppDelegate); it locks
  /// only when the trip lasted [AuthGate.lockAfter] or more.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive) return;
    final covered = state != AppLifecycleState.resumed;
    if (covered) {
      _leftAt ??= widget.clock();
    } else {
      final left = _leftAt;
      _leftAt = null;
      if (left != null && widget.clock().difference(left) >= widget.lockAfter) {
        _model.lock();
        if (_model.stage == AuthStage.locked) _closeOverlays();
      }
    }
    setState(() => _covered = covered);
  }

  /// Sheets, dialogs and pages pushed by hand sit above every gate, so the
  /// lock screen alone would leave them readable.
  void _closeOverlays() => Navigator.maybeOf(
    context,
    rootNavigator: true,
  )?.popUntil((route) => route.isFirst || route.settings is Page);

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _model,
    builder: (context, _) {
      final page = !_model.ready
          ? const Scaffold(body: FreevaLoadingScreen())
          : switch (_model.stage) {
              AuthStage.signedOut => AuthPage(model: _model),
              AuthStage.setup => SetupPage(model: _model),
              AuthStage.locked =>
                _model.hasPin
                    ? LockPage(model: _model)
                    : PasswordLockPage(model: _model),
              AuthStage.unlocked => widget.child,
            };
      // A short fade from the lock screen into the app instead of a hard cut.
      final content = AnimatedSwitcher(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : FreevaMotion.fast,
        child: KeyedSubtree(
          key: ValueKey(_model.ready ? _model.stage : null),
          child: page,
        ),
      );
      // The cover goes on top of the page instead of replacing it: swapping
      // it out threw the page's state away on every trip to the background
      // (typed text, the chosen kind of investment, an open keyboard).
      return Stack(
        fit: StackFit.expand,
        children: [
          content,
          if (_covered)
            const Scaffold(body: Center(child: Icon(LucideIcons.lock))),
        ],
      );
    },
  );
}
