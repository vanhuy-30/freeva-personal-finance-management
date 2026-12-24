import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/theme/lucide_icons.g.dart';

import '../../../../core/l10n/generated/app_localizations.dart';
import '../../../../core/theme/tokens.g.dart';
import '../../../../core/widgets/consent_checkbox.dart';
import '../../../../core/widgets/freeva_button.dart';
import '../../../../core/widgets/freeva_pill_field.dart';
import '../../../../core/widgets/password_checklist.dart';
import '../../domain/password_check.dart';
import '../viewmodels/auth_view_model.dart';
import '../widgets/auth_message.dart';
import '../widgets/auth_scaffold.dart';
import '../../../server_config/domain/app_limits.dart';
import '../../../../core/di/injection.dart';

/// Tạo tài khoản bằng email: password with a live checklist, repeat, and
/// the Terms checkbox.
class RegisterPage extends StatefulWidget {
  const RegisterPage({required this.model, super.key});

  final AuthViewModel model;

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  // Seeded from the model's draft and written back on every change, so the
  // form survives opening the terms and coming back.
  late final _draft = widget.model.registerDraft;
  late final _email = TextEditingController(
    text: _draft.email.isEmpty ? widget.model.email : _draft.email,
  );
  late final _password = TextEditingController(text: _draft.password);
  late final _repeat = TextEditingController(text: _draft.repeat);
  late var _agreed = _draft.agreed;

  @override
  void initState() {
    super.initState();
    _email.addListener(() => _draft.email = _email.text);
    _password.addListener(() => _draft.password = _password.text);
    _repeat.addListener(() => _draft.repeat = _repeat.text);
  }

  PasswordCheck get _check => PasswordCheck(
    _password.text,
    _repeat.text,
    getIt<AppLimitsSource>().requireLimits,
  );

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _repeat.dispose();
    super.dispose();
  }

  void _edited() {
    clearAuthFailure(widget.model);
    setState(() {});
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    await widget.model.register(
      _email.text,
      _password.text,
      _repeat.text,
      termsAccepted: _agreed,
    );
    // The passwords stay on a failed try (cold server, no network) so the
    // person can press the button again instead of typing everything again.
    if (!mounted) return;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final model = widget.model;
    final idle = !model.loading;
    final ready = _check.valid && _check.matches && _agreed;
    return AuthScaffold(
      title: s.authCreateAccount,
      onBack: idle ? () => model.goTo(AuthStep.signUp) : null,
      // The switch link is 44 high around 18 px of text: 32 − 12.
      bottomInset: 20,
      footer: AuthSwitchLink(
        prompt: s.authHaveAccount,
        action: s.authLogin,
        onTap: idle ? () => model.goTo(AuthStep.login) : null,
      ),
      children: [
        const SizedBox(height: FreevaSpace.s6),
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
              const SizedBox(height: 10),
              FreevaPillField(
                label: s.authPassword,
                icon: LucideIcons.lock,
                controller: _password,
                obscure: true,
                autofillHints: const [AutofillHints.newPassword],
                textInputAction: TextInputAction.next,
                onChanged: (_) => _edited(),
              ),
              const SizedBox(height: 10),
              FreevaPillField(
                label: s.authConfirmPassword,
                icon: LucideIcons.shieldCheck,
                controller: _repeat,
                obscure: true,
                autofillHints: const [AutofillHints.newPassword],
                textInputAction: TextInputAction.done,
                onChanged: (_) => _edited(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        PasswordStrengthBar(check: _check),
        const SizedBox(height: FreevaSpace.s3),
        PasswordChecklist(check: _check),
        const SizedBox(height: FreevaSpace.s5),
        ConsentCheckbox(
          checked: _agreed,
          onChanged: (value) => setState(() {
            _agreed = value;
            _draft.agreed = value;
          }),
          onTerms: () => context.push('/help/legal?doc=terms'),
          onPrivacy: () => context.push('/help/legal?doc=privacy'),
        ),
        AuthMessage(model: model),
        const SizedBox(height: FreevaSpace.s6),
        FreevaButton(
          label: s.authCreateAccount,
          size: FreevaButtonSize.l,
          expand: true,
          loading: model.loading,
          onPressed: ready ? _submit : null,
        ),
      ],
    );
  }
}
