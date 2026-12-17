// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:mobile/core/analytics/analytics_service.dart' as _i1020;
import 'package:mobile/core/analytics/debug_analytics_service.dart' as _i862;
import 'package:mobile/core/app_version/app_version.dart' as _i321;
import 'package:mobile/core/config/app_config.dart' as _i467;
import 'package:mobile/core/feature_flags/feature_flag_service.dart' as _i1017;
import 'package:mobile/core/logging/app_logger.dart' as _i766;
import 'package:mobile/core/logging/app_logger_impl.dart' as _i760;
import 'package:mobile/core/store/store_launcher.dart' as _i946;
import 'package:mobile/features/auth/data/app_links_source.dart' as _i892;
import 'package:mobile/features/auth/data/auth_api.dart' as _i88;
import 'package:mobile/features/auth/data/auth_data_module.dart' as _i901;
import 'package:mobile/features/auth/data/auth_platform.dart' as _i810;
import 'package:mobile/features/auth/data/auth_repository_impl.dart' as _i274;
import 'package:mobile/features/auth/data/authorized_api.dart' as _i443;
import 'package:mobile/features/auth/data/local_session_alert_notifier.dart'
    as _i165;
import 'package:mobile/features/auth/domain/auth_repository.dart' as _i173;
import 'package:mobile/features/auth/domain/auth_use_cases.dart' as _i253;
import 'package:mobile/features/auth/domain/deep_link_service.dart' as _i899;
import 'package:mobile/features/auth/domain/session_alert_notifier.dart'
    as _i54;
import 'package:mobile/features/auth/presentation/auth_presentation_module.dart'
    as _i282;
import 'package:mobile/features/auth/presentation/viewmodels/auth_view_model.dart'
    as _i990;
import 'package:mobile/features/auto_suggest/data/auto_suggest_repository_impl.dart'
    as _i826;
import 'package:mobile/features/auto_suggest/domain/auto_suggest_repository.dart'
    as _i334;
import 'package:mobile/features/auto_suggest/presentation/viewmodels/auto_suggest_view_model.dart'
    as _i788;
import 'package:mobile/features/budgets/data/budget_repository_impl.dart'
    as _i1036;
import 'package:mobile/features/budgets/domain/budget_repository.dart'
    as _i1073;
import 'package:mobile/features/budgets/domain/budget_use_cases.dart' as _i245;
import 'package:mobile/features/budgets/presentation/viewmodels/budget_view_model.dart'
    as _i137;
import 'package:mobile/features/calendar/data/calendar_repository_impl.dart'
    as _i918;
import 'package:mobile/features/calendar/domain/calendar_repository.dart'
    as _i791;
import 'package:mobile/features/calendar/domain/calendar_use_cases.dart'
    as _i471;
import 'package:mobile/features/calendar/presentation/viewmodels/calendar_view_model.dart'
    as _i622;
import 'package:mobile/features/categories/data/category_expansion_repository_impl.dart'
    as _i226;
import 'package:mobile/features/categories/data/category_repository_impl.dart'
    as _i613;
import 'package:mobile/features/categories/domain/category_expansion_repository.dart'
    as _i444;
import 'package:mobile/features/categories/domain/category_repository.dart'
    as _i561;
import 'package:mobile/features/categories/domain/category_use_cases.dart'
    as _i221;
import 'package:mobile/features/categories/presentation/viewmodels/category_view_model.dart'
    as _i961;
import 'package:mobile/features/category_suggest/data/category_suggest_repository_impl.dart'
    as _i395;
import 'package:mobile/features/category_suggest/domain/category_suggest_repository.dart'
    as _i353;
import 'package:mobile/features/category_suggest/presentation/viewmodels/category_suggest_view_model.dart'
    as _i276;
import 'package:mobile/features/consent/data/consent_repository_impl.dart'
    as _i925;
import 'package:mobile/features/consent/domain/consent_repository.dart'
    as _i123;
import 'package:mobile/features/consent/presentation/viewmodels/consent_view_model.dart'
    as _i571;
import 'package:mobile/features/debts/data/debt_repository_impl.dart' as _i464;
import 'package:mobile/features/debts/domain/debt_repository.dart' as _i249;
import 'package:mobile/features/debts/domain/debt_use_cases.dart' as _i468;
import 'package:mobile/features/debts/presentation/viewmodels/debt_view_model.dart'
    as _i79;
import 'package:mobile/features/feedback/data/feedback_repository_impl.dart'
    as _i216;
import 'package:mobile/features/feedback/domain/feedback.dart' as _i173;
import 'package:mobile/features/fx_rates/data/fx_rate_repository_impl.dart'
    as _i435;
import 'package:mobile/features/fx_rates/domain/fx_rate_repository.dart'
    as _i406;
import 'package:mobile/features/fx_rates/domain/fx_rate_use_cases.dart'
    as _i1002;
import 'package:mobile/features/goals/data/goal_repository_impl.dart' as _i258;
import 'package:mobile/features/goals/domain/goal_repository.dart' as _i625;
import 'package:mobile/features/goals/domain/goal_use_cases.dart' as _i840;
import 'package:mobile/features/goals/presentation/viewmodels/goal_forecast_view_model.dart'
    as _i464;
import 'package:mobile/features/goals/presentation/viewmodels/goal_view_model.dart'
    as _i814;
import 'package:mobile/features/home/domain/overview_use_cases.dart' as _i970;
import 'package:mobile/features/home/presentation/viewmodels/home_view_model.dart'
    as _i722;
import 'package:mobile/features/insights/data/insights_repository_impl.dart'
    as _i39;
import 'package:mobile/features/insights/domain/insights_repository.dart'
    as _i906;
import 'package:mobile/features/insights/presentation/viewmodels/insights_view_model.dart'
    as _i82;
import 'package:mobile/features/installments/data/card_installment_repository_impl.dart'
    as _i922;
import 'package:mobile/features/installments/domain/card_installment_repository.dart'
    as _i182;
import 'package:mobile/features/installments/domain/card_installment_use_cases.dart'
    as _i238;
import 'package:mobile/features/installments/presentation/viewmodels/installment_view_model.dart'
    as _i987;
import 'package:mobile/features/investments/data/investment_repository_impl.dart'
    as _i728;
import 'package:mobile/features/investments/domain/investment_repository.dart'
    as _i80;
import 'package:mobile/features/investments/domain/investment_use_cases.dart'
    as _i999;
import 'package:mobile/features/investments/presentation/viewmodels/investment_view_model.dart'
    as _i25;
import 'package:mobile/features/loans/data/loan_repository_impl.dart' as _i288;
import 'package:mobile/features/loans/domain/loan_repository.dart' as _i63;
import 'package:mobile/features/loans/domain/loan_use_cases.dart' as _i572;
import 'package:mobile/features/loans/presentation/viewmodels/loan_view_model.dart'
    as _i857;
import 'package:mobile/features/net_worth/data/net_worth_repository_impl.dart'
    as _i920;
import 'package:mobile/features/net_worth/domain/net_worth_repository.dart'
    as _i980;
import 'package:mobile/features/net_worth/domain/net_worth_use_cases.dart'
    as _i379;
import 'package:mobile/features/notifications/data/fcm_push_registrar.dart'
    as _i360;
import 'package:mobile/features/notifications/data/notification_repository_impl.dart'
    as _i419;
import 'package:mobile/features/notifications/data/push_token_repository_impl.dart'
    as _i460;
import 'package:mobile/features/notifications/domain/notification_repository.dart'
    as _i199;
import 'package:mobile/features/notifications/domain/notification_use_cases.dart'
    as _i338;
import 'package:mobile/features/notifications/domain/push_registrar.dart'
    as _i911;
import 'package:mobile/features/notifications/presentation/viewmodels/notification_view_model.dart'
    as _i921;
import 'package:mobile/features/onboarding/domain/pending_goal_use_cases.dart'
    as _i861;
import 'package:mobile/features/onboarding/presentation/viewmodels/first_run_nudges_view_model.dart'
    as _i779;
import 'package:mobile/features/profile/data/avatar_repository_impl.dart'
    as _i349;
import 'package:mobile/features/profile/data/gallery_avatar_picker.dart'
    as _i906;
import 'package:mobile/features/profile/data/profile_repository_impl.dart'
    as _i72;
import 'package:mobile/features/profile/data/share_account_file_sharer.dart'
    as _i429;
import 'package:mobile/features/profile/domain/account_export_use_case.dart'
    as _i410;
import 'package:mobile/features/profile/domain/account_file_sharer.dart'
    as _i1007;
import 'package:mobile/features/profile/domain/avatar_picker.dart' as _i719;
import 'package:mobile/features/profile/domain/avatar_repository.dart' as _i888;
import 'package:mobile/features/profile/domain/profile_repository.dart' as _i4;
import 'package:mobile/features/profile/domain/profile_use_cases.dart' as _i281;
import 'package:mobile/features/profile/domain/transactions_csv_export_use_case.dart'
    as _i421;
import 'package:mobile/features/profile/presentation/viewmodels/avatar_view_model.dart'
    as _i712;
import 'package:mobile/features/profile/presentation/viewmodels/data_export_view_model.dart'
    as _i1008;
import 'package:mobile/features/profile/presentation/viewmodels/profile_view_model.dart'
    as _i887;
import 'package:mobile/features/recurring/data/recurring_repository_impl.dart'
    as _i279;
import 'package:mobile/features/recurring/domain/recurring_repository.dart'
    as _i821;
import 'package:mobile/features/recurring/domain/recurring_use_cases.dart'
    as _i629;
import 'package:mobile/features/recurring/presentation/viewmodels/recurring_view_model.dart'
    as _i72;
import 'package:mobile/features/reports/data/report_repository_impl.dart'
    as _i931;
import 'package:mobile/features/reports/domain/report_repository.dart' as _i61;
import 'package:mobile/features/reports/domain/report_use_cases.dart' as _i146;
import 'package:mobile/features/reports/presentation/viewmodels/report_view_model.dart'
    as _i1044;
import 'package:mobile/features/server_config/data/server_config_repository_impl.dart'
    as _i758;
import 'package:mobile/features/server_config/data/server_config_vault.dart'
    as _i497;
import 'package:mobile/features/server_config/domain/app_limits.dart' as _i855;
import 'package:mobile/features/server_config/domain/server_config_repository.dart'
    as _i766;
import 'package:mobile/features/server_config/presentation/server_config_module.dart'
    as _i641;
import 'package:mobile/features/server_config/presentation/viewmodels/server_config_view_model.dart'
    as _i315;
import 'package:mobile/features/settings/data/faq_repository_impl.dart'
    as _i979;
import 'package:mobile/features/settings/data/faq_vault.dart' as _i835;
import 'package:mobile/features/settings/data/preference_vault.dart' as _i1060;
import 'package:mobile/features/settings/data/settings_repository_impl.dart'
    as _i1018;
import 'package:mobile/features/settings/domain/faq.dart' as _i5;
import 'package:mobile/features/settings/domain/settings_repository.dart'
    as _i1056;
import 'package:mobile/features/settings/domain/settings_use_cases.dart'
    as _i519;
import 'package:mobile/features/settings/presentation/viewmodels/settings_view_model.dart'
    as _i421;
import 'package:mobile/features/spend_forecast/data/spending_forecast_repository_impl.dart'
    as _i4;
import 'package:mobile/features/spend_forecast/domain/spending_forecast_repository.dart'
    as _i428;
import 'package:mobile/features/spend_forecast/presentation/viewmodels/spend_forecast_view_model.dart'
    as _i514;
import 'package:mobile/features/sync/data/sync_queue_vault.dart' as _i938;
import 'package:mobile/features/sync/data/sync_repository_impl.dart' as _i430;
import 'package:mobile/features/sync/domain/sync_repository.dart' as _i882;
import 'package:mobile/features/sync/domain/sync_use_cases.dart' as _i665;
import 'package:mobile/features/sync/presentation/viewmodels/sync_view_model.dart'
    as _i488;
import 'package:mobile/features/tags/data/tag_repository_impl.dart' as _i729;
import 'package:mobile/features/tags/domain/tag_repository.dart' as _i57;
import 'package:mobile/features/tags/domain/tag_use_cases.dart' as _i112;
import 'package:mobile/features/transaction_import/data/import_repository_impl.dart'
    as _i538;
import 'package:mobile/features/transaction_import/data/platform_import_file_picker.dart'
    as _i539;
import 'package:mobile/features/transaction_import/domain/import_file_picker.dart'
    as _i761;
import 'package:mobile/features/transaction_import/domain/import_repository.dart'
    as _i377;
import 'package:mobile/features/transaction_import/domain/import_use_cases.dart'
    as _i272;
import 'package:mobile/features/transaction_import/presentation/viewmodels/import_view_model.dart'
    as _i587;
import 'package:mobile/features/transactions/data/transaction_repository_impl.dart'
    as _i1020;
import 'package:mobile/features/transactions/domain/transaction_repository.dart'
    as _i931;
import 'package:mobile/features/transactions/domain/transaction_use_cases.dart'
    as _i292;
import 'package:mobile/features/transactions/presentation/viewmodels/transaction_results_view_model.dart'
    as _i1024;
import 'package:mobile/features/transactions/presentation/viewmodels/transaction_view_model.dart'
    as _i332;
import 'package:mobile/features/wallets/data/wallet_repository_impl.dart'
    as _i128;
import 'package:mobile/features/wallets/domain/wallet_repository.dart' as _i107;
import 'package:mobile/features/wallets/domain/wallet_use_cases.dart' as _i336;
import 'package:mobile/features/wallets/presentation/viewmodels/wallet_detail_view_model.dart'
    as _i599;
import 'package:mobile/features/wallets/presentation/viewmodels/wallet_view_model.dart'
    as _i251;

extension GetItInjectableX on _i174.GetIt {
// initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(
      this,
      environment,
      environmentFilter,
    );
    final serverConfigModule = _$ServerConfigModule();
    final authDataModule = _$AuthDataModule();
    final authPresentationModule = _$AuthPresentationModule();
    gh.lazySingleton<_i467.AppConfig>(() => _i467.AppConfig());
    gh.lazySingleton<_i321.AppVersion>(() => _i321.AppVersion());
    gh.lazySingleton<_i855.AppLimitsStore>(() => _i855.AppLimitsStore());
    gh.lazySingleton<_i761.ImportFilePicker>(
        () => _i539.PlatformImportFilePicker());
    gh.lazySingleton<_i835.FaqVault>(() => _i835.SecureFaqVault());
    gh.lazySingleton<_i1060.PreferenceVault>(
        () => _i1060.SecurePreferenceVault());
    gh.lazySingleton<_i938.SyncQueueVault>(() => _i938.SecureSyncQueueVault());
    gh.lazySingleton<_i810.AuthVault>(
        () => _i810.SecureAuthVault(gh<_i467.AppConfig>()));
    gh.lazySingleton<_i899.LinkSource>(() => _i892.AppLinksSource());
    gh.lazySingleton<_i54.SessionAlertNotifier>(
        () => _i165.LocalSessionAlertNotifier());
    gh.lazySingleton<_i497.ServerConfigVault>(
        () => _i497.SecureServerConfigVault());
    gh.lazySingleton<_i946.StoreLauncher>(
        () => _i946.UrlStoreLauncher(gh<_i467.AppConfig>()));
    gh.lazySingleton<_i719.AvatarPicker>(() => _i906.GalleryAvatarPicker());
    gh.lazySingleton<_i810.DeviceBiometrics>(
        () => _i810.LocalDeviceBiometrics());
    gh.lazySingleton<_i444.CategoryExpansionRepository>(
        () => _i226.CategoryExpansionRepositoryImpl());
    gh.lazySingleton<_i766.AppLogger>(() => _i760.AppLoggerImpl());
    gh.lazySingleton<_i1007.AccountFileSharer>(
        () => _i429.ShareAccountFileSharer());
    gh.lazySingleton<_i855.AppLimitsSource>(
        () => serverConfigModule.appLimits(gh<_i855.AppLimitsStore>()));
    gh.lazySingleton<_i899.DeepLinkService>(() => _i899.DeepLinkService(
          gh<_i899.LinkSource>(),
          gh<_i766.AppLogger>(),
        ));
    gh.lazySingleton<_i88.AuthApi>(() => _i88.HttpAuthApi(
          gh<_i467.AppConfig>(),
          gh<_i766.AppLogger>(),
        ));
    gh.lazySingleton<_i173.AuthRepository>(() => _i274.AuthRepositoryImpl(
          gh<_i88.AuthApi>(),
          gh<_i810.AuthVault>(),
          gh<_i810.DeviceBiometrics>(),
          gh<_i855.AppLimitsSource>(),
        ));
    gh.lazySingleton<_i1056.SettingsRepository>(
        () => _i1018.SettingsRepositoryImpl(gh<_i1060.PreferenceVault>()));
    gh.lazySingleton<_i1020.AnalyticsService>(
        () => _i862.DebugAnalyticsService(gh<_i766.AppLogger>()));
    gh.lazySingleton<_i443.AuthorizedApi>(
        () => authDataModule.authorizedApi(gh<_i173.AuthRepository>()));
    gh.lazySingleton<_i519.SettingsUseCases>(
        () => _i519.DefaultSettingsUseCases(gh<_i1056.SettingsRepository>()));
    gh.lazySingleton<_i5.FaqRepository>(() => _i979.FaqRepositoryImpl(
          gh<_i88.AuthApi>(),
          gh<_i835.FaqVault>(),
        ));
    gh.lazySingleton<_i63.LoanRepository>(
        () => _i288.LoanRepositoryImpl(gh<_i443.AuthorizedApi>()));
    gh.lazySingleton<_i561.CategoryRepository>(
        () => _i613.CategoryRepositoryImpl(gh<_i443.AuthorizedApi>()));
    gh.factory<_i253.AuthUseCases>(() => _i253.DefaultAuthUseCases(
          gh<_i173.AuthRepository>(),
          gh<_i855.AppLimitsSource>(),
        ));
    gh.lazySingleton<_i80.InvestmentRepository>(
        () => _i728.InvestmentRepositoryImpl(gh<_i443.AuthorizedApi>()));
    gh.lazySingleton<_i377.ImportRepository>(
        () => _i538.ImportRepositoryImpl(gh<_i443.AuthorizedApi>()));
    gh.lazySingleton<_i882.SyncRepository>(() => _i430.SyncRepositoryImpl(
          gh<_i443.AuthorizedApi>(),
          gh<_i938.SyncQueueVault>(),
          gh<_i766.AppLogger>(),
        ));
    gh.lazySingleton<_i428.SpendingForecastRepository>(
        () => _i4.SpendingForecastRepositoryImpl(gh<_i443.AuthorizedApi>()));
    gh.lazySingleton<_i199.NotificationRepository>(
        () => _i419.NotificationRepositoryImpl(gh<_i443.AuthorizedApi>()));
    gh.lazySingleton<_i334.AutoSuggestRepository>(
        () => _i826.AutoSuggestRepositoryImpl(gh<_i443.AuthorizedApi>()));
    gh.lazySingleton<_i791.CalendarRepository>(
        () => _i918.CalendarRepositoryImpl(gh<_i443.AuthorizedApi>()));
    gh.lazySingleton<_i888.AvatarRepository>(
        () => _i349.AvatarRepositoryImpl(gh<_i443.AuthorizedApi>()));
    gh.lazySingleton<_i931.TransactionRepository>(
        () => _i1020.TransactionRepositoryImpl(gh<_i443.AuthorizedApi>()));
    gh.lazySingleton<_i821.RecurringRepository>(
        () => _i279.RecurringRepositoryImpl(gh<_i443.AuthorizedApi>()));
    gh.lazySingleton<_i1073.BudgetRepository>(
        () => _i1036.BudgetRepositoryImpl(gh<_i443.AuthorizedApi>()));
    gh.lazySingleton<_i911.PushTokenRepository>(
        () => _i460.PushTokenRepositoryImpl(gh<_i443.AuthorizedApi>()));
    gh.lazySingleton<_i182.CardInstallmentRepository>(
        () => _i922.CardInstallmentRepositoryImpl(gh<_i443.AuthorizedApi>()));
    gh.factory<_i421.TransactionsCsvExportUseCase>(
        () => _i421.TransactionsCsvExportUseCase(
              gh<_i173.AuthRepository>(),
              gh<_i1007.AccountFileSharer>(),
            ));
    gh.factory<_i410.AccountExportUseCase>(() => _i410.AccountExportUseCase(
          gh<_i173.AuthRepository>(),
          gh<_i1007.AccountFileSharer>(),
        ));
    gh.lazySingleton<_i572.LoanUseCases>(() => _i572.DefaultLoanUseCases(
          gh<_i63.LoanRepository>(),
          gh<_i855.AppLimitsSource>(),
        ));
    gh.lazySingleton<_i980.NetWorthRepository>(
        () => _i920.NetWorthRepositoryImpl(gh<_i443.AuthorizedApi>()));
    gh.lazySingleton<_i906.InsightsRepository>(
        () => _i39.InsightsRepositoryImpl(gh<_i443.AuthorizedApi>()));
    gh.lazySingleton<_i107.WalletRepository>(
        () => _i128.WalletRepositoryImpl(gh<_i443.AuthorizedApi>()));
    gh.lazySingleton<_i4.ProfileRepository>(
        () => _i72.ProfileRepositoryImpl(gh<_i443.AuthorizedApi>()));
    gh.lazySingleton<_i353.CategorySuggestRepository>(
        () => _i395.CategorySuggestRepositoryImpl(gh<_i443.AuthorizedApi>()));
    gh.lazySingleton<_i61.ReportRepository>(
        () => _i931.ReportRepositoryImpl(gh<_i443.AuthorizedApi>()));
    gh.lazySingleton<_i173.FeedbackRepository>(
        () => _i216.FeedbackRepositoryImpl(gh<_i443.AuthorizedApi>()));
    gh.lazySingleton<_i625.GoalRepository>(
        () => _i258.GoalRepositoryImpl(gh<_i443.AuthorizedApi>()));
    gh.lazySingleton<_i57.TagRepository>(
        () => _i729.TagRepositoryImpl(gh<_i443.AuthorizedApi>()));
    gh.lazySingleton<_i249.DebtRepository>(
        () => _i464.DebtRepositoryImpl(gh<_i443.AuthorizedApi>()));
    gh.lazySingleton<_i245.BudgetUseCases>(() => _i245.DefaultBudgetUseCases(
          gh<_i1073.BudgetRepository>(),
          gh<_i855.AppLimitsSource>(),
        ));
    gh.lazySingleton<_i292.TransactionUseCases>(
        () => _i292.DefaultTransactionUseCases(
              gh<_i931.TransactionRepository>(),
              gh<_i855.AppLimitsSource>(),
            ));
    gh.lazySingleton<_i338.NotificationUseCases>(() =>
        _i338.DefaultNotificationUseCases(gh<_i199.NotificationRepository>()));
    gh.lazySingleton<_i406.FxRateRepository>(
        () => _i435.FxRateRepositoryImpl(gh<_i443.AuthorizedApi>()));
    gh.lazySingleton<_i123.ConsentRepository>(
        () => _i925.ConsentRepositoryImpl(gh<_i443.AuthorizedApi>()));
    gh.lazySingleton<_i665.SyncUseCases>(
        () => _i665.DefaultSyncUseCases(gh<_i882.SyncRepository>()));
    gh.lazySingleton<_i629.RecurringUseCases>(
        () => _i629.DefaultRecurringUseCases(
              gh<_i821.RecurringRepository>(),
              gh<_i855.AppLimitsSource>(),
            ));
    gh.lazySingleton<_i766.ServerConfigRepository>(
        () => _i758.ServerConfigRepositoryImpl(
              gh<_i443.AuthorizedApi>(),
              gh<_i497.ServerConfigVault>(),
              gh<_i88.AuthApi>(),
            ));
    gh.lazySingleton<_i468.DebtUseCases>(() => _i468.DefaultDebtUseCases(
          gh<_i249.DebtRepository>(),
          gh<_i855.AppLimitsSource>(),
        ));
    gh.lazySingleton<_i421.SettingsViewModel>(
        () => _i421.DefaultSettingsViewModel(
              gh<_i519.SettingsUseCases>(),
              gh<_i253.AuthUseCases>(),
              gh<_i1020.AnalyticsService>(),
            ));
    gh.lazySingleton<_i471.CalendarUseCases>(
        () => _i471.DefaultCalendarUseCases(gh<_i791.CalendarRepository>()));
    gh.lazySingleton<_i238.CardInstallmentUseCases>(
        () => _i238.DefaultCardInstallmentUseCases(
              gh<_i182.CardInstallmentRepository>(),
              gh<_i855.AppLimitsSource>(),
            ));
    gh.lazySingleton<_i315.ServerConfigViewModel>(
        () => _i315.ServerConfigViewModel(
              gh<_i766.ServerConfigRepository>(),
              gh<_i467.AppConfig>(),
              gh<_i855.AppLimitsStore>(),
            ));
    gh.lazySingleton<_i911.PushRegistrar>(() => _i360.FcmPushRegistrar(
          gh<_i911.PushTokenRepository>(),
          gh<_i54.SessionAlertNotifier>(),
        ));
    gh.lazySingleton<_i999.InvestmentUseCases>(
        () => _i999.DefaultInvestmentUseCases(
              gh<_i80.InvestmentRepository>(),
              gh<_i855.AppLimitsSource>(),
            ));
    gh.lazySingleton<_i272.ImportUseCases>(
        () => _i272.DefaultImportUseCases(gh<_i377.ImportRepository>()));
    gh.factory<_i1002.FxRateUseCases>(() => _i1002.FxRateUseCases(
          gh<_i406.FxRateRepository>(),
          gh<_i107.WalletRepository>(),
        ));
    gh.lazySingleton<_i379.NetWorthUseCases>(
        () => _i379.DefaultNetWorthUseCases(gh<_i980.NetWorthRepository>()));
    gh.lazySingleton<_i112.TagUseCases>(() => _i112.DefaultTagUseCases(
          gh<_i57.TagRepository>(),
          gh<_i855.AppLimitsSource>(),
        ));
    gh.lazySingleton<_i221.CategoryUseCases>(
        () => _i221.DefaultCategoryUseCases(
              gh<_i561.CategoryRepository>(),
              gh<_i855.AppLimitsSource>(),
            ));
    gh.lazySingleton<_i990.AuthViewModel>(
        () => authPresentationModule.authViewModel(
              gh<_i253.AuthUseCases>(),
              gh<_i519.SettingsUseCases>(),
              gh<_i54.SessionAlertNotifier>(),
              gh<_i1020.AnalyticsService>(),
              gh<_i338.NotificationUseCases>(),
            ));
    gh.lazySingleton<_i1017.FeatureFlagService>(() =>
        serverConfigModule.featureFlags(gh<_i315.ServerConfigViewModel>()));
    gh.lazySingleton<_i82.InsightsViewModel>(
        () => _i82.DefaultInsightsViewModel(
              gh<_i906.InsightsRepository>(),
              gh<_i1017.FeatureFlagService>(),
              gh<_i990.AuthViewModel>(),
            ));
    gh.lazySingleton<_i336.WalletUseCases>(() => _i336.DefaultWalletUseCases(
          gh<_i107.WalletRepository>(),
          gh<_i855.AppLimitsSource>(),
        ));
    gh.lazySingleton<_i622.CalendarViewModel>(() => _i622.CalendarViewModel(
          gh<_i471.CalendarUseCases>(),
          gh<_i990.AuthViewModel>(),
        ));
    gh.lazySingleton<_i840.GoalUseCases>(() => _i840.DefaultGoalUseCases(
          gh<_i625.GoalRepository>(),
          gh<_i855.AppLimitsSource>(),
        ));
    gh.lazySingleton<_i173.FeedbackUseCases>(
        () => _i173.DefaultFeedbackUseCases(
              gh<_i173.FeedbackRepository>(),
              gh<_i855.AppLimitsSource>(),
            ));
    gh.lazySingleton<_i146.ReportUseCases>(() => _i146.DefaultReportUseCases(
          gh<_i61.ReportRepository>(),
          gh<_i107.WalletRepository>(),
          gh<_i561.CategoryRepository>(),
        ));
    gh.factory<_i464.GoalForecastViewModel>(() => _i464.GoalForecastViewModel(
          gh<_i840.GoalUseCases>(),
          gh<_i1017.FeatureFlagService>(),
          gh<_i990.AuthViewModel>(),
        ));
    gh.lazySingleton<_i712.AvatarViewModel>(() => _i712.AvatarViewModel(
          gh<_i888.AvatarRepository>(),
          gh<_i719.AvatarPicker>(),
          gh<_i990.AuthViewModel>(),
        ));
    gh.factory<_i281.ProfileUseCases>(() => _i281.ProfileUseCases(
          gh<_i4.ProfileRepository>(),
          gh<_i855.AppLimitsSource>(),
        ));
    gh.lazySingleton<_i961.CategoryViewModel>(
        () => _i961.DefaultCategoryViewModel(
              gh<_i221.CategoryUseCases>(),
              gh<_i990.AuthViewModel>(),
              gh<_i444.CategoryExpansionRepository>(),
            ));
    gh.factory<_i587.ImportViewModel>(() => _i587.DefaultImportViewModel(
          gh<_i272.ImportUseCases>(),
          gh<_i336.WalletUseCases>(),
          gh<_i221.CategoryUseCases>(),
          gh<_i761.ImportFilePicker>(),
          gh<_i990.AuthViewModel>(),
          gh<_i855.AppLimitsSource>(),
        ));
    gh.factory<_i276.CategorySuggestViewModel>(
        () => _i276.CategorySuggestViewModel(
              gh<_i353.CategorySuggestRepository>(),
              gh<_i1017.FeatureFlagService>(),
            ));
    gh.factory<_i861.PendingGoalUseCases>(() => _i861.PendingGoalUseCases(
          gh<_i519.SettingsUseCases>(),
          gh<_i840.GoalUseCases>(),
          gh<_i336.WalletUseCases>(),
          gh<_i253.AuthUseCases>(),
        ));
    gh.lazySingleton<_i970.OverviewUseCases>(
        () => _i970.DefaultOverviewUseCases(
              gh<_i61.ReportRepository>(),
              gh<_i107.WalletRepository>(),
              gh<_i931.TransactionRepository>(),
              gh<_i561.CategoryRepository>(),
              gh<_i245.BudgetUseCases>(),
              gh<_i406.FxRateRepository>(),
              gh<_i855.AppLimitsSource>(),
              gh<_i379.NetWorthUseCases>(),
              gh<_i999.InvestmentUseCases>(),
              gh<_i572.LoanUseCases>(),
              gh<_i471.CalendarUseCases>(),
            ));
    gh.lazySingleton<_i779.FirstRunNudgesViewModel>(
        () => _i779.FirstRunNudgesViewModel(
              gh<_i861.PendingGoalUseCases>(),
              gh<_i519.SettingsUseCases>(),
              gh<_i245.BudgetUseCases>(),
              gh<_i855.AppLimitsSource>(),
              gh<_i338.NotificationUseCases>(),
            ));
    gh.lazySingleton<_i488.SyncViewModel>(() => _i488.DefaultSyncViewModel(
          gh<_i665.SyncUseCases>(),
          gh<_i990.AuthViewModel>(),
          gh<_i1020.AnalyticsService>(),
        ));
    gh.lazySingleton<_i251.WalletViewModel>(() => _i251.DefaultWalletViewModel(
          gh<_i336.WalletUseCases>(),
          gh<_i990.AuthViewModel>(),
          gh<_i887.ProfileViewModel>(),
        ));
    gh.lazySingleton<_i514.SpendForecastViewModel>(
        () => _i514.DefaultSpendForecastViewModel(
              gh<_i428.SpendingForecastRepository>(),
              gh<_i1017.FeatureFlagService>(),
              gh<_i990.AuthViewModel>(),
            ));
    gh.lazySingleton<_i887.ProfileViewModel>(
        () => _i887.DefaultProfileViewModel(
              gh<_i281.ProfileUseCases>(),
              gh<_i990.AuthViewModel>(),
              gh<_i410.AccountExportUseCase>(),
            ));
    gh.lazySingleton<_i814.GoalViewModel>(() => _i814.GoalViewModel(
          gh<_i840.GoalUseCases>(),
          gh<_i251.WalletViewModel>(),
          gh<_i887.ProfileViewModel>(),
          gh<_i990.AuthViewModel>(),
        ));
    gh.lazySingleton<_i788.AutoSuggestViewModel>(
        () => _i788.DefaultAutoSuggestViewModel(
              gh<_i334.AutoSuggestRepository>(),
              gh<_i1017.FeatureFlagService>(),
              gh<_i887.ProfileViewModel>(),
              gh<_i990.AuthViewModel>(),
            ));
    gh.lazySingleton<_i722.HomeViewModel>(() => _i722.DefaultHomeViewModel(
          gh<_i970.OverviewUseCases>(),
          gh<_i990.AuthViewModel>(),
          gh<_i887.ProfileViewModel>(),
          gh<_i421.SettingsViewModel>(),
          gh<_i488.SyncViewModel>(),
        ));
    gh.lazySingleton<_i79.DebtViewModel>(() => _i79.DebtViewModel(
          gh<_i468.DebtUseCases>(),
          gh<_i251.WalletViewModel>(),
          gh<_i887.ProfileViewModel>(),
          gh<_i990.AuthViewModel>(),
        ));
    gh.lazySingleton<_i571.ConsentViewModel>(
        () => _i571.DefaultConsentViewModel(
              gh<_i123.ConsentRepository>(),
              gh<_i421.SettingsViewModel>(),
              gh<_i887.ProfileViewModel>(),
            ));
    gh.factory<_i1008.DataExportViewModel>(
        () => _i1008.DefaultDataExportViewModel(
              gh<_i281.ProfileUseCases>(),
              gh<_i336.WalletUseCases>(),
              gh<_i292.TransactionUseCases>(),
              gh<_i421.TransactionsCsvExportUseCase>(),
              gh<_i887.ProfileViewModel>(),
              gh<_i990.AuthViewModel>(),
              gh<_i855.AppLimitsSource>(),
            ));
    gh.lazySingleton<_i137.BudgetViewModel>(() => _i137.DefaultBudgetViewModel(
          gh<_i245.BudgetUseCases>(),
          gh<_i561.CategoryRepository>(),
          gh<_i887.ProfileViewModel>(),
          gh<_i1056.SettingsRepository>(),
          gh<_i990.AuthViewModel>(),
          gh<_i855.AppLimitsSource>(),
        ));
    gh.lazySingleton<_i987.InstallmentViewModel>(
        () => _i987.InstallmentViewModel(
              gh<_i238.CardInstallmentUseCases>(),
              gh<_i251.WalletViewModel>(),
              gh<_i990.AuthViewModel>(),
            ));
    gh.lazySingleton<_i72.RecurringViewModel>(() => _i72.RecurringViewModel(
          gh<_i629.RecurringUseCases>(),
          gh<_i990.AuthViewModel>(),
          gh<_i251.WalletViewModel>(),
          gh<_i887.ProfileViewModel>(),
          gh<_i292.TransactionUseCases>(),
        ));
    gh.lazySingleton<_i25.InvestmentViewModel>(() => _i25.InvestmentViewModel(
          gh<_i999.InvestmentUseCases>(),
          gh<_i887.ProfileViewModel>(),
          gh<_i251.WalletViewModel>(),
          gh<_i990.AuthViewModel>(),
          gh<_i855.AppLimitsSource>(),
        ));
    gh.lazySingleton<_i921.NotificationViewModel>(
        () => _i921.DefaultNotificationViewModel(
              gh<_i338.NotificationUseCases>(),
              gh<_i990.AuthViewModel>(),
              gh<_i887.ProfileViewModel>(),
              gh<_i911.PushRegistrar>(),
            ));
    gh.lazySingleton<_i1044.ReportViewModel>(
        () => _i1044.DefaultReportViewModel(
              gh<_i146.ReportUseCases>(),
              gh<_i990.AuthViewModel>(),
              gh<_i1020.AnalyticsService>(),
              gh<_i887.ProfileViewModel>(),
              gh<_i488.SyncViewModel>(),
            ));
    gh.lazySingleton<_i332.TransactionViewModel>(
        () => _i332.DefaultTransactionViewModel(
              gh<_i292.TransactionUseCases>(),
              gh<_i221.CategoryUseCases>(),
              gh<_i112.TagUseCases>(),
              gh<_i336.WalletUseCases>(),
              gh<_i251.WalletViewModel>(),
              gh<_i281.ProfileUseCases>(),
              gh<_i990.AuthViewModel>(),
              gh<_i1020.AnalyticsService>(),
              gh<_i488.SyncViewModel>(),
              gh<_i1002.FxRateUseCases>(),
              gh<_i855.AppLimitsSource>(),
            ));
    gh.lazySingleton<_i857.LoanViewModel>(() => _i857.LoanViewModel(
          gh<_i572.LoanUseCases>(),
          gh<_i251.WalletViewModel>(),
          gh<_i887.ProfileViewModel>(),
          gh<_i990.AuthViewModel>(),
        ));
    gh.factoryParam<_i599.WalletDetailViewModel, String, dynamic>((
      walletId,
      _,
    ) =>
        _i599.DefaultWalletDetailViewModel(
          gh<_i292.TransactionUseCases>(),
          gh<_i332.TransactionViewModel>(),
          gh<_i1002.FxRateUseCases>(),
          walletId: walletId,
        ));
    gh.factoryParam<_i1024.TransactionResultsViewModel, bool?, String?>((
      deleted,
      accountId,
    ) =>
        _i1024.DefaultTransactionResultsViewModel(
          gh<_i292.TransactionUseCases>(),
          gh<_i332.TransactionViewModel>(),
          deleted: deleted,
          accountId: accountId,
        ));
    return this;
  }
}

class _$ServerConfigModule extends _i641.ServerConfigModule {}

class _$AuthDataModule extends _i901.AuthDataModule {}

class _$AuthPresentationModule extends _i282.AuthPresentationModule {}
