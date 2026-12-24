import 'package:flutter/material.dart';
import 'package:mobile/core/theme/lucide_icons.g.dart';

import '../../../../../core/l10n/generated/app_localizations.dart';
import '../../viewmodels/transaction_composer.dart';
import '../transaction_day_header.dart';
import 'composer_pickers.dart';
import 'field_tile.dart';

/// "Ngày · Hôm nay" under the amount, for spending, income and transfers.
class ComposerDateTile extends StatelessWidget {
  const ComposerDateTile({required this.composer, super.key});

  final TransactionComposer composer;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return FieldTile(
      icon: LucideIcons.calendar,
      label: s.txDateLabel,
      value: composer.occurredOn.isEmpty
          ? ''
          : TransactionDayHeader.tile(
              s,
              composer.occurredOn,
              composer.model.today() ?? '',
              Localizations.localeOf(context).toString(),
            ),
      onTap: ComposerPickers(context, composer).date,
    );
  }
}
