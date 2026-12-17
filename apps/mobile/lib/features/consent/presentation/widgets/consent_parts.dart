import 'package:flutter/material.dart';

import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/tokens.g.dart';

/// "Cần thiết" label on the financial-data row (no switch: it is not optional
/// for the app to work).
class NecessaryChip extends StatelessWidget {
  const NecessaryChip({required this.label, super.key});
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.roleNeutralBg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Text(
          label,
          maxLines: 1,
          style: FreevaTypography.label.copyWith(
            fontWeight: FontWeight.w600,
            color: c.textSecondary,
          ),
        ),
      ),
    );
  }
}

/// 56×56 blue tile with an icon, top of the consent and paused screens.
class BigIconTile extends StatelessWidget {
  const BigIconTile({required this.icon, super.key});
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ExcludeSemantics(
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: c.tintBlue,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Icon(icon, size: 28, color: c.tintBlueFg),
      ),
    );
  }
}

/// Plain red 15/600 text action ("Xóa tài khoản", "Ngừng cho phép …").
class DangerTextAction extends StatelessWidget {
  const DangerTextAction({
    required this.label,
    required this.onTap,
    this.icon,
    super.key,
  });
  final String label;
  final IconData? icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = context.colors.statusDanger;
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        splashFactory: NoSplash.splashFactory,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 18, color: color),
                  const SizedBox(width: 8),
                ],
                Flexible(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: FreevaTypography.body.copyWith(
                      fontWeight: FontWeight.w600,
                      color: color,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Grey 15/600 text action ("Không đồng ý", "Đăng xuất"): a way out that does
/// not compete with the main button.
class QuietTextAction extends StatelessWidget {
  const QuietTextAction({required this.label, required this.onTap, super.key});
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Center(
    widthFactor: 1,
    child: Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        splashFactory: NoSplash.splashFactory,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Center(
              widthFactor: 1,
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: FreevaTypography.body.copyWith(
                  fontWeight: FontWeight.w600,
                  color: context.colors.textSecondary,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Sheet heading, centred as on the boards: 17/600 title and a 14 line.
class CenteredSheetHead extends StatelessWidget {
  const CenteredSheetHead({required this.title, required this.body, super.key});
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: FreevaTypography.titleS.copyWith(color: c.textPrimary),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          body,
          textAlign: TextAlign.center,
          style: FreevaTypography.bodyS.copyWith(
            fontSize: 14,
            color: c.textSecondary,
          ),
        ),
        const SizedBox(height: 14),
      ],
    );
  }
}
