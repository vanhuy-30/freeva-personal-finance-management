import '../../onboarding/domain/onboarding_answers.dart';
import 'declared_income.dart';

class Profile {
  const Profile({
    required this.locale,
    required this.currency,
    required this.timezone,
    required this.fiscalDay,
    required this.version,
    this.displayName,
    this.goals = const [],
    this.displayCurrency,
    this.declaredIncome,
    this.autoSuggestEnabled = true,
    this.emailVerified,
  });

  /// Greeting name; null until the user sets one (Hồ sơ).
  final String? displayName;

  /// Goal codes as the account has them; empty when skipped or when the
  /// server does not send them. Screens read [purposes].
  final List<String> goals;

  /// What the person uses Freeva for (first run, Cá nhân).
  List<OnboardingGoal> get purposes => OnboardingGoal.fromCodes(goals);

  /// Currency the Overview converts into, saved on the account. Null means
  /// [currency]. Not part of the PUT body; see `saveDisplayCurrency`.
  final String? displayCurrency;

  /// Income band the user stated, in [declaredIncomeCurrency]; null when not
  /// shared. Its midpoint feeds a goal's share of income, only in that currency ([incomeMidpointIn]).
  final DeclaredIncome? declaredIncome;

  /// MOB-P6-005: currency of [declaredIncome]; an older server sends none,
  /// which meant [currency].
  String? get declaredIncomeCurrency =>
      declaredIncome == null ? null : declaredIncome!.currencyCode ?? currency;

  /// Midpoint of the declared band when it is in [code]; never converted.
  BigInt? incomeMidpointIn(String code) =>
      declaredIncomeCurrency == code ? declaredIncome!.midpointMinor : null;

  /// Gợi ý tự động (category suggestions, insights, forecast). Read-only here:
  /// saved with its own call, never part of the PUT body. Default on.
  final bool autoSuggestEnabled;

  /// Whether the sign-in email was confirmed. Null when the server does not
  /// say (an older API): the screen then shows the plain "Email" label.
  /// Read-only: it changes only through the link in the email.
  final bool? emailVerified;
  final String locale;
  final String currency;
  final String timezone;
  final int fiscalDay;
  final int version;
  static const _keep = Object();

  Profile copyWith({
    String? locale,
    String? currency,
    String? timezone,
    int? fiscalDay,
    Object? displayName = _keep,
  }) => Profile(
    locale: locale ?? this.locale,
    currency: currency ?? this.currency,
    timezone: timezone ?? this.timezone,
    fiscalDay: fiscalDay ?? this.fiscalDay,
    version: version,
    displayName: identical(displayName, _keep)
        ? this.displayName
        : displayName as String?,
    goals: goals,
    displayCurrency: displayCurrency,
    declaredIncome: declaredIncome,
    autoSuggestEnabled: autoSuggestEnabled,
    emailVerified: emailVerified,
  );

  /// Currency the Overview shows totals in: the saved choice, else [currency].
  String get overviewCurrency => displayCurrency ?? currency;

  Profile withDisplayCurrency(String? code) => Profile(
    locale: locale,
    currency: currency,
    timezone: timezone,
    fiscalDay: fiscalDay,
    version: version,
    displayName: displayName,
    goals: goals,
    displayCurrency: code,
    declaredIncome: declaredIncome,
    autoSuggestEnabled: autoSuggestEnabled,
    emailVerified: emailVerified,
  );

  Profile withDeclaredIncome(DeclaredIncome? income) => Profile(
    locale: locale,
    currency: currency,
    timezone: timezone,
    fiscalDay: fiscalDay,
    version: version,
    displayName: displayName,
    goals: goals,
    displayCurrency: displayCurrency,
    declaredIncome: income,
    autoSuggestEnabled: autoSuggestEnabled,
    emailVerified: emailVerified,
  );

  Profile withPurposes(List<OnboardingGoal> purposes) => Profile(
    locale: locale,
    currency: currency,
    timezone: timezone,
    fiscalDay: fiscalDay,
    version: version,
    displayName: displayName,
    goals: [for (final purpose in purposes) purpose.name],
    displayCurrency: displayCurrency,
    declaredIncome: declaredIncome,
    autoSuggestEnabled: autoSuggestEnabled,
    emailVerified: emailVerified,
  );

  bool samePreferences(Profile other) =>
      locale == other.locale &&
      currency == other.currency &&
      timezone == other.timezone &&
      fiscalDay == other.fiscalDay &&
      displayName == other.displayName;
}

class ProfileOptions {
  ProfileOptions({
    required List<String> currencies,
    required List<String> timezones,
  }) : currencies = List.unmodifiable(currencies),
       timezones = List.unmodifiable(timezones);
  final List<String> currencies;
  final List<String> timezones;
}
