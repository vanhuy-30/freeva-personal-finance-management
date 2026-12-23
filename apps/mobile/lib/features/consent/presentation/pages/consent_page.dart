import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/theme/lucide_icons.g.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/tokens.g.dart';
import '../../../../core/widgets/freeva_button.dart';
import '../../../../core/widgets/freeva_card.dart';
import '../../../../core/widgets/freeva_sheet.dart';
import '../../../../core/widgets/freeva_toast.dart';
import '../../../../core/widgets/settings_group.dart';
import '../../../../core/widgets/settings_row.dart';
import '../viewmodels/consent_view_model.dart';
import '../widgets/account_exit.dart';
import '../widgets/consent_parts.dart';

/// V · 1 "Dữ liệu cá nhân của bạn": the one financial-data notice, two optional
/// switches (off), and "Đồng ý và tiếp tục". Shown after unlock before anything
/// else, for new people, again after a new version, and to allow a paused
/// account again. No back button: it is a gate.
class ConsentPage extends StatefulWidget {
  const ConsentPage({this.onBack, super.key});

  /// Set when the person got here from the paused screen, to go back to it.
  final VoidCallback? onBack;

  @override
  State<ConsentPage> createState() => _ConsentPageState();
}

class _ConsentPageState extends State<ConsentPage> {
  final ConsentViewModel _model = getIt<ConsentViewModel>();
  bool _autoSuggest = false;
  bool _diagnostics = false;

  Future<void> _agree() async {
    final ok = await _model.agree(
      autoSuggest: _autoSuggest,
      diagnostics: _diagnostics,
    );
    if (!ok && mounted) {
      showFreevaToast(context, message: S.of(context).consentSaveError);
    }
  }

  Future<void> _decline() => showFreevaSheet<void>(
    context: context,
    builder: (sheet) => _DeclineActions(
      onReview: () => Navigator.of(sheet).pop(),
      onSignOut: () {
        Navigator.of(sheet).pop();
        signOut();
      },
      onDelete: () async {
        Navigator.of(sheet).pop();
        await confirmDeleteAccount(context);
      },
    ),
  );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _model,
    builder: (context, _) {
      final s = S.of(context);
      final c = context.colors;
      return Scaffold(
        body: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 10, 24, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const BigIconTile(icon: LucideIcons.shieldCheck),
                      const SizedBox(height: 20),
                      Semantics(
                        header: true,
                        child: Text(
                          s.consentTitle,
                          style: FreevaTypography.titleXl.copyWith(
                            color: c.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        s.consentSubtitle,
                        style: FreevaTypography.body.copyWith(
                          color: c.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 24),
                      FreevaCard(
                        list: true,
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: FreevaSize.iconTile,
                                  height: FreevaSize.iconTile,
                                  decoration: BoxDecoration(
                                    color: c.tintBlue,
                                    borderRadius: BorderRadius.circular(
                                      FreevaRadius.xs,
                                    ),
                                  ),
                                  child: Icon(
                                    LucideIcons.wallet,
                                    size: FreevaSize.iconSm,
                                    color: c.tintBlueFg,
                                  ),
                                ),
                                const SizedBox(width: FreevaSpace.s3),
                                Expanded(
                                  child: Text(
                                    s.consentFinancialTitle,
                                    style: FreevaTypography.body.copyWith(
                                      fontWeight: FontWeight.w500,
                                      color: c.textPrimary,
                                    ),
                                  ),
                                ),
                                NecessaryChip(label: s.consentNecessary),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              s.consentFinancialBody,
                              style: FreevaTypography.bodyS.copyWith(
                                color: c.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 4),
                      SettingsGroup(
                        title: s.consentOptionalHeader,
                        children: [
                          SettingsRow.toggle(
                            icon: LucideIcons.sparkles,
                            title: s.consentSmartTitle,
                            subtitle: s.consentSmartSubtitle,
                            on: _autoSuggest,
                            onChanged: (v) => setState(() => _autoSuggest = v),
                          ),
                          SettingsRow.toggle(
                            icon: LucideIcons.activity,
                            title: s.consentImproveTitle,
                            subtitle: s.consentImproveSubtitle,
                            on: _diagnostics,
                            onChanged: (v) => setState(() => _diagnostics = v),
                          ),
                        ],
                      ),
                      Center(
                        child: FreevaButton(
                          label: s.consentReadPolicy,
                          variant: FreevaButtonVariant.link,
                          onPressed: () =>
                              context.push('/help/legal?doc=privacy'),
                        ),
                      ),
                      const Spacer(),
                      const SizedBox(height: 12),
                      Center(
                        child: Text(
                          s.consentLegalBasis,
                          textAlign: TextAlign.center,
                          style: FreevaTypography.label.copyWith(
                            color: c.textMuted,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Center(
                        child: Text(
                          s.consentWithdrawHint,
                          textAlign: TextAlign.center,
                          style: FreevaTypography.label.copyWith(
                            color: c.textMuted,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      FreevaButton(
                        label: s.consentAgree,
                        variant: FreevaButtonVariant.ink,
                        size: FreevaButtonSize.l,
                        expand: true,
                        loading: _model.busy,
                        onPressed: _agree,
                      ),
                      const SizedBox(height: 4),
                      // Full width so the label centres under the button.
                      SizedBox(
                        width: double.infinity,
                        child: QuietTextAction(
                          label: s.consentDecline,
                          onTap: _model.busy ? null : _decline,
                        ),
                      ),
                      if (widget.onBack != null)
                        SizedBox(
                          width: double.infinity,
                          child: QuietTextAction(
                            label: s.commonCancel,
                            onTap: widget.onBack,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _DeclineActions extends StatelessWidget {
  const _DeclineActions({
    required this.onReview,
    required this.onSignOut,
    required this.onDelete,
  });
  final VoidCallback onReview;
  final VoidCallback onSignOut;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CenteredSheetHead(
          title: s.consentDeclineTitle,
          body: s.consentDeclineBody,
        ),
        FreevaButton(
          label: s.consentReview,
          variant: FreevaButtonVariant.ink,
          expand: true,
          onPressed: onReview,
        ),
        const SizedBox(height: 8),
        FreevaButton(
          label: s.consentSignOut,
          variant: FreevaButtonVariant.secondary,
          expand: true,
          onPressed: onSignOut,
        ),
        const SizedBox(height: 4),
        DangerTextAction(label: s.consentDeleteAccount, onTap: onDelete),
      ],
    );
  }
}
