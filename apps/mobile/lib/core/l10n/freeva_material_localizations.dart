import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

/// Flutter's Vietnamese Material strings with one change: the month and year
/// above calendars starts with a capital ("Tháng 2 năm 2027", not
/// "tháng 2 năm 2027"). List it before [GlobalMaterialLocalizations.delegate];
/// other languages fall through to Flutter's own.
class FreevaMaterialLocalizations extends MaterialLocalizationVi {
  const FreevaMaterialLocalizations({
    required super.fullYearFormat,
    required super.compactDateFormat,
    required super.shortDateFormat,
    required super.mediumDateFormat,
    required super.longDateFormat,
    required super.yearMonthFormat,
    required super.shortMonthDayFormat,
    required super.decimalFormat,
    required super.twoDigitZeroPaddedFormat,
  });

  static const LocalizationsDelegate<MaterialLocalizations> delegate =
      _FreevaMaterialLocalizationsDelegate();

  @override
  String formatMonthYear(DateTime date) {
    final text = super.formatMonthYear(date);
    return text.isEmpty ? text : text[0].toUpperCase() + text.substring(1);
  }
}

class _FreevaMaterialLocalizationsDelegate
    extends LocalizationsDelegate<MaterialLocalizations> {
  const _FreevaMaterialLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'vi';

  @override
  Future<MaterialLocalizations> load(Locale locale) async {
    // Flutter's delegate loads the Vietnamese date data that the formats
    // below need; the formats are the ones it builds for 'vi'.
    await GlobalMaterialLocalizations.delegate.load(locale);
    const name = 'vi';
    return SynchronousFuture<MaterialLocalizations>(
      FreevaMaterialLocalizations(
        fullYearFormat: intl.DateFormat.y(name),
        compactDateFormat: intl.DateFormat.yMd(name),
        shortDateFormat: intl.DateFormat.yMMMd(name),
        mediumDateFormat: intl.DateFormat.MMMEd(name),
        longDateFormat: intl.DateFormat.yMMMMEEEEd(name),
        yearMonthFormat: intl.DateFormat.yMMMM(name),
        shortMonthDayFormat: intl.DateFormat.MMMd(name),
        decimalFormat: intl.NumberFormat.decimalPattern(name),
        twoDigitZeroPaddedFormat: intl.NumberFormat('00', name),
      ),
    );
  }

  @override
  bool shouldReload(_FreevaMaterialLocalizationsDelegate old) => false;
}
