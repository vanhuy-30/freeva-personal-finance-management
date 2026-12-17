import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:mobile/core/theme/lucide_icons.g.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/router/nav_back.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/tokens.g.dart';
import '../../../../core/widgets/freeva_button.dart';
import '../../../../core/widgets/freeva_sheet.dart';
import '../../../../core/widgets/freeva_toast.dart';
import '../../../../core/widgets/freeva_top_bar.dart';
import '../../../../core/widgets/settings_group.dart';
import '../../../../core/widgets/settings_row.dart';
import '../../domain/consent_state.dart';
import '../viewmodels/consent_view_model.dart';
import '../widgets/account_exit.dart';
import '../widgets/consent_parts.dart';

/// V · 3 Quyền riêng tư (Cá nhân → Dữ liệu và hỗ trợ): what the person allowed,
/// two switches that take effect at once, export, the policy, and at the end
/// two red actions: stop allowing processing, delete the account.
class PrivacyPage extends StatefulWidget {
  const PrivacyPage({super.key});

  @override
  State<PrivacyPage> createState() => _PrivacyPageState();
}

class _PrivacyPageState extends State<PrivacyPage> {
  final ConsentViewModel _model = getIt<ConsentViewModel>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _model.load());
  }

  Future<void> _toggle(ConsentPurpose purpose, bool value) async {
    final s = S.of(context);
    final name = purpose == ConsentPurpose.autoSuggest
        ? s.consentSmartTitle
        : s.consentImproveTitle;
    final ok = await _model.setChoice(purpose, value);
    if (!mounted) return;
    if (!ok) {
      showFreevaToast(context, message: s.consentSaveError);
    } else if (!value && purpose == ConsentPurpose.autoSuggest) {
      showFreevaToast(
        context,
        message: s.privacySwitchedOffToast(name),
        actionLabel: s.privacyForgetLearned,
        onAction: () => context.push('/me/auto-suggest'),
      );
    }
  }

  Future<void> _stop() => showFreevaSheet<void>(
    context: context,
    builder: (sheet) => _WithdrawActions(
      busy: _model.busy,
      onExport: () {
        Navigator.of(sheet).pop();
        context.push('/me/export');
      },
      onConfirm: () async {
        final ok = await _model.withdraw();
        if (!sheet.mounted) return;
        Navigator.of(sheet).pop();
        if (!mounted) return;
        // The gate now shows "Freeva đang tạm dừng"; leave this page for it.
        if (ok) {
          context.go('/home');
        } else {
          showFreevaToast(context, message: S.of(context).consentSaveError);
        }
      },
      onCancel: () => Navigator.of(sheet).pop(),
    ),
  );

  String _sub(S s, ConsentChoice choice, {required bool agreed}) {
    final date = choice.at == null
        ? null
        : DateFormat.yMd(s.localeName).format(choice.at!);
    if (!choice.granted || date == null) return s.privacySwitchedOff;
    return agreed ? s.privacyAgreedOn(date) : s.privacySwitchedOnSince(date);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _model,
    builder: (context, _) {
      final s = S.of(context);
      final margin = context.screenMargin;
      final state = _model.state;
      final agreedAt = state?.core.at;
      return Scaffold(
        appBar: FreevaTopBar(
          title: s.privacyTitle,
          onLeading: () => context.popOrGo('/me'),
        ),
        body: ListView(
          padding: EdgeInsets.fromLTRB(margin, 6, margin, FreevaSpace.s8),
          children: [
            SettingsGroup(
              title: s.privacyGroupAllow,
              children: [
                SettingsRow(
                  icon: LucideIcons.wallet,
                  title: s.consentFinancialTitle,
                  subtitle: agreedAt == null
                      ? null
                      : s.privacyAgreedOn(
                          DateFormat.yMd(s.localeName).format(agreedAt),
                        ),
                  chevron: false,
                  trailing: NecessaryChip(label: s.consentNecessary),
                ),
                SettingsRow.toggle(
                  icon: LucideIcons.sparkles,
                  title: s.consentSmartTitle,
                  subtitle: state == null
                      ? null
                      : _sub(s, state.autoSuggest, agreed: false),
                  on: state?.autoSuggest.granted ?? false,
                  onChanged: (v) => _model.busy || state == null
                      ? null
                      : _toggle(ConsentPurpose.autoSuggest, v),
                ),
                SettingsRow.toggle(
                  icon: LucideIcons.activity,
                  title: s.consentImproveTitle,
                  subtitle: state == null
                      ? null
                      : _sub(s, state.diagnostics, agreed: false),
                  on: state?.diagnostics.granted ?? false,
                  onChanged: (v) => _model.busy || state == null
                      ? null
                      : _toggle(ConsentPurpose.diagnostics, v),
                ),
              ],
            ),
            SettingsGroup(
              title: s.privacyGroupData,
              children: [
                SettingsRow(
                  icon: LucideIcons.download,
                  title: s.meExportData,
                  onTap: () => context.push('/me/export'),
                ),
                SettingsRow(
                  icon: LucideIcons.fileText,
                  title: s.privacyPolicy,
                  onTap: () => context.push('/help/legal?doc=privacy'),
                ),
              ],
            ),
            const SizedBox(height: FreevaSpace.s6),
            Center(
              child: DangerTextAction(
                label: s.privacyStop,
                icon: LucideIcons.circlePause,
                onTap: _stop,
              ),
            ),
            Center(
              child: DangerTextAction(
                label: s.consentDeleteAccount,
                icon: LucideIcons.trash,
                onTap: () => confirmDeleteAccount(context),
              ),
            ),
          ],
        ),
      );
    },
  );
}

class _WithdrawActions extends StatelessWidget {
  const _WithdrawActions({
    required this.busy,
    required this.onExport,
    required this.onConfirm,
    required this.onCancel,
  });
  final bool busy;
  final VoidCallback onExport;
  final VoidCallback onConfirm;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CenteredSheetHead(title: s.withdrawTitle, body: s.withdrawBody),
        FreevaButton(
          label: s.withdrawExportFirst,
          icon: LucideIcons.download,
          variant: FreevaButtonVariant.link,
          onPressed: onExport,
        ),
        const SizedBox(height: 8),
        FreevaButton(
          label: s.withdrawConfirm,
          variant: FreevaButtonVariant.ink,
          expand: true,
          loading: busy,
          onPressed: onConfirm,
        ),
        const SizedBox(height: 8),
        FreevaButton(
          label: s.commonCancel,
          variant: FreevaButtonVariant.secondary,
          expand: true,
          onPressed: busy ? null : onCancel,
        ),
      ],
    );
  }
}
