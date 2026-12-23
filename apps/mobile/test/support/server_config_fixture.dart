import 'package:get_it/get_it.dart';
import 'package:mobile/core/money/currency_catalog.dart';
import 'package:mobile/core/feature_flags/feature_flag_service.dart';
import 'package:mobile/features/server_config/domain/app_limits.dart';
import 'package:mobile/features/server_config/domain/server_config.dart';
import 'package:mobile/features/server_config/domain/server_config_repository.dart';
import 'package:mobile/features/server_config/presentation/viewmodels/server_config_view_model.dart';
import 'package:dartz/dartz.dart';
import 'package:mobile/features/auth/domain/auth_repository.dart';

import 'package:mobile/core/app_version/app_version.dart';

/// Server config as the API returns it with nothing edited (backend registry defaults).
Map<String, Object> testConfigValues([
  Map<String, Object> overrides = const {},
]) => {
  'budget.alertThresholdOptions': [70, 80, 90, 100],
  'budget.defaultAlertThresholds': [80, 100],
  'budget.maxAlertThresholds': 4,
  'limit.budgetThresholdMax': 100,
  'installment.termOptions': [3, 6, 9, 12],
  'installment.defaultTerm': 6,
  'limit.installmentMinTerm': 2,
  'limit.installmentMaxTerm': 60,
  'recurring.remindBeforeOptions': [0, 1, 3, 7],
  'recurring.defaultRemindBefore': 3,
  'limit.remindBeforeMax': 30,
  'creditCard.highUsagePercent': 70,
  'creditCard.criticalUsagePercent': 90,
  'creditCard.dueSoonDays': 7,
  'debt.dueSoonDays': 14,
  'netWorth.defaultWindow': '6m',
  'investment.chartDefaultWindow': '6m',
  'report.topRows': 3,
  'home.recentTransactions': 3,
  'goal.defaultDateOffsetDays': 30,
  'goal.maxDateOffsetYears': 60,
  'notification.minuteStep': 15,
  'notification.dailyLogDefaultTime': '21:00',
  'password.minLength': 8,
  'limit.passwordMaxLength': 128,
  'password.veryStrongLength': 16,
  'security.pinMaxAttempts': 5,
  'limit.emailMaxLength': 254,
  'profile.displayNameMaxLength': 60,
  'onboarding.maxGoals': 6,
  'onboarding.incomeBandsVnd': ['5000000', '10000000', '20000000', '40000000'],
  'onboarding.incomeBandsUsd': ['100000', '250000', '500000', '1000000'],
  'onboarding.incomeBandsEur': ['100000', '250000', '500000', '1000000'],
  'onboarding.incomeBandsJpy': ['200000', '300000', '500000', '800000'],
  'onboarding.incomeBandsGbp': ['100000', '200000', '400000', '800000'],
  'onboarding.incomeBandsCny': ['500000', '1000000', '2000000', '4000000'],
  'onboarding.incomeBandsChf': ['300000', '500000', '800000', '1200000'],
  'onboarding.incomeBandsAud': ['200000', '400000', '700000', '1200000'],
  'onboarding.incomeBandsCad': ['200000', '400000', '700000', '1200000'],
  'onboarding.incomeBandsHkd': ['1000000', '2000000', '4000000', '8000000'],
  'onboarding.incomeBandsSgd': ['300000', '500000', '800000', '1200000'],
  'onboarding.incomeBandsInr': ['2500000', '5000000', '10000000', '20000000'],
  'onboarding.incomeBandsKrw': ['2000000', '3000000', '5000000', '8000000'],
  'onboarding.incomeBandsSek': ['2000000', '3000000', '4500000', '7000000'],
  'onboarding.incomeBandsMxn': ['800000', '1500000', '3000000', '6000000'],
  'onboarding.incomeBandsNzd': ['250000', '450000', '750000', '1200000'],
  'onboarding.incomeBandsNok': ['2500000', '3500000', '5000000', '8000000'],
  'onboarding.incomeBandsTwd': ['3000000', '5000000', '8000000', '15000000'],
  'onboarding.incomeBandsBrl': ['200000', '400000', '800000', '1500000'],
  'onboarding.incomeBandsZar': ['800000', '1500000', '3000000', '6000000'],
  'onboarding.incomeBandsPln': ['400000', '600000', '1000000', '1800000'],
  'onboarding.incomeBandsThb': ['1500000', '3000000', '5000000', '10000000'],
  'onboarding.budgetOptionsVnd': [
    '5000000',
    '10000000',
    '15000000',
    '20000000',
  ],
  'onboarding.budgetOptionsUsd': ['100000', '200000', '300000', '500000'],
  'onboarding.budgetOptionsEur': ['100000', '200000', '300000', '500000'],
  'onboarding.budgetOptionsJpy': ['150000', '200000', '300000', '400000'],
  'onboarding.budgetOptionsGbp': ['100000', '150000', '250000', '400000'],
  'onboarding.budgetOptionsCny': ['300000', '500000', '800000', '1200000'],
  'onboarding.budgetOptionsChf': ['200000', '300000', '500000', '700000'],
  'onboarding.budgetOptionsAud': ['150000', '250000', '400000', '600000'],
  'onboarding.budgetOptionsCad': ['150000', '250000', '400000', '600000'],
  'onboarding.budgetOptionsHkd': ['800000', '1500000', '2500000', '4000000'],
  'onboarding.budgetOptionsSgd': ['150000', '250000', '400000', '600000'],
  'onboarding.budgetOptionsInr': ['1500000', '3000000', '5000000', '10000000'],
  'onboarding.budgetOptionsKrw': ['1500000', '2000000', '3000000', '4000000'],
  'onboarding.budgetOptionsSek': ['1000000', '1500000', '2500000', '3500000'],
  'onboarding.budgetOptionsMxn': ['800000', '1500000', '2500000', '4000000'],
  'onboarding.budgetOptionsNzd': ['150000', '250000', '400000', '600000'],
  'onboarding.budgetOptionsNok': ['1200000', '2000000', '3000000', '4000000'],
  'onboarding.budgetOptionsTwd': ['1500000', '2500000', '4000000', '6000000'],
  'onboarding.budgetOptionsBrl': ['200000', '350000', '600000', '1000000'],
  'onboarding.budgetOptionsZar': ['500000', '1000000', '2000000', '3000000'],
  'onboarding.budgetOptionsPln': ['300000', '500000', '700000', '1000000'],
  'onboarding.budgetOptionsThb': ['1500000', '2500000', '4000000', '6000000'],
  'onboarding.savingsSharePercent': 20,
  'onboarding.goalKinds': [
    'emergency',
    'home',
    'car',
    'travel',
    'education',
    'wedding',
    'retirement',
    'children',
    'business',
    'health',
    'custom',
  ],
  'import.maxRows': 2000,
  'limit.importMaxChars': 1000000,
  'export.csvMaxRows': 50000,
  'transaction.maxTags': 20,
  'limit.feedbackMaxLength': 2000,
  'limit.periodStartDayMax': 28,
  'limit.walletNameMaxLength': 100,
  'limit.categoryNameMaxLength': 100,
  'limit.tagNameMaxLength': 100,
  'limit.goalNameMaxLength': 80,
  'limit.loanNameMaxLength': 80,
  'limit.recurringNameMaxLength': 80,
  'limit.investmentNameMaxLength': 80,
  'limit.debtNameMaxLength': 80,
  'limit.transactionNoteMaxLength': 2000,
  'limit.merchantMaxLength': 200,
  'limit.noteMaxLength': 500,
  ...overrides,
};

/// Currencies as `GET /profile/options` lists them (BE-P6-007 seed, in order).
const testCurrencies = [
  CurrencyInfo(code: 'VND', minorDigits: 0, symbol: '₫', isDefault: true),
  CurrencyInfo(code: 'USD', minorDigits: 2, symbol: r'$'),
  CurrencyInfo(code: 'EUR', minorDigits: 2, symbol: '€'),
  CurrencyInfo(code: 'JPY', minorDigits: 0, symbol: '¥'),
  CurrencyInfo(code: 'GBP', minorDigits: 2, symbol: '£'),
  CurrencyInfo(code: 'CNY', minorDigits: 2, symbol: 'CN¥'),
  CurrencyInfo(code: 'CHF', minorDigits: 2, symbol: 'Fr'),
  CurrencyInfo(code: 'AUD', minorDigits: 2, symbol: r'A$'),
  CurrencyInfo(code: 'CAD', minorDigits: 2, symbol: r'C$'),
  CurrencyInfo(code: 'HKD', minorDigits: 2, symbol: r'HK$'),
  CurrencyInfo(code: 'SGD', minorDigits: 2, symbol: r'S$'),
  CurrencyInfo(code: 'INR', minorDigits: 2, symbol: '₹'),
  CurrencyInfo(code: 'KRW', minorDigits: 0, symbol: '₩'),
  CurrencyInfo(code: 'SEK', minorDigits: 2, symbol: 'kr'),
  CurrencyInfo(code: 'MXN', minorDigits: 2, symbol: r'$'),
  CurrencyInfo(code: 'NZD', minorDigits: 2, symbol: r'NZ$'),
  CurrencyInfo(code: 'NOK', minorDigits: 2, symbol: 'kr'),
  CurrencyInfo(code: 'TWD', minorDigits: 2, symbol: r'NT$'),
  CurrencyInfo(code: 'BRL', minorDigits: 2, symbol: r'R$'),
  CurrencyInfo(code: 'ZAR', minorDigits: 2, symbol: 'R'),
  CurrencyInfo(code: 'PLN', minorDigits: 2, symbol: 'zł'),
  CurrencyInfo(code: 'THB', minorDigits: 2, symbol: '฿'),
];

ServerConfig testServerConfig([Map<String, Object> overrides = const {}]) =>
    ServerConfig(
      version: 1,
      flags: const {},
      values: testConfigValues(overrides),
      currencies: testCurrencies,
    );

AppLimits testLimits([Map<String, Object> overrides = const {}]) =>
    AppLimits.from(testServerConfig(overrides))!;

/// A loaded model for widget tests and fakes.
ServerConfigViewModel testServerConfigModel([
  Map<String, Object> overrides = const {},
]) =>
    ServerConfigViewModel.withClock(_NoNetwork())
      ..debugSetConfig(testServerConfig(overrides));

/// Registers the loaded model under every type the app reads it by.
ServerConfigViewModel registerTestServerConfig([
  Map<String, Object> overrides = const {},
  GetIt? getIt,
]) {
  final it = getIt ?? GetIt.instance;
  final model = testServerConfigModel(overrides);
  if (it.isRegistered<ServerConfigViewModel>()) {
    it.unregister<ServerConfigViewModel>();
  }
  if (it.isRegistered<AppLimitsSource>()) it.unregister<AppLimitsSource>();
  if (it.isRegistered<FeatureFlagService>()) {
    it.unregister<FeatureFlagService>();
  }
  // Shown on settings and sent with feedback; fixed so goldens stay stable.
  if (!it.isRegistered<AppVersion>()) {
    it.registerSingleton<AppVersion>(AppVersion.fixed('0.0.1+1'));
  }
  it
    ..registerSingleton<ServerConfigViewModel>(model)
    ..registerSingleton<AppLimitsSource>(model)
    ..registerSingleton<FeatureFlagService>(model);
  return model;
}

class _NoNetwork implements ServerConfigRepository {
  @override
  Future<Either<AuthFailure, ServerConfig>> fetchPublic() => fetch();

  @override
  Future<Either<AuthFailure, ServerConfig>> fetch() async =>
      left(const AuthFailure(AuthError.network));
  @override
  Future<ServerConfig?> readCached() async => null;
  @override
  Future<void> writeCached(ServerConfig config) async {}
  @override
  Future<void> clearCached() async {}
}

/// Answers every config download with [testServerConfig] (no network).
class TestServerConfigRepository implements ServerConfigRepository {
  @override
  Future<Either<AuthFailure, ServerConfig>> fetch() async =>
      right(testServerConfig());
  @override
  Future<Either<AuthFailure, ServerConfig>> fetchPublic() async =>
      right(testServerConfig());
  @override
  Future<ServerConfig?> readCached() async => null;
  @override
  Future<void> writeCached(ServerConfig config) async {}
  @override
  Future<void> clearCached() async {}
}
