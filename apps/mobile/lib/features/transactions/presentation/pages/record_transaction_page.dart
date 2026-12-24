import 'package:flutter/material.dart';
import 'package:mobile/core/theme/lucide_icons.g.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/widgets/error_retry.dart';
import '../../../../core/widgets/first_use.dart';
import '../../../../core/widgets/freeva_toast.dart';
import '../../../../core/widgets/freeva_top_bar.dart';
import '../../../auth/domain/auth_repository.dart';
import '../../../wallets/presentation/pages/wallet_editor_page.dart';
import '../../../wallets/presentation/viewmodels/wallet_view_model.dart';
import '../../domain/transaction.dart';
import '../viewmodels/transaction_view_model.dart';
import '../widgets/transaction_editor.dart';
import '../../../../core/widgets/skeleton.dart';

/// Target of the + button: opens the transaction editor as a modal, without
/// the transaction list underneath.
class RecordTransactionPage extends StatefulWidget {
  const RecordTransactionPage({
    this.type,
    this.fromAccountId,
    this.toAccountId,
    super.key,
  });

  /// Preselected type from `/record?type=income|transfer`.
  final TransactionType? type;

  /// Preselected wallets from `/record?from=<id>&to=<id>`.
  final String? fromAccountId;
  final String? toAccountId;

  @override
  State<RecordTransactionPage> createState() => _RecordTransactionPageState();
}

class _RecordTransactionPageState extends State<RecordTransactionPage> {
  late final TransactionViewModel model = getIt<TransactionViewModel>();
  bool _creating = false;

  @override
  void initState() {
    super.initState();
    if (!model.composerReady) Future.microtask(model.load);
  }

  /// Straight to the wallet form; once saved the record form takes over here.
  Future<void> _createWallet() async {
    final wallets = getIt<WalletViewModel>();
    setState(() => _creating = true);
    if (wallets.currencies.isEmpty || wallets.needsReload) await wallets.load();
    if (!mounted) return;
    setState(() => _creating = false);
    if (wallets.currencies.isEmpty) {
      showFreevaToast(context, message: S.of(context).walletLoadError);
      return;
    }
    await openWalletEditor(context, wallets);
    if (mounted) await model.load();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: model,
    builder: (context, _) {
      final s = S.of(context);
      if (model.composerReady && model.preferredAccountId() != null) {
        return TransactionEditor(
          model: model,
          initialType: widget.type,
          fromAccountId: widget.fromAccountId,
          toAccountId: widget.toAccountId,
        );
      }
      return Scaffold(
        appBar: FreevaTopBar(
          title: s.transactionRecord,
          kind: FreevaTopBarKind.modal,
        ),
        body: _placeholder(context, s),
      );
    },
  );

  Widget _placeholder(BuildContext context, S s) {
    if (model.composerReady) {
      return FirstUse(
        icon: LucideIcons.walletMinimal,
        title: s.transactionNoWallet,
        body: s.transactionNoWalletBody,
        action: s.transactionCreateWallet,
        onAction: _creating ? null : _createWallet,
      );
    }
    final failure = model.failure;
    if (failure == null) return const SkeletonForm();
    final offline = failure.code == AuthError.network;
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: context.screenMargin),
        child: ErrorRetry(
          title: offline ? s.offlineNoticeTitle : s.txLoadFailed,
          message: s.homeErrorBody,
          calm: offline,
          onRetry: model.load,
        ),
      ),
    );
  }
}
