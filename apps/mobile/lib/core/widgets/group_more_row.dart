import 'package:flutter/material.dart';

import '../theme/lucide_icons.g.dart';
import '../theme/theme_context.dart';
import '../theme/tokens.g.dart';

/// Centred "Xem cả 6 danh mục ›" at the end of a grouped list, 44 high.
class GroupMoreRow extends StatelessWidget {
  const GroupMoreRow({required this.label, required this.onTap, super.key});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      container: true,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: c.borderDivider)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: FreevaTypography.bodyS.copyWith(
                    fontWeight: FontWeight.w600,
                    color: c.textLink,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                LucideIcons.chevronRight,
                size: FreevaSize.iconXs,
                color: c.textLink,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
