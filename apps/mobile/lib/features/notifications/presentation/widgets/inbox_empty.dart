import 'package:flutter/material.dart';

import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/theme/lucide_icons.g.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/tokens.g.dart';

/// Nothing to show yet: a bell and the way to choose reminders.
class InboxEmpty extends StatelessWidget {
  const InboxEmpty({required this.onChoose, super.key});

  final VoidCallback onChoose;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final s = S.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          FreevaSpace.s5,
          0,
          FreevaSpace.s5,
          // Sits a little above the middle.
          FreevaLayout.navReserve,
        ),
        child: Column(
          children: [
            Container(
              width: FreevaSpace.s12 * 2,
              height: FreevaSpace.s12 * 2,
              decoration: BoxDecoration(
                color: c.tintBlue,
                shape: BoxShape.circle,
              ),
              child: Icon(LucideIcons.bell, size: 40, color: c.tintBlueFg),
            ),
            const SizedBox(height: FreevaSpace.s4),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 280),
              child: Text(
                s.notificationsEmpty,
                textAlign: TextAlign.center,
                style: FreevaTypography.titleL.copyWith(
                  fontSize: 20,
                  height: 1.3,
                  color: c.textPrimary,
                ),
              ),
            ),
            const SizedBox(height: FreevaSpace.s2),
            TextButton(
              onPressed: onChoose,
              style: TextButton.styleFrom(
                foregroundColor: c.textLink,
                padding: const EdgeInsets.all(FreevaSpace.s3),
                textStyle: FreevaTypography.titleM.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              child: Text(s.notifyInboxChoose),
            ),
          ],
        ),
      ),
    );
  }
}
