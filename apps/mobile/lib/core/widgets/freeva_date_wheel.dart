import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../theme/theme_context.dart';
import '../theme/tokens.g.dart';

/// Day · month · year wheels. Jumping from December to January is one flick of
/// the month wheel, where the month calendar needed a tap per month.
///
/// Controlled: [value] is the selected day (time of day ignored). A date
/// outside [first]..[last] snaps back to the nearest allowed day, and a day
/// past the end of the month ("31" after picking February) snaps to its last.
class FreevaDateWheel extends StatefulWidget {
  const FreevaDateWheel({
    required this.value,
    required this.first,
    required this.last,
    required this.onChanged,
    super.key,
  });

  final DateTime value;
  final DateTime first;
  final DateTime last;
  final ValueChanged<DateTime> onChanged;

  @override
  State<FreevaDateWheel> createState() => _FreevaDateWheelState();
}

class _FreevaDateWheelState extends State<FreevaDateWheel> {
  static const double _itemExtent = 40;

  late DateTime _date = _clamp(widget.value);
  late final FixedExtentScrollController _day = FixedExtentScrollController(
    initialItem: _date.day - 1,
  );
  late final FixedExtentScrollController _month = FixedExtentScrollController(
    initialItem: _date.month - 1,
  );
  late final FixedExtentScrollController _year = FixedExtentScrollController(
    initialItem: _date.year - widget.first.year,
  );

  DateTime _only(DateTime d) => DateTime(d.year, d.month, d.day);

  DateTime _clamp(DateTime d) {
    final day = _only(d);
    final first = _only(widget.first);
    final last = _only(widget.last);
    if (day.isBefore(first)) return first;
    if (day.isAfter(last)) return last;
    return day;
  }

  @override
  void didUpdateWidget(FreevaDateWheel old) {
    super.didUpdateWidget(old);
    final next = _clamp(widget.value);
    if (next != _date) {
      _date = next;
      _syncWheels();
    }
  }

  @override
  void dispose() {
    _day.dispose();
    _month.dispose();
    _year.dispose();
    super.dispose();
  }

  void _syncWheels() {
    void jump(FixedExtentScrollController c, int item) {
      if (c.hasClients && c.selectedItem != item) c.jumpToItem(item);
    }

    // After the frame: the day wheel's length may change with the month.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      jump(_day, _date.day - 1);
      jump(_month, _date.month - 1);
      jump(_year, _date.year - widget.first.year);
    });
  }

  void _pick(int year, int month, int day) {
    final inMonth = DateUtils.getDaysInMonth(year, month);
    final next = _clamp(DateTime(year, month, day > inMonth ? inMonth : day));
    if (next == _date) return;
    setState(() => _date = next);
    _syncWheels();
    widget.onChanged(next);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final locale = Localizations.localeOf(context).toString();
    final years = widget.last.year - widget.first.year + 1;
    final style = FreevaTypography.bodyL.copyWith(color: c.textPrimary);
    Widget wheel({
      required FixedExtentScrollController controller,
      required int count,
      required String Function(int index) label,
      required ValueChanged<int> onSelected,
    }) => CupertinoPicker.builder(
      scrollController: controller,
      itemExtent: _itemExtent,
      magnification: 1.05,
      squeeze: 1.1,
      useMagnifier: true,
      backgroundColor: Colors.transparent,
      selectionOverlay: DecoratedBox(
        decoration: BoxDecoration(
          color: c.textPrimary.withValues(alpha: .06),
          borderRadius: BorderRadius.circular(FreevaRadius.sm),
        ),
      ),
      onSelectedItemChanged: onSelected,
      childCount: count,
      itemBuilder: (context, i) => Center(
        child: Text(
          label(i),
          style: style,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
    return Semantics(
      container: true,
      child: SizedBox(
        height: _itemExtent * 5,
        child: Row(
          children: [
            Expanded(
              flex: 2,
              child: wheel(
                controller: _day,
                count: DateUtils.getDaysInMonth(_date.year, _date.month),
                label: (i) => '${i + 1}',
                onSelected: (i) => _pick(_date.year, _date.month, i + 1),
              ),
            ),
            Expanded(
              flex: 4,
              child: wheel(
                controller: _month,
                count: 12,
                label: (i) =>
                    DateFormat.MMMM(locale).format(DateTime(2000, i + 1)),
                onSelected: (i) => _pick(_date.year, i + 1, _date.day),
              ),
            ),
            Expanded(
              flex: 3,
              child: wheel(
                controller: _year,
                count: years,
                label: (i) => '${widget.first.year + i}',
                onSelected: (i) =>
                    _pick(widget.first.year + i, _date.month, _date.day),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
