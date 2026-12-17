import 'package:flutter/widgets.dart';
import 'package:quick_actions/quick_actions.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/logging/app_logger.dart';
import '../../domain/deep_link_service.dart';
import '../../domain/quick_record_link.dart';

/// Puts "Add expense" and "Add income" on the app icon's long-press menu and
/// hands a tap to [DeepLinkService], the same path the home-screen widget uses.
///
/// Titles follow the app language, so they are set again when it changes.
class QuickRecordShortcutsHost extends StatefulWidget {
  const QuickRecordShortcutsHost({required this.child, super.key});

  final Widget child;

  @override
  State<QuickRecordShortcutsHost> createState() => _State();
}

class _State extends State<QuickRecordShortcutsHost> {
  static const _types = {
    QuickRecordLink.expense: 'record_expense',
    QuickRecordLink.income: 'record_income',
  };

  final _actions = const QuickActions();
  late final DeepLinkService _service = getIt<DeepLinkService>();
  String? _locale;

  @override
  void initState() {
    super.initState();
    _guard(
      () => _actions.initialize((type) {
        final link = _types.entries
            .where((e) => e.value == type)
            .map((e) => e.key)
            .firstOrNull;
        if (link != null) _service.openRecord(link);
      }),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final locale = Localizations.localeOf(context).languageCode;
    if (locale == _locale) return;
    _locale = locale;
    final s = S.of(context);
    _guard(
      () => _actions.setShortcutItems([
        ShortcutItem(
          type: _types[QuickRecordLink.expense]!,
          localizedTitle: s.quickActionExpense,
        ),
        ShortcutItem(
          type: _types[QuickRecordLink.income]!,
          localizedTitle: s.quickActionIncome,
        ),
      ]),
    );
  }

  /// A platform without shortcuts (or a broken channel) must not stop the app.
  Future<void> _guard(Future<void> Function() call) async {
    try {
      await call();
    } on Object catch (error, stack) {
      getIt<AppLogger>().error('quick actions failed', error, stack);
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
