import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/theme/lucide_icons.g.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/tokens.g.dart';
import '../../../../core/widgets/freeva_card.dart';
import '../../domain/notification_models.dart';
import '../inbox_row.dart';

enum InboxDay { today, yesterday, earlier }

/// Which group [item] belongs to, by the device's calendar.
InboxDay inboxDay(InboxNotification item, DateTime today) {
  final at = item.createdAt.toLocal();
  if (!at.isBefore(DateTime(today.year, today.month, today.day))) {
    return InboxDay.today;
  }
  if (!at.isBefore(DateTime(today.year, today.month, today.day - 1))) {
    return InboxDay.yesterday;
  }
  return InboxDay.earlier;
}

/// The reminders by day, one card each. "Đánh dấu đã đọc" sits on the first
/// group's title while something is unread.
class InboxList extends StatelessWidget {
  const InboxList({
    required this.items,
    required this.rowOf,
    required this.today,
    required this.onOpen,
    required this.onAction,
    required this.onMarkAllRead,
    super.key,
  });

  /// Newest first.
  final List<InboxNotification> items;
  final InboxRow Function(InboxNotification item) rowOf;
  final DateTime today;

  /// Null while a write is running.
  final ValueChanged<InboxNotification>? onOpen;
  final void Function(InboxNotification item, InboxRow row)? onAction;
  final VoidCallback? onMarkAllRead;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final groups = <InboxDay, List<InboxNotification>>{};
    for (final item in items) {
      (groups[inboxDay(item, today)] ??= []).add(item);
    }
    final days = [
      for (final day in InboxDay.values)
        if (groups.containsKey(day)) day,
    ];
    final unread = items.any((item) => !item.isRead);
    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.fromLTRB(
        context.screenMargin,
        0,
        context.screenMargin,
        FreevaSpace.s8,
      ),
      itemCount: days.length,
      itemBuilder: (context, index) {
        final day = days[index];
        final rows = groups[day]!;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _GroupHeader(
              title: switch (day) {
                InboxDay.today => s.txToday,
                InboxDay.yesterday => s.txYesterday,
                InboxDay.earlier => s.notifyInboxEarlier,
              },
              showMarkAll: index == 0 && unread,
              onMarkAllRead: onMarkAllRead,
            ),
            FreevaCard(
              list: true,
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  for (var i = 0; i < rows.length; i++)
                    _InboxTile(
                      key: ValueKey(rows[i].id),
                      item: rows[i],
                      row: rowOf(rows[i]),
                      time: _time(s, day, rows[i]),
                      // A line between two unread rows stays on their tint.
                      divider: i > 0,
                      tintedDivider:
                          i > 0 && !rows[i].isRead && !rows[i - 1].isRead,
                      onOpen: onOpen,
                      onAction: onAction,
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  String _time(S s, InboxDay day, InboxNotification item) {
    final at = item.createdAt.toLocal();
    final pattern = day != InboxDay.earlier
        ? 'HH:mm'
        : at.year == today.year
        ? 'dd/MM'
        : 'dd/MM/yyyy';
    return DateFormat(pattern, s.localeName).format(at);
  }
}

class _GroupHeader extends StatelessWidget {
  const _GroupHeader({
    required this.title,
    required this.showMarkAll,
    required this.onMarkAllRead,
  });

  final String title;
  final bool showMarkAll;
  final VoidCallback? onMarkAllRead;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final label = Semantics(
      header: true,
      child: Text(
        title.toUpperCase(),
        style: FreevaTypography.sectionLabel.copyWith(color: c.textSecondary),
      ),
    );
    if (!showMarkAll) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(
          FreevaSpace.s1,
          FreevaSpace.s4h,
          FreevaSpace.s1,
          FreevaSpace.s2,
        ),
        child: label,
      );
    }
    // The button's touch area sets the height of this title.
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: FreevaSize.touch),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: FreevaSpace.s1),
        child: Row(
          children: [
            Expanded(child: label),
            TextButton.icon(
              onPressed: onMarkAllRead,
              style: TextButton.styleFrom(
                foregroundColor: c.textLink,
                padding: EdgeInsets.zero,
                minimumSize: const Size(0, FreevaSize.touch),
                textStyle: FreevaTypography.bodyS.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              icon: const Icon(
                LucideIcons.checkCheck,
                size: FreevaSize.iconChip,
              ),
              label: Text(S.of(context).notifyMarkAllRead),
            ),
          ],
        ),
      ),
    );
  }
}

class _InboxTile extends StatelessWidget {
  const _InboxTile({
    required this.item,
    required this.row,
    required this.time,
    required this.divider,
    required this.tintedDivider,
    required this.onOpen,
    required this.onAction,
    super.key,
  });

  static const double _icon = 40;
  static const double _indent = FreevaSpace.s4 + _icon + FreevaSpace.s3;

  final InboxNotification item;
  final InboxRow row;
  final String time;
  final bool divider;
  final bool tintedDivider;
  final ValueChanged<InboxNotification>? onOpen;
  final void Function(InboxNotification item, InboxRow row)? onAction;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final s = S.of(context);
    final unread = !item.isRead;
    final (tint, ink) = switch (row.tone) {
      InboxTone.blue => (c.tintBlue, c.tintBlueFg),
      InboxTone.amber => (c.statusWarningBg, c.statusWarning),
      InboxTone.cyan => (c.tintCyan, c.tintCyanFg),
      InboxTone.red => (c.statusDangerBg, c.statusDanger),
      InboxTone.grey => (c.bgSubtle, c.textOnWash),
    };
    return ColoredBox(
      color: unread ? c.tintBlue : Colors.transparent,
      child: Column(
        children: [
          if (divider)
            Divider(
              height: 1,
              indent: _indent,
              color: tintedDivider ? c.borderDefault : c.listDivider,
            ),
          Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: onOpen == null ? null : () => onOpen!(item),
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  FreevaSpace.s4,
                  FreevaSpace.s3h,
                  FreevaSpace.s4,
                  // The button's 48 touch area already pads it below.
                  row.action == null ? FreevaSpace.s3h : FreevaSpace.s1h,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: _icon,
                      height: _icon,
                      decoration: BoxDecoration(
                        color: unread ? c.bgSurface : tint,
                        borderRadius: BorderRadius.circular(FreevaRadius.sm),
                      ),
                      child: Icon(
                        row.icon,
                        size: FreevaSize.iconSm,
                        color: ink,
                      ),
                    ),
                    const SizedBox(width: FreevaSpace.s3),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  row.title,
                                  style: FreevaTypography.titleM.copyWith(
                                    fontWeight: unread
                                        ? FontWeight.w600
                                        : FontWeight.w500,
                                    color: unread
                                        ? c.textPrimary
                                        : c.textOnWash,
                                  ),
                                ),
                              ),
                              if (unread) ...[
                                const SizedBox(width: FreevaSpace.s2),
                                Semantics(
                                  label: s.notifyInboxUnread,
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: c.actionPrimary,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const SizedBox.square(
                                      dimension: FreevaSpace.s2,
                                    ),
                                  ),
                                ),
                              ],
                              const SizedBox(width: FreevaSpace.s2),
                              Text(
                                time,
                                style: FreevaTypography.label.copyWith(
                                  fontWeight: FontWeight.w400,
                                  color: c.textSecondary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            row.body,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: FreevaTypography.bodyS.copyWith(
                              color: c.textSecondary,
                            ),
                          ),
                          if (row.action != null)
                            _ActionPill(
                              label: row.action == InboxAction.record
                                  ? s.homeSpendRecord
                                  : s.recPaid,
                              onPressed: onAction == null
                                  ? null
                                  : () => onAction!(item, row),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionPill extends StatelessWidget {
  const _ActionPill({required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        backgroundColor: c.buttonInkBg,
        foregroundColor: c.buttonInkFg,
        disabledForegroundColor: c.buttonInkFg,
        minimumSize: const Size(0, FreevaSize.pill),
        padding: const EdgeInsets.symmetric(horizontal: FreevaSpace.s3h),
        shape: const StadiumBorder(),
        tapTargetSize: MaterialTapTargetSize.padded,
        visualDensity: VisualDensity.standard,
        textStyle: FreevaTypography.bodyS.copyWith(fontWeight: FontWeight.w600),
      ),
      child: Text(label),
    );
  }
}
