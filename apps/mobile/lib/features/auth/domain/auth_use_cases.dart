import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import 'auth_repository.dart';
import 'session_notice.dart';
import '../../server_config/domain/app_limits.dart';

abstract class AuthUseCases {
  Future<Either<AuthFailure, AuthStage>> restore();

  /// See [AuthRepository.sessionEndedNaturally].
  bool get sessionEndedNaturally;

  /// MOB-P6-006: see [AuthRepository.signInWithApple].
  Future<Either<AuthFailure, bool>> signInWithApple({
    required bool termsAccepted,
  });

  /// See [AuthRepository.signInWithGoogle].
  Future<Either<AuthFailure, bool>> signInWithGoogle({
    required bool termsAccepted,
  });
  Future<Either<AuthFailure, Unit>> submit(
    AuthAction action,
    Map<String, String> fields,
  );
  Future<Either<AuthFailure, Unit>> setupPin(
    String pin,
    String confirmation,
    bool biometrics,
    String reason,
  );
  Future<Either<AuthFailure, Unit>> unlockPin(String pin);
  Future<Either<AuthFailure, bool>> reauthenticate({
    String? password,
    String reason,
  });
  Future<Either<AuthFailure, String?>> signInProvider();
  Future<Either<AuthFailure, bool>> pinSet();
  Future<Either<AuthFailure, Unit>> changePin(
    String oldPin,
    String newPin,
    String confirmation,
  );
  Future<Either<AuthFailure, Unit>> changePassword(
    String current,
    String next,
    String confirmation,
  );
  Future<Either<AuthFailure, Unit>> revokeOthers();
  Future<Either<AuthFailure, Unit>> unlockBiometric(String reason);
  Future<Either<AuthFailure, bool>> biometricAvailable();
  Future<Either<AuthFailure, bool>> biometricHardware();
  Future<Either<AuthFailure, bool>> biometricEnabled();
  Future<Either<AuthFailure, String?>> accountEmail();
  Future<Either<AuthFailure, Unit>> rememberName(String? name);
  Future<Either<AuthFailure, String?>> savedName();
  Future<Either<AuthFailure, Unit>> setBiometricEnabled(
    bool enabled,
    String reason,
  );
  Future<Either<AuthFailure, List<AuthSession>>> sessions();
  Future<Either<AuthFailure, SessionNoticeDecision>> observeSessions();
  Future<Either<AuthFailure, Unit>> revoke(String? id);
  Future<Either<AuthFailure, Unit>> logout();
  Future<Either<AuthFailure, Unit>> forgetDevice();
  Future<Either<AuthFailure, Unit>> deleteAccount({String? password});
}

@Injectable(as: AuthUseCases)
class DefaultAuthUseCases implements AuthUseCases {
  DefaultAuthUseCases(this._repository, this._limits);
  final AuthRepository _repository;

  /// Password and email rules from server config (MOB-P5-001).
  final AppLimitsSource _limits;

  @override
  bool get sessionEndedNaturally => _repository.sessionEndedNaturally;

  @override
  Future<Either<AuthFailure, AuthStage>> restore() => _repository.restore();
  @override
  Future<Either<AuthFailure, bool>> signInWithApple({
    required bool termsAccepted,
  }) => _repository.signInWithApple(termsAccepted: termsAccepted);
  @override
  Future<Either<AuthFailure, bool>> signInWithGoogle({
    required bool termsAccepted,
  }) => _repository.signInWithGoogle(termsAccepted: termsAccepted);
  @override
  Future<Either<AuthFailure, Unit>> submit(
    AuthAction action,
    Map<String, String> fields,
  ) {
    final requiredFields = switch (action) {
      AuthAction.login => {'email', 'password'},
      AuthAction.register => {'email', 'password', 'termsAccepted'},
      AuthAction.requestVerification || AuthAction.requestReset => {'email'},
      AuthAction.verifyEmail || AuthAction.checkReset => {'token'},
      AuthAction.resetPassword => {'token', 'password'},
    };
    if (fields.length != requiredFields.length ||
        !fields.keys.toSet().containsAll(requiredFields)) {
      return Future.value(left(const AuthFailure(AuthError.invalidInput)));
    }
    final email = fields['email']?.trim().toLowerCase();
    final password = fields['password'];
    final token = fields['token'];
    // Sign-up needs the Terms and Privacy box ticked.
    if (action == AuthAction.register && fields['termsAccepted'] != 'true') {
      return Future.value(left(const AuthFailure(AuthError.invalidInput)));
    }
    // A new password needs a letter and a digit (any script); login keeps
    // the length rule only, so older passwords still work.
    final newPassword =
        action == AuthAction.register || action == AuthAction.resetPassword;
    // A bad email is told apart so the screen can say so before any call.
    final rules = _limits.requireLimits;
    if (email != null &&
        (email.length > rules.emailMaxLength ||
            !RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email))) {
      return Future.value(left(const AuthFailure(AuthError.invalidEmail)));
    }
    // Login checks only the cap: a raised minimum must not lock out older
    // passwords (the API keeps its own floor for login).
    final passwordOk =
        password == null ||
        (newPassword
            ? validPasswordLength(password, rules)
            : password.isNotEmpty &&
                  password.length <= rules.passwordMaxLength);
    if (!passwordOk ||
        (newPassword && password != null && !hasLetterAndDigit(password)) ||
        (token != null && !RegExp(r'^[a-f0-9]{64}$').hasMatch(token))) {
      return Future.value(left(const AuthFailure(AuthError.invalidInput)));
    }
    return _repository.submit(action, {
      ...fields,
      if (email != null) 'email': email,
    });
  }

  @override
  Future<Either<AuthFailure, Unit>> setupPin(
    String pin,
    String confirmation,
    bool biometrics,
    String reason,
  ) {
    if (!RegExp(r'^\d{6}$').hasMatch(pin) || pin != confirmation) {
      return Future.value(left(const AuthFailure(AuthError.invalidInput)));
    }
    return _repository.setupPin(pin, biometrics, reason);
  }

  @override
  Future<Either<AuthFailure, Unit>> unlockPin(String pin) =>
      _repository.unlockPin(pin);
  @override
  Future<Either<AuthFailure, bool>> reauthenticate({
    String? password,
    String reason = '',
  }) => _repository.reauthenticate(password: password, reason: reason);
  @override
  Future<Either<AuthFailure, String?>> signInProvider() =>
      _repository.signInProvider();
  @override
  Future<Either<AuthFailure, bool>> pinSet() => _repository.pinSet();
  @override
  Future<Either<AuthFailure, Unit>> changePin(
    String oldPin,
    String newPin,
    String confirmation,
  ) {
    final pin = RegExp(r'^\d{6}$');
    if (!pin.hasMatch(oldPin) || !pin.hasMatch(newPin)) {
      return Future.value(left(const AuthFailure(AuthError.invalidInput)));
    }
    if (newPin != confirmation) {
      return Future.value(left(const AuthFailure(AuthError.passwordMismatch)));
    }
    if (newPin == oldPin) {
      return Future.value(left(const AuthFailure(AuthError.invalidInput)));
    }
    return _repository.changePin(oldPin, newPin);
  }

  @override
  Future<Either<AuthFailure, Unit>> changePassword(
    String current,
    String next,
    String confirmation,
  ) {
    if (next != confirmation) {
      return Future.value(left(const AuthFailure(AuthError.passwordMismatch)));
    }
    final rules = _limits.requireLimits;
    if (current.isEmpty ||
        current.length > rules.passwordMaxLength ||
        !validPasswordLength(next, rules) ||
        !hasLetterAndDigit(next) ||
        next == current) {
      return Future.value(left(const AuthFailure(AuthError.invalidInput)));
    }
    return _repository.changePassword(current, next);
  }

  @override
  Future<Either<AuthFailure, Unit>> revokeOthers() =>
      _repository.revokeOthers();
  @override
  Future<Either<AuthFailure, Unit>> unlockBiometric(String reason) =>
      _repository.unlockBiometric(reason);
  @override
  Future<Either<AuthFailure, bool>> biometricAvailable() =>
      _repository.biometricAvailable();
  @override
  Future<Either<AuthFailure, bool>> biometricHardware() =>
      _repository.biometricHardware();
  @override
  Future<Either<AuthFailure, bool>> biometricEnabled() =>
      _repository.biometricEnabled();
  @override
  Future<Either<AuthFailure, String?>> accountEmail() =>
      _repository.accountEmail();
  @override
  Future<Either<AuthFailure, Unit>> rememberName(String? name) =>
      _repository.rememberName(name);
  @override
  Future<Either<AuthFailure, String?>> savedName() => _repository.savedName();
  @override
  Future<Either<AuthFailure, Unit>> setBiometricEnabled(
    bool enabled,
    String reason,
  ) => _repository.setBiometricEnabled(enabled, reason);
  @override
  Future<Either<AuthFailure, List<AuthSession>>> sessions() =>
      _repository.sessions();
  @override
  Future<Either<AuthFailure, SessionNoticeDecision>> observeSessions() =>
      _repository.observeSessions();
  @override
  Future<Either<AuthFailure, Unit>> revoke(String? id) =>
      _repository.revoke(id);
  @override
  Future<Either<AuthFailure, Unit>> logout() => _repository.logout();
  @override
  Future<Either<AuthFailure, Unit>> forgetDevice() =>
      _repository.forgetDevice();
  @override
  Future<Either<AuthFailure, Unit>> deleteAccount({String? password}) =>
      _repository.deleteAccount(password: password);
}

/// New-password length: server `password.minLength` to `limit.passwordMaxLength`.
bool validPasswordLength(String password, AppLimits limits) =>
    password.length >= limits.passwordMinLength &&
    password.length <= limits.passwordMaxLength;

/// At least one letter and one digit, in any script (Vietnamese included).
bool hasLetterAndDigit(String password) =>
    RegExp(r'\p{L}', unicode: true).hasMatch(password) &&
    RegExp(r'\p{Nd}', unicode: true).hasMatch(password);
