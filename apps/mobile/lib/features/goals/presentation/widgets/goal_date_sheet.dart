import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/theme/tokens.g.dart';
import '../../../../core/widgets/freeva_button.dart';
import '../../../../core/widgets/freeva_date_wheel.dart';
import '../../../../core/widgets/freeva_sheet.dart';
import '../../../server_config/domain/app_limits.dart';
import '../../../../core/di/injection.dart';

/// Wheel sheet (day · month · year) for a goal's target date. Returns `YYYY-MM-DD`, `''` when
/// the user cleared it ([clearable] only), or null when dismissed.
Future<String?> showGoalDateSheet(
  BuildContext context, {
  required DateTime firstDate,
  String? current,
  bool clearable = false,
}) {
  final s = S.of(context);
  final limits = getIt<AppLimitsSource>().requireLimits;
  return showFreevaSheet<String>(
    context: context,
    title: s.goalDate,
    builder: (context) {
      final last = DateTime(firstDate.year + limits.goalMaxOffsetYears, 12, 31);
      var picked = current == null
          ? firstDate.add(Duration(days: limits.goalDefaultOffsetDays))
          : DateTime.parse(current);
      return StatefulBuilder(
        builder: (context, setState) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FreevaDateWheel(
              value: picked,
              first: firstDate,
              last: last,
              onChanged: (d) => setState(() => picked = d),
            ),
            const SizedBox(height: FreevaSpace.s3),
            FreevaButton(
              label: s.txDateTimeDone,
              expand: true,
              onPressed: () =>
                  Navigator.of(context)
                      .pop(DateFormat('yyyy-MM-dd').format(picked)),
            ),
            if (clearable && current != null)
              TextButton(
                onPressed: () => Navigator.of(context).pop(''),
                child: Text(s.goalDateClear),
              ),
          ],
        ),
      );
    },
  );
}
