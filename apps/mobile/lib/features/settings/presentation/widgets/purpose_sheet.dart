import 'package:flutter/material.dart';

import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/theme/tokens.g.dart';
import '../../../../core/widgets/freeva_button.dart';
import '../../../../core/widgets/freeva_sheet.dart';
import '../../../../core/widgets/freeva_toast.dart';
import '../../../onboarding/domain/onboarding_answers.dart';
import '../../../onboarding/presentation/widgets/purpose_cards.dart';
import '../../../profile/presentation/viewmodels/profile_view_model.dart';

/// "Mục đích sử dụng" (board MePurpose): the first-run question again, any
/// number, saved with "Lưu". Clearing every card is allowed.
Future<void> showPurposeSheet(BuildContext context, ProfileViewModel profile) {
  final s = S.of(context);
  return showFreevaSheet<void>(
    context: context,
    form: true,
    centerTitle: true,
    titleGap: FreevaSpace.s4,
    title: s.mePurpose,
    subtitle: s.mePurposeHint,
    builder: (context) => _PurposeBody(profile: profile),
  );
}

class _PurposeBody extends StatefulWidget {
  const _PurposeBody({required this.profile});

  final ProfileViewModel profile;

  @override
  State<_PurposeBody> createState() => _PurposeBodyState();
}

class _PurposeBodyState extends State<_PurposeBody> {
  late final _picked = {...?widget.profile.saved?.purposes};
  bool _saving = false;

  void _toggle(OnboardingGoal goal) => setState(() {
    if (!_picked.remove(goal)) _picked.add(goal);
  });

  Future<void> _save() async {
    setState(() => _saving = true);
    final ok = await widget.profile.savePurposes([
      for (final goal in OnboardingGoal.values)
        if (_picked.contains(goal)) goal,
    ]);
    if (!mounted) return;
    setState(() => _saving = false);
    if (!ok) {
      showFreevaToast(context, message: S.of(context).meSaveError);
      return;
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      PurposeCards(selected: _picked, onToggle: _saving ? (_) {} : _toggle),
      const SizedBox(height: FreevaSpace.s4),
      FreevaButton(
        label: S.of(context).goalSaveAction,
        size: FreevaButtonSize.l,
        expand: true,
        loading: _saving,
        onPressed: _save,
      ),
    ],
  );
}
