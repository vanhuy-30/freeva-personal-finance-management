import 'dart:io';

import 'package:injectable/injectable.dart';

import '../../../core/di/injection.dart';
import '../../../core/feature_flags/feature_flag_service.dart';
import '../../server_config/domain/server_config.dart';

import '../../../core/analytics/analytics_service.dart';
import '../../notifications/domain/notification_use_cases.dart';
import '../../settings/domain/settings_use_cases.dart';
import '../domain/auth_use_cases.dart';
import '../domain/session_alert_notifier.dart';
import 'viewmodels/auth_view_model.dart';

@module
abstract class AuthPresentationModule {
  @lazySingleton
  AuthViewModel authViewModel(
    AuthUseCases useCases,
    SettingsUseCases settings,
    SessionAlertNotifier alerts,
    AnalyticsService analytics,
    NotificationUseCases notifications,
  ) => DefaultAuthViewModel(
    useCases,
    settings: settings,
    alerts: alerts,
    analytics: analytics,
    notifications: notifications,
    // Read on each build, through getIt: the flag service sits on the server
    // config, which itself watches this view model.
    appleSignIn: () =>
        Platform.isIOS &&
        getIt<FeatureFlagService>().isEnabled(FeatureFlags.appleSignIn),
    googleSignIn: () =>
        (Platform.isIOS || Platform.isAndroid) &&
        getIt<FeatureFlagService>().isEnabled(FeatureFlags.googleSignIn),
  );
}
