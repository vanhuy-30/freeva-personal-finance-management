import 'package:flutter/material.dart';
import 'package:mobile/core/theme/lucide_icons.g.dart';

import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/theme/tokens.g.dart';
import '../../../../core/widgets/freeva_banner.dart';
import '../../domain/auth_repository.dart';
import '../viewmodels/auth_view_model.dart';
import '../../../server_config/domain/app_limits.dart';
import '../../../../core/di/injection.dart';

/// Result of the last action on an account screen: a danger banner for a
/// failure, a success banner for a notice. Nothing when there is neither.
class AuthMessage extends StatelessWidget {
  const AuthMessage({required this.model, this.wrongCredentials, super.key});

  final AuthViewModel model;

  /// For a screen that asks for less than email and password.
  final String? wrongCredentials;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final failure = model.failure;
    final notice = model.notice;
    final done = switch (notice) {
      AuthNotice.passwordChanged => s.authPasswordChanged,
      AuthNotice.accountDeleted => s.authAccountDeleted,
      _ => null,
    };
    if (failure == null && done == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: FreevaSpace.s3),
      child: failure == null
          ? FreevaBanner(
              message: done!,
              icon: LucideIcons.circleCheck,
              tone: FreevaBannerTone.success,
            )
          : FreevaBanner(
              message:
                  failure.code == AuthError.credentials &&
                      wrongCredentials != null
                  ? wrongCredentials!
                  : authFailureText(s, failure),
              icon: LucideIcons.circleAlert,
              tone: FreevaBannerTone.danger,
            ),
    );
  }
}

/// Drops a failure once the person edits what they typed; a notice stays.
void clearAuthFailure(AuthViewModel model) {
  if (model.failure != null) model.clearMessage();
}

String authFailureText(S s, AuthFailure failure) => switch (failure.code) {
  AuthError.conflict => s.profileConflict,
  AuthError.invalidInput => s.authInvalidInput,
  AuthError.categoryKind => s.transactionCategoryKind,
  AuthError.refundExists || AuthError.refundExceeds => s.profileConflict,
  AuthError.investmentOversell => s.investmentOversell,
  AuthError.investmentUnsupported => s.investmentUnsupported,
  AuthError.invalidEmail => s.authInvalidEmail,
  AuthError.passwordMismatch => s.authPasswordMismatch,
  AuthError.credentials => s.authInvalidCredentials,
  AuthError.emailTaken => s.authEmailTaken,
  AuthError.invalidToken => s.authInvalidToken,
  AuthError.rateLimited => s.authRateLimited(failure.retryAfter ?? 900),
  AuthError.network => s.authNetworkError,
  AuthError.offlineRequired => s.authOfflineRequired,
  AuthError.storage => s.authStorageError,
  AuthError.unavailable => s.authUnavailable,
  AuthError.wrongPin => s.authWrongPin(
    getIt<AppLimitsSource>().requireLimits.pinMaxAttempts,
  ),
  AuthError.expired => s.authExpired,
  AuthError.accountLocked => s.authAccountLocked,
  AuthError.otherAccount => s.authOtherAccount,
  AuthError.emailInUse => s.authSocialEmailInUse,
  AuthError.termsRequired => s.authSocialNoAccount,
  // Never shown: the view model drops it (the person closed Apple's sheet).
  AuthError.cancelled => s.authUnavailable,
};
