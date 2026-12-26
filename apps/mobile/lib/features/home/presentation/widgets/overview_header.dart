import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:mobile/core/theme/lucide_icons.g.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/season/season.dart';
import '../../../../core/season/season_text.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/tokens.g.dart';
import '../../../../core/widgets/freeva_icon_button.dart';
import '../../../notifications/presentation/viewmodels/notification_view_model.dart';

/// "Thứ Ba, 21/10" · "Chào Minh", search and the notification bell. On a
/// holiday the greeting joins the date and the title is the holiday wish.
class OverviewHeader extends StatelessWidget {
  const OverviewHeader({
    required this.name,
    required this.today,
    this.look,
    super.key,
  });

  final String? name;
  final DateTime today;

  /// The holiday whose scene is behind this header.
  final SeasonLook? look;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.colors;
    final locale = Localizations.localeOf(context).toString();
    final date = toBeginningOfSentenceCase(
      DateFormat(s.homeDatePattern, locale).format(today),
    );
    final look = this.look;
    final greeting = name == null ? s.homeGreetingAnon : s.homeGreeting(name!);
    final wish = look == null ? null : seasonTitle(s, look.season);
    final day = look != null && look.mainDay
        ? seasonDayName(s, look.season) ?? date
        : date;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                wish == null ? date : s.seasonGreetingLine(greeting, day),
                maxLines: wish == null ? null : 1,
                overflow: wish == null ? null : TextOverflow.ellipsis,
                style: FreevaTypography.bodyS.copyWith(
                  height: 1.2,
                  color: wish == null ? c.textSecondary : c.balanceCardFg,
                ),
              ),
              Semantics(
                header: true,
                child: Text(
                  wish ?? greeting,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style:
                      (context.isCompactScreen
                              ? FreevaTypography.headlineCompact
                              : FreevaTypography.headline)
                          .copyWith(color: c.textPrimary),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: FreevaSpace.s3),
        FreevaIconButton(
          icon: LucideIcons.search,
          label: s.homeSearch,
          onPressed: () => context.push('/transactions/search'),
        ),
        const SizedBox(width: FreevaSpace.s3),
        const _Bell(),
      ],
    );
  }
}

class _Bell extends StatelessWidget {
  const _Bell();

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    Widget bell({bool unread = false}) => FreevaIconButton(
      icon: LucideIcons.bell,
      label: unread ? s.homeNotificationsUnread : s.homeNotifications,
      dot: unread,
      onPressed: () => context.push('/notifications'),
    );
    if (!getIt.isRegistered<NotificationViewModel>()) return bell();
    final model = getIt<NotificationViewModel>();
    return ListenableBuilder(
      listenable: model,
      builder: (_, _) => bell(unread: model.hasUnread),
    );
  }
}
