import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/theme/lucide_icons.g.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/widgets/freeva_dialog.dart';
import '../viewmodels/auth_view_model.dart';

/// Wraps the tab shell and offers to set the PIN again after a sign-in on a
/// phone that had one (MOB-P6-020). Waits for a tab root, like
/// `SyncDuplicateHost`.
class PinOfferHost extends StatefulWidget {
  const PinOfferHost({required this.child, super.key});

  final Widget child;

  @override
  State<PinOfferHost> createState() => _PinOfferHostState();
}

class _PinOfferHostState extends State<PinOfferHost> {
  final AuthViewModel _model = getIt<AuthViewModel>();
  var _asking = false;

  @override
  void initState() {
    super.initState();
    _model.addListener(_check);
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  @override
  void dispose() {
    _model.removeListener(_check);
    super.dispose();
  }

  Future<void> _check() async {
    if (_asking || !mounted || !_model.pinLost) return;
    if (ModalRoute.of(context)?.isCurrent != true) return;
    _asking = true;
    final s = S.of(context);
    final set = await showFreevaConfirm(
      context: context,
      title: s.pinOfferTitle,
      message: s.pinOfferBody,
      icon: LucideIcons.lock,
      iconTone: FreevaDialogTone.info,
      cancelLabel: s.authLaterLink,
      confirmLabel: s.meSecPinSetTitle,
    );
    _asking = false;
    unawaited(_model.answerPinOffer(declined: !set));
    if (set && mounted) unawaited(context.push('/me/security/pin-setup'));
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
