import 'package:flutter/material.dart';
import 'package:mobile/core/theme/lucide_icons.g.dart';

import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/tokens.g.dart';
import '../../../../core/widgets/freeva_button.dart';
import '../../../../core/widgets/freeva_pill_field.dart';
import '../../../../core/widgets/freeva_toast.dart';
import '../../../../core/widgets/social_sign_in_button.dart';
import '../../../../core/di/injection.dart';
import '../../../sync/presentation/viewmodels/sync_view_model.dart';
import '../../../sync/presentation/widgets/retained_changes_note.dart';
import '../viewmodels/auth_view_model.dart';
import '../widgets/auth_message.dart';
import '../widgets/auth_scaffold.dart';

/// Đăng nhập: email and password on one screen.
class LoginPage extends StatefulWidget {
  const LoginPage({required this.model, super.key});

  final AuthViewModel model;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  late final _email = TextEditingController(text: widget.model.email);
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    await widget.model.login(_email.text, _password.text);
    if (mounted && widget.model.failure == null) _password.clear();
  }

  /// Carries the typed email over; the next screen lets them edit it.
  void _forgot() {
    widget.model.draftEmail(_email.text);
    widget.model.goTo(AuthStep.forgot);
  }

  void _soon() =>
      showFreevaToast(context, message: S.of(context).authSocialSoon);

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final c = context.colors;
    final model = widget.model;
    final idle = !model.loading;
    return AuthScaffold(
      title: s.authLogin,
      topGap: 64,
      // The switch link is 44 high around 18 px of text: 40 − 12.
      bottomInset: 28,
      footer: AuthSwitchLink(
        prompt: s.authNoAccount,
        action: s.authRegister,
        onTap: idle ? () => model.goTo(AuthStep.signUp) : null,
      ),
      children: [
        const SizedBox(height: FreevaSpace.s8),
        AutofillGroup(
          child: Column(
            children: [
              FreevaPillField(
                label: s.authEmail,
                icon: LucideIcons.mail,
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                textInputAction: TextInputAction.next,
                onChanged: (_) => clearAuthFailure(model),
              ),
              const SizedBox(height: FreevaSpace.s3),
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
            ],
          ),
        ),
        const SizedBox(height: FreevaSpace.s2),
        Center(
          child: TextButton(
            onPressed: idle ? _forgot : null,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.all(FreevaSpace.s3),
              foregroundColor: c.textOnWash,
            ),
            child: Text(
              s.authRecoverTitle,
              style: FreevaTypography.bodyM.copyWith(
                fontWeight: FontWeight.w500,
                color: c.textOnWash,
                decoration: TextDecoration.underline,
                decorationColor: c.textOnWash,
              ),
            ),
          ),
        ),
        AuthMessage(model: model),
        if (getIt.isRegistered<SyncViewModel>())
          RetainedChangesNote(sync: getIt<SyncViewModel>()),
        const SizedBox(height: FreevaSpace.s2),
        FreevaButton(
          label: s.authLogin,
          size: FreevaButtonSize.l,
          expand: true,
          loading: model.loading,
          onPressed: _submit,
        ),
        const _OrDivider(),
        SocialSignInButton(
          provider: SocialProvider.google,
          label: s.authContinueGoogle,
          onPressed: !model.googleSignInAvailable
              ? _soon
              : idle
              ? () => model.signInWithGoogle(signUp: false)
              : null,
        ),
        const SizedBox(height: 10),
        SocialSignInButton(
          provider: SocialProvider.apple,
          label: s.authContinueApple,
          onPressed: !model.appleSignInAvailable
              ? _soon
              : idle
              ? () => model.signInWithApple(signUp: false)
              : null,
        ),
      ],
    );
  }
}

class _OrDivider extends StatelessWidget {
  const _OrDivider();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: FreevaSpace.s6),
      child: Row(
        children: [
          Expanded(child: Divider(height: 1, color: c.borderDefault)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: FreevaSpace.s3),
            child: Text(
              S.of(context).authOr,
              style: FreevaTypography.bodyS.copyWith(color: c.textSecondary),
            ),
          ),
          Expanded(child: Divider(height: 1, color: c.borderDefault)),
        ],
      ),
    );
  }
}
