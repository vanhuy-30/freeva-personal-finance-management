import 'package:flutter/material.dart';

import '../l10n/generated/app_localizations.dart';
import '../theme/theme_context.dart';
import '../theme/tokens.g.dart';

/// Placeholder block shaped like the content it stands for. `onWash` uses
/// white 72% so the balance-card wash stays visible.
class SkeletonBox extends StatelessWidget {
  const SkeletonBox({
    this.width,
    required this.height,
    this.radius = 8,
    this.onWash = false,
    super.key,
  });

  final double? width;
  final double height;
  final double radius;
  final bool onWash;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: onWash ? c.bgSurface.withValues(alpha: .72) : c.bgSkeleton,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

/// Skeleton for transaction rows: round icon, two lines, an amount.
/// The Overview loading board uses `padding: EdgeInsets.symmetric(vertical:
/// 12)`, `dividers: true`, `fixedBlocks: true`.
class SkeletonRows extends StatelessWidget {
  const SkeletonRows({
    this.count = 3,
    this.padding = const EdgeInsets.symmetric(vertical: 10),
    this.dividers = false,
    this.fixedBlocks = false,
    super.key,
  });

  final int count;

  /// Padding of each row.
  final EdgeInsetsGeometry padding;

  /// 1 px `border.divider` line between rows.
  final bool dividers;

  /// Board block sizes: title 14 high, 120/96 wide; second line 10 high,
  /// 90/80 wide; amount 14 high, 64/56 wide. Otherwise the lines are
  /// fractions of the row width.
  final bool fixedBlocks;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      label: S.of(context).commonLoading,
      child: ExcludeSemantics(
        child: Column(
          children: [
            for (var i = 0; i < count; i++)
              Container(
                padding: padding,
                decoration: dividers && i > 0
                    ? BoxDecoration(
                        border: Border(top: BorderSide(color: c.borderDivider)),
                      )
                    : null,
                child: Row(
                  children: [
                    const SkeletonBox(width: 40, height: 40, radius: 20),
                    const SizedBox(width: FreevaSpace.s3),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: fixedBlocks
                            ? [
                                SkeletonBox(
                                  width: i.isEven ? 120 : 96,
                                  height: 14,
                                ),
                                const SizedBox(height: 6),
                                SkeletonBox(
                                  width: i.isEven ? 90 : 80,
                                  height: 10,
                                ),
                              ]
                            : [
                                FractionallySizedBox(
                                  widthFactor: i.isEven ? .6 : .5,
                                  child: const SkeletonBox(height: 12),
                                ),
                                const SizedBox(height: 6),
                                FractionallySizedBox(
                                  widthFactor: i.isEven ? .4 : .35,
                                  child: const SkeletonBox(height: 10),
                                ),
                              ],
                      ),
                    ),
                    const SizedBox(width: FreevaSpace.s3),
                    SkeletonBox(
                      width: i.isEven ? 64 : 56,
                      height: fixedBlocks ? 14 : 12,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Skeleton for a form that is loading the record it edits: a label line and
/// a field-sized block per field, in the screen margins. Holds the layout so
/// the form does not jump in when it arrives.
class SkeletonForm extends StatelessWidget {
  const SkeletonForm({this.fields = 4, super.key});

  final int fields;

  @override
  Widget build(BuildContext context) {
    final margin = context.screenMargin;
    return Semantics(
      label: S.of(context).commonLoading,
      child: ExcludeSemantics(
        child: SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(margin, FreevaSpace.s4, margin, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < fields; i++) ...[
                if (i > 0) const SizedBox(height: FreevaSpace.s5),
                SkeletonBox(width: i.isEven ? 88 : 64, height: 12),
                const SizedBox(height: FreevaSpace.s2),
                const SkeletonBox(
                  height: FreevaSize.button,
                  radius: FreevaComponent.inputRadius,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Skeleton for a page of reading text: a heading line, then paragraphs of
/// lines with a shorter last line.
class SkeletonText extends StatelessWidget {
  const SkeletonText({this.paragraphs = 3, super.key});

  final int paragraphs;

  @override
  Widget build(BuildContext context) {
    final margin = context.screenMargin;
    return Semantics(
      label: S.of(context).commonLoading,
      child: ExcludeSemantics(
        child: SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(margin, FreevaSpace.s2, margin, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const FractionallySizedBox(
                widthFactor: .55,
                child: SkeletonBox(height: 20),
              ),
              for (var p = 0; p < paragraphs; p++) ...[
                const SizedBox(height: FreevaSpace.s6),
                for (final f in [1.0, .96, 1.0, p.isEven ? .62 : .48]) ...[
                  FractionallySizedBox(
                    widthFactor: f,
                    child: const SkeletonBox(height: 12),
                  ),
                  const SizedBox(height: FreevaSpace.s2h),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}
