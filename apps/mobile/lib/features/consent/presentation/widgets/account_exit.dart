import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection.dart';
import '../../../auth/domain/auth_repository.dart';
import '../../../auth/presentation/viewmodels/auth_view_model.dart';
import '../../../profile/presentation/widgets/delete_account_dialog.dart';

/// "Xóa tài khoản" from the consent screens: the same popup as Cá nhân, with
/// "Xuất dữ liệu trước" opening the export screen.
Future<void> confirmDeleteAccount(BuildContext context) async {
  final auth = getIt<AuthViewModel>();
  final result = await showDeleteAccountDialog(
    context,
    onDelete: (password) async {
      await auth.deleteAccount(password: password);
      if (auth.stage == AuthStage.signedOut) return null;
      return auth.failure ?? const AuthFailure(AuthError.unavailable);
    },
  );
  if (!context.mounted || result != DeleteAccountResult.export) return;
  unawaited(context.push('/me/export'));
}

Future<void> signOut() => getIt<AuthViewModel>().logout();
