import 'package:dartz/dartz.dart';

import 'session_notice.dart';

/// [setup] is the first run after sign-up (confirm email, then an optional
/// PIN); everything in it can be skipped. Without a PIN a locked app asks for
/// the account's own sign-in again.
enum AuthStage { signedOut, setup, locked, unlocked }

enum AuthAction {
  login,
  register,
  requestVerification,
  verifyEmail,
  requestReset,

  /// Asks whether a reset link can still be used; spends nothing.
  checkReset,
  resetPassword,
}

enum AuthError {
  conflict,
  invalidInput,

  /// The category's kind does not fit the transaction type (expense/income).
  categoryKind,

  /// The expense still has refunds; deleting needs `refunds=cascade|keep`.
  refundExists,

  /// The refunds would add up to more than the expense.
  refundExceeds,

  /// A sale or edit would leave less than what was already sold.
  investmentOversell,

  /// The investment kind does not allow this (second buy on a deposit, a
  /// price on a deposit, editing a sale).
  investmentUnsupported,
  invalidEmail,
  passwordMismatch,
  credentials,

  /// Sign-up for an email that already has an account (the register call
  /// answers 202 either way; the sign-in that follows is what tells).
  emailTaken,
  invalidToken,
  rateLimited,
  network,
  storage,
  unavailable,
  wrongPin,
  expired,

  /// WA-P7-E01: staff locked the account; sign-in is refused until they unlock it.
  accountLocked,

  /// MOB-P6-006: the person closed the Apple or Google sheet. Nothing to say.
  cancelled,

  /// MOB-P6-006: the Apple or Google account's email already has a Freeva account (signed up
  /// with a password); accounts are never merged.
  emailInUse,

  /// MOB-P6-006: no Freeva account for this Apple or Google account yet, and the sign-in
  /// came from a screen without the terms note.
  termsRequired,

  /// Unlock needs the network: the 3-day offline window passed, this record
  /// was never checked against the server, or the phone clock went back.
  /// Not a wrong PIN and not counted as an attempt.
  offlineRequired,

  /// Unlocking with a different Apple or Google account than the one on this
  /// phone.
  otherAccount,
}

class AuthFailure {
  const AuthFailure(this.code, {this.retryAfter, this.serverCode});
  final AuthError code;
  final int? retryAfter;

  /// The server's own error code (`error.code` of the body), when it sent
  /// one. Lets a caller tell apart failures that share an [AuthError], such as
  /// the 409 of a schema mismatch and any other 409.
  final String? serverCode;
}

/// One signed-in device. Device fields are null for sessions made before the
/// server knew devices (BE-P6-001).
class AuthSession {
  const AuthSession(
    this.id,
    this.createdAt,
    this.expiresAt,
    this.current, {
    this.lastUsedAt,
    this.deviceName,
    this.platform,
    this.osVersion,
  });
  final String id;
  final DateTime createdAt;
  final DateTime expiresAt;
  final bool current;
  final DateTime? lastUsedAt;

  /// Model, e.g. "iPhone 15 Pro".
  final String? deviceName;

  /// `ios` or `android`.
  final String? platform;
  final String? osVersion;
}

abstract class AuthRepository {
  Future<Either<AuthFailure, AuthStage>> restore();

  /// The session that just ended reached its end date: not revoked, not a
  /// PIN lockout, not a sign-out. Unsent changes may wait for the next
  /// sign-in. Meaningful right after a failure with [AuthError.expired].
  bool get sessionEndedNaturally;

  /// MOB-P6-006: signs in with Apple; right(true) when this created the
  /// account. [termsAccepted] is sent only from Tạo tài khoản, where the terms
  /// note is shown.
  Future<Either<AuthFailure, bool>> signInWithApple({
    required bool termsAccepted,
  });

  /// Signs in with Google; same contract as [signInWithApple].
  Future<Either<AuthFailure, bool>> signInWithGoogle({
    required bool termsAccepted,
  });
  Future<Either<AuthFailure, Unit>> submit(
    AuthAction action,
    Map<String, String> fields,
  );
  Future<Either<AuthFailure, Unit>> setupPin(
    String pin,
    bool biometrics,
    String reason,
  );
  Future<Either<AuthFailure, Unit>> unlockPin(String pin);

  /// Signs in again on the lock screen of a phone without a PIN. True when
  /// the server did it; false when there was no network and the phone checked
  /// on its own: the password, or for Apple / Google its own lock ([reason]).
  Future<Either<AuthFailure, bool>> reauthenticate({
    String? password,
    String reason,
  });

  /// `apple` or `google` when the account signed in that way; null for a
  /// password (and for sessions saved before it was kept).
  Future<Either<AuthFailure, String?>> signInProvider();

  /// Whether this device has a PIN. Skipping it at sign-up leaves none.
  Future<Either<AuthFailure, bool>> pinSet();

  /// Checks [oldPin] (counted like an unlock attempt) and stores [newPin].
  Future<Either<AuthFailure, Unit>> changePin(String oldPin, String newPin);

  /// Signed-in password change. A wrong current password is
  /// [AuthError.credentials]; the other sessions end on the server.
  Future<Either<AuthFailure, Unit>> changePassword(String current, String next);

  /// Ends every session except this one.
  Future<Either<AuthFailure, Unit>> revokeOthers();
  Future<Either<AuthFailure, Unit>> unlockBiometric(String reason);
  Future<Either<AuthFailure, bool>> biometricAvailable();
  Future<Either<AuthFailure, bool>> biometricHardware();
  Future<Either<AuthFailure, bool>> biometricEnabled();

  /// Email this device signed in with; null for sessions saved before it was kept.
  Future<Either<AuthFailure, String?>> accountEmail();

  /// Name for "Chào {tên}" on the lock screen. Kept with the session record
  /// on this device and dropped with it; null or blank clears it.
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

  /// The account export JSON exactly as the API returned it. The server asks
  /// for the [password] again (SEC-P6-002); a wrong one is `credentials`.
  Future<Either<AuthFailure, String>> exportAccount({String? password});

  /// `MOB-P3-010`: the CSV body of `GET transactions/export.csv?[query]`,
  /// as received (UTF-8 BOM included).
  Future<Either<AuthFailure, List<int>>> exportTransactionsCsv(String query);

  /// Deletes the account on the server, then drops the session and PIN here.
  /// Nothing local is touched unless the server confirmed. Needs the
  /// [password] again (SEC-P6-002).
  Future<Either<AuthFailure, Unit>> deleteAccount({String? password});
}
