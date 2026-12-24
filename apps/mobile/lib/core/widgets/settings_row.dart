import 'package:flutter/material.dart';
import 'package:mobile/core/theme/lucide_icons.g.dart';

import '../theme/theme_context.dart';
import '../theme/tokens.g.dart';
import 'freeva_switch.dart';

/// Settings row, 56 high, 32 icon tile, 12 between parts. Trailing is one of:
/// a [FreevaSwitch]
/// ([SettingsRow.toggle]), a value + chevron, a chevron, or nothing.
/// `destructive` rows go last and use the error colour.
class SettingsRow extends StatelessWidget {
  const SettingsRow({
    required this.icon,
    required this.title,
    this.value,
    this.onTap,
    this.chevron = true,
    this.destructive = false,
    this.trailing,
    this.subtitle,
    this.subtitleLink,
    this.onSubtitleLink,
    this.accent = false,
    this.tint,
    this.minHeight = FreevaSize.row,
    super.key,
  });

  SettingsRow.toggle({
    required this.icon,
    required this.title,
    required bool on,
    required ValueChanged<bool> onChanged,
    this.subtitle,
    this.subtitleLink,
    this.onSubtitleLink,
    this.accent = false,
    this.tint,
    this.minHeight = FreevaSize.row,
    super.key,
  }) : value = null,
       chevron = false,
       destructive = false,
       onTap = (() => onChanged(!on)),
       trailing = FreevaSwitch(
         value: on,
         onChanged: onChanged,
         // With a link in it the row cannot be read as one switch.
         label: subtitleLink == null ? null : title,
       );

  final IconData icon;
  final String title;
  final String? value;
  final VoidCallback? onTap;
  final bool chevron;
  final bool destructive;
  final Widget? trailing;

  /// One short line under the title.
  final String? subtitle;

  /// Tappable text (`text.link`, 600) right after [subtitle], e.g. a time
  /// that opens a picker. Needs [onSubtitleLink].
  final String? subtitleLink;
  final VoidCallback? onSubtitleLink;

  /// Coloured icon tile (money setup) instead of the grey one (app settings).
  final bool accent;

  /// Tile colours (background, glyph), e.g. `(c.statusWarningBg,
  /// c.statusWarning)`. Overrides [accent]; ignored for [destructive] rows.
  final (Color, Color)? tint;

  /// Row minimum height: 56, or 54 / 60 on some boards.
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final fg = destructive ? c.statusDanger : c.textPrimary;
    final (tileBg, tileFg) = destructive
        ? (c.statusDangerBg, fg)
        : tint ??
              (accent
                  ? (c.roleMoneyBg, c.roleMoney)
                  : (c.roleNeutralBg, c.roleNeutral));
    const gap = SizedBox(width: FreevaSpace.s3);
    final row = InkWell(
      onTap: onTap,
      splashFactory: NoSplash.splashFactory,
      highlightColor: c.bgSubtle,
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: minHeight),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: FreevaSpace.s4,
            vertical: 6,
          ),
          child: Row(
            children: [
              Container(
                width: FreevaSize.iconTile,
                height: FreevaSize.iconTile,
                decoration: BoxDecoration(
                  color: tileBg,
                  borderRadius: BorderRadius.circular(FreevaRadius.xs),
                ),
                child: Icon(icon, size: FreevaSize.iconSm, color: tileFg),
              ),
              gap,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: FreevaTypography.body.copyWith(
                        color: fg,
                        fontWeight: destructive ? FontWeight.w500 : null,
                      ),
                    ),
                    if (subtitle != null || subtitleLink != null) ...[
                      const SizedBox(height: 2),
                      _subtitle(c),
                    ],
                  ],
                ),
              ),
              if (value != null)
                // Wraps (never cut) when text is large and the title is long.
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.sizeOf(context).width * .45,
                  ),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.only(
                      start: FreevaSpace.s3,
                    ),
                    child: Text(
                      value!,
                      textAlign: TextAlign.end,
                      style: FreevaTypography.body.copyWith(
                        fontSize: 14,
                        color: c.textSecondary,
                      ),
                    ),
                  ),
                ),
              if (trailing != null) ...[gap, trailing!],
              if (chevron && trailing == null && !destructive) ...[
                gap,
                Icon(
                  LucideIcons.chevronRight,
                  size: FreevaSize.iconChip,
                  color: c.textSecondary,
                ),
              ],
            ],
          ),
        ),
      ),
    );
    // Read as one thing: a button, or a switch with its state.
    if (subtitleLink != null) return row;
    return MergeSemantics(
      child: Semantics(
        button: onTap != null && trailing is! FreevaSwitch ? true : null,
        child: row,
      ),
    );
  }

  Widget _subtitle(FreevaColors c) {
    final style = FreevaTypography.label.copyWith(
      fontWeight: FontWeight.w400,
      color: c.textSecondary,
    );
    final text = subtitle == null || subtitle!.isEmpty
        ? null
        : Text(
            subtitle!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: style,
          );
    final link = subtitleLink;
    if (link == null) return text ?? const SizedBox.shrink();
    return Row(
      children: [
        if (text != null) Flexible(child: text),
        Semantics(
          button: true,
          label: link,
          excludeSemantics: true,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onSubtitleLink,
            child: Text(
              link,
              maxLines: 1,
              style: style.copyWith(
                fontWeight: FontWeight.w600,
                color: c.textLink,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
