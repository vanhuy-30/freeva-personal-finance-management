import 'package:flutter/material.dart';

import '../../../../../core/l10n/generated/app_localizations.dart';
import '../../../../../core/theme/tokens.g.dart';
import '../../../../../core/widgets/freeva_button.dart';
import '../../../../../core/widgets/freeva_chip.dart';
import '../../../../../core/widgets/freeva_date_wheel.dart';
import '../../../../../core/widgets/freeva_sheet.dart';

/// Freeva date sheet: "Hôm nay" / "Hôm qua" chips and day · month · year
/// wheels with "Xong". Returns `yyyy-MM-dd`. [fromToday] drops "Hôm qua" and past days.
Future<String?> showDatePickerSheet(
  BuildContext context, {
  required String value,
  required String today,
  bool fromToday = false,
}) {
  final s = S.of(context);
  DateTime parse(String d) => DateTime(
    int.parse(d.substring(0, 4)),
    int.parse(d.substring(5, 7)),
    int.parse(d.substring(8, 10)),
  );
  String fmt(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  final now = parse(today);
  final yesterday = fmt(now.subtract(const Duration(days: 1)));
  final first = fromToday ? now : DateTime(1900);
  var picked = value.isEmpty || (fromToday && value.compareTo(today) < 0)
      ? now
      : parse(value);
  return showFreevaSheet<String>(
    context: context,
    title: s.txDateTitle,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            children: [
              FreevaChip(
                label: s.txToday,
                selected: value == today,
                onTap: () => Navigator.of(context).pop(today),
              ),
              if (!fromToday)
                FreevaChip(
                  label: s.txYesterday,
                  selected: value == yesterday,
                  onTap: () => Navigator.of(context).pop(yesterday),
                ),
            ],
          ),
          const SizedBox(height: FreevaSpace.s2),
          FreevaDateWheel(
            value: picked,
            first: first,
            last: DateTime(2100, 12, 31),
            onChanged: (d) => setState(() => picked = d),
          ),
          const SizedBox(height: FreevaSpace.s3),
          FreevaButton(
            label: s.txDateTimeDone,
            expand: true,
            onPressed: () => Navigator.of(context).pop(fmt(picked)),
          ),
        ],
      ),
    ),
  );
}
