import 'package:flutter/material.dart';

import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/theme/lucide_icons.g.dart';
import '../../../../core/theme/tokens.g.dart';
import '../../../../core/widgets/freeva_banner.dart';
import '../viewmodels/sync_view_model.dart';

/// On the sign-in screen after a session ran out: changes made offline are
/// kept and go out once the same account signs in again. Nothing when none.
class RetainedChangesNote extends StatelessWidget {
  const RetainedChangesNote({required this.sync, super.key});

  final SyncViewModel sync;

  @override
  Widget build(BuildContext context) {
    // Only this note rebuilds when the queue changes, not the sign-in form.
    return ListenableBuilder(
      listenable: sync,
      builder: (context, _) {
        final count = sync.retainedCount;
        if (count == 0) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(top: FreevaSpace.s3),
          child: FreevaBanner(
            message: S.of(context).authPendingChanges(count),
            icon: LucideIcons.cloudOff,
            tone: FreevaBannerTone.info,
          ),
        );
      },
    );
  }
}
