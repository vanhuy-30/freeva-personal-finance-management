import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:mobile/core/theme/lucide_icons.g.dart';

import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/router/nav_back.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/tokens.g.dart';
import '../../../../core/widgets/check_mark.dart';
import '../../../../core/widgets/freeva_button.dart';
import '../../../../core/widgets/freeva_card.dart';
import '../../../../core/widgets/settings_group.dart';
import '../../../settings/presentation/viewmodels/settings_view_model.dart';

/// Offered once, after the first "Xong" on "Ví của bạn" (board ObImport):
/// where old records can come from and what the file needs, then "Nhập dữ
/// liệu" (the import flow) or "Bỏ qua".
class ImportOfferPage extends StatefulWidget {
  const ImportOfferPage({
    required this.settings,
    required this.maxRows,
    super.key,
  });

  final SettingsViewModel settings;
  final int maxRows;

  @override
  State<ImportOfferPage> createState() => _ImportOfferPageState();
}

class _ImportOfferPageState extends State<ImportOfferPage> {
  @override
  void initState() {
    super.initState();
    widget.settings.markImportOffered();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.colors;
    final margin = context.screenMargin;
    final locale = Localizations.localeOf(context).toString();
    final rows = NumberFormat.decimalPattern(locale).format(widget.maxRows);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(margin, FreevaSpace.s6, margin, 0),
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            s.importOfferTitle,
                            style: FreevaTypography.headlineCompact.copyWith(
                              color: c.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          s.importOfferBody,
                          style: FreevaTypography.bodyM.copyWith(
                            color: c.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SettingsGroup(
                    title: s.importSourceHeading,
                    children: [
                      _Source(
                        title: s.importSourceMoneyLover,
                        hint: s.importSourceMoneyLoverHint,
                      ),
                      _Source(
                        title: s.importSourceMisa,
                        hint: s.importSourceMisaHint,
                      ),
                      _Source(
                        title: s.importOfferOther,
                        hint: s.importOfferOtherHint,
                      ),
                    ],
                  ),
                  SectionHeader(s.importOfferFileHeading),
                  FreevaCard(
                    child: Column(
                      children: [
                        for (final (i, rule) in [
                          s.importOfferRuleCsv(rows),
                          s.importOfferRuleColumns,
                          s.importOfferRuleOptional,
                          s.importOfferRuleDuplicates,
                        ].indexed) ...[
                          if (i > 0) const SizedBox(height: 10),
                          _Rule(rule),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(margin, FreevaSpace.s3, margin, 28),
              child: Column(
                children: [
                  FreevaButton(
                    label: s.importOfferStart,
                    icon: LucideIcons.upload,
                    size: FreevaButtonSize.l,
                    expand: true,
                    onPressed: () => context.pushReplacement('/me/import'),
                  ),
                  const SizedBox(height: FreevaSpace.s1),
                  SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: () => context.popOrGo('/home'),
                      style: TextButton.styleFrom(
                        minimumSize: const Size(0, FreevaSize.buttonS),
                        foregroundColor: c.textSecondary,
                        shape: const StadiumBorder(),
                        textStyle: FreevaTypography.body.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      child: Text(s.importOfferSkip),
                    ),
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

class _Source extends StatelessWidget {
  const _Source({required this.title, required this.hint});

  final String title;
  final String hint;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 52),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: FreevaSpace.s4,
          vertical: FreevaSpace.s2,
        ),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: c.roleNeutralBg,
                borderRadius: BorderRadius.circular(FreevaRadius.xs),
              ),
              child: Icon(LucideIcons.file, size: 18, color: c.roleNeutral),
            ),
            const SizedBox(width: FreevaSpace.s3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: FreevaTypography.body.copyWith(
                      fontWeight: FontWeight.w500,
                      color: c.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    hint,
                    style: FreevaTypography.label.copyWith(
                      fontWeight: FontWeight.w400,
                      color: c.textSecondary,
                    ),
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

class _Rule extends StatelessWidget {
  const _Rule(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      children: [
        Container(
          width: 22,
          height: 22,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: c.statusSuccessBg,
            shape: BoxShape.circle,
          ),
          child: CheckMark(color: c.statusSuccess, size: 11, strokeWidth: 3),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: FreevaTypography.bodyM.copyWith(color: c.textPrimary),
          ),
        ),
      ],
    );
  }
}
