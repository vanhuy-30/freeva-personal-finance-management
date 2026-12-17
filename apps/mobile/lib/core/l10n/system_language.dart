import 'dart:ui';

import 'package:flutter/foundation.dart';

/// The app's language for a phone: `vi` when the phone's first language is
/// Vietnamese, otherwise `en` (also for any other language and for none).
String resolveSystemLanguage(List<Locale> locales) =>
    locales.isNotEmpty && locales.first.languageCode == 'vi' ? 'vi' : 'en';

/// Where the phone's languages come from; tests replace it.
@visibleForTesting
List<Locale> Function() systemLocales = () =>
    PlatformDispatcher.instance.locales;

/// [resolveSystemLanguage] for this phone, read when called.
String systemLanguage() => resolveSystemLanguage(systemLocales());
