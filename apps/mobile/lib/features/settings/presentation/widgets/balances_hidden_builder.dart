import 'package:flutter/material.dart';

import '../../../../core/widgets/balances_hidden_scope.dart';
import '../../../../core/di/injection.dart';
import '../viewmodels/settings_view_model.dart';

/// Rebuilds with the "ẩn số dư" setting. It hides balances and income, never
/// spending or budget figures.
class BalancesHiddenBuilder extends StatelessWidget {
  const BalancesHiddenBuilder({required this.builder, super.key});

  final Widget Function(BuildContext context, bool hidden) builder;

  @override
  Widget build(BuildContext context) {
    final scoped = BalancesHiddenScope.of(context);
    if (!getIt.isRegistered<SettingsViewModel>()) {
      return builder(context, scoped);
    }
    final settings = getIt<SettingsViewModel>();
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) =>
          builder(context, scoped || settings.balancesHidden),
    );
  }
}
