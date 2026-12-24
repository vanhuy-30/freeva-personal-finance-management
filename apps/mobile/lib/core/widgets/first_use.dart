import 'package:flutter/material.dart';

import '../theme/theme_context.dart';
import '../theme/tokens.g.dart';
import 'freeva_button.dart';

/// A feature nobody has used yet: a 72 tile, a 20/600 title and one line in
/// the middle, the main button at the bottom like every form. The "+" of the
/// top bar stays away while it shows. For a search or a period with nothing
/// in it use `EmptyState`.
class FirstUse extends StatelessWidget {
  const FirstUse({
    required this.icon,
    required this.title,
    required this.body,
    required this.action,
    required this.onAction,
    this.iconBackground,
    this.iconColor,
    this.extra,
    this.margin,
    super.key,
  });

  final IconData icon;
  final String title;
  final String body;
  final String action;
  final VoidCallback? onAction;

  /// Tile colours of the feature; the money role by default.
  final Color? iconBackground;
  final Color? iconColor;

  /// Under the text: ready-made choices or a link.
  final Widget? extra;

  /// Space at the sides; the screen margin by default, 0 inside a body that
  /// already has it.
  final double? margin;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final side = margin ?? context.screenMargin;
    return Padding(
      padding: EdgeInsets.fromLTRB(side, 0, side, 28),
      child: Column(
        children: [
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: iconBackground ?? c.roleMoneyBg,
                        borderRadius: BorderRadius.circular(FreevaRadius.xl),
                      ),
                      child: Icon(
                        icon,
                        size: 32,
                        color: iconColor ?? c.roleMoney,
                      ),
                    ),
                    const SizedBox(height: 22),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: FreevaTypography.titleS.copyWith(
                        height: 26 / 20,
                        color: c.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      body,
                      textAlign: TextAlign.center,
                      style: FreevaTypography.body.copyWith(
                        height: 22 / 15,
                        color: c.textSecondary,
                      ),
                    ),
                    if (extra != null) ...[const SizedBox(height: 22), extra!],
                  ],
                ),
              ),
            ),
          ),
          FreevaButton(
            label: action,
            size: FreevaButtonSize.l,
            expand: true,
            onPressed: onAction,
          ),
        ],
      ),
    );
  }
}
