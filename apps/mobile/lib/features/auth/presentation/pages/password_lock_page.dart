import 'package:flutter/material.dart';
import 'package:mobile/core/theme/lucide_icons.g.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/tokens.g.dart';
import '../../../../core/widgets/freeva_button.dart';
import '../../../../core/widgets/freeva_dialog.dart';
import '../../../../core/widgets/freeva_pill_field.dart';
import '../../../../core/widgets/social_sign_in_button.dart';
import '../../../sync/presentation/viewmodels/sync_view_model.dart';
import '../viewmodels/auth_view_model.dart';
import '../widgets/auth_message.dart';
import '../widgets/auth_scaffold.dart';

/// Lock screen of a phone without a PIN: the account signs in again, with its
/// password or the Apple / Google account it used.
class PasswordLockPage extends StatefulWidget {
  const PasswordLockPage({required this.model, super.key});

  final AuthViewModel model;

  @override
  State<PasswordLockPage> createState() => _PasswordLockPageState();
}

class _PasswordLockPageState extends State<PasswordLockPage> {
  final _password = TextEditingController();

  /// Null until read, so a social account never sees a password field.
  String? _method;

  AuthViewModel get model => widget.model;

  @override
  void initState() {
    super.initState();
    model.signInProvider().then((provider) {
      if (mounted) setState(() => _method = provider ?? 'password');
    });
  }

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    await model.reauthenticate(password: _password.text);
  }

  Future<void> _continueWithProvider() =>
      model.reauthenticate(reason: S.of(context).offlineUnlockReason);

  /// Signing out drops what was never sent, so it is confirmed first.
  Future<bool> _signOut() async {
    final s = S.of(context);
    final unsynced =
        getIt.isRegistered<SyncViewModel>() &&
        getIt<SyncViewModel>().items.isNotEmpty;
    final confirmed = await showFreevaConfirm(
      context: context,
      title: s.lockSignOutTitle,
      message: unsynced ? s.authLinkSignOutUnsynced : s.lockSignOutBody,
      icon: LucideIcons.logOut,
      iconTone: FreevaDialogTone.danger,
      cancelLabel: s.commonCancel,
      confirmLabel: s.lockSignOutConfirm,
    );
    if (confirmed) await model.forgetDevice();
    return confirmed;
  }

  Future<void> _createAccount() async {
    final auth = model;
    if (await _signOut()) auth.goTo(AuthStep.signUp);
  }

  Future<void> _forgot() async {
    final auth = model;
    final email = await auth.accountEmail();
    if (!mounted || !await _signOut()) return;
    auth
      ..draftEmail(email ?? '')
      ..goTo(AuthStep.forgot);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.colors;
    final idle = !model.loading;
    final method = _method;
    final name = model.name;
    return AuthScaffold(
      title: name == null ? s.authLockWelcome : s.authLockGreeting(name),
      topGap: 64,
      bottomInset: 28,
      footer: AuthSwitchLink(
        action: s.lockOtherAccount,
        onTap: idle ? _createAccount : null,
      ),
      children: [
        const SizedBox(height: FreevaSpace.s2),
        Text(
          method == null || method == 'password'
              ? s.passwordLockSubtitle
              : s.socialLockSubtitle,
          textAlign: TextAlign.center,
          style: FreevaTypography.bodyM.copyWith(color: c.textSecondary),
        ),
        const SizedBox(height: FreevaSpace.s8),
        if (method == 'password') ...[
          FreevaPillField(
            label: s.authPassword,
            icon: LucideIcons.lock,
            controller: _password,
            obscure: true,
            autofillHints: const [AutofillHints.password],
            textInputAction: TextInputAction.go,
            onChanged: (_) => clearAuthFailure(model),
            onSubmitted: idle ? (_) => _submit() : null,
          ),
          const SizedBox(height: FreevaSpace.s2),
          Center(
            child: TextButton(
              onPressed: idle ? _forgot : null,
              style: TextButton.styleFrom(
                padding: const EdgeInsets.all(FreevaSpace.s3),
                foregroundColor: c.textOnWash,
              ),
              child: Text(s.authRecoverTitle),
            ),
          ),
          AuthMessage(model: model, wrongCredentials: s.passwordLockWrong),
          const SizedBox(height: FreevaSpace.s2),
          FreevaButton(
            label: s.authLogin,
            size: FreevaButtonSize.l,
            expand: true,
            loading: model.loading,
            onPressed: _submit,
          ),
        ] else if (method != null) ...[
          SocialSignInButton(
            provider: method == 'apple'
                ? SocialProvider.apple
                : SocialProvider.google,
            label: method == 'apple'
                ? s.authContinueApple
                : s.authContinueGoogle,
            onPressed: idle ? _continueWithProvider : null,
          ),
          AuthMessage(model: model),
        ],
      ],
    );
  }
}
