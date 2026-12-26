import 'package:dartz/dartz.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/analytics/analytics_event.dart';
import '../../../../core/analytics/analytics_service.dart';
import '../../../notifications/domain/notification_use_cases.dart';
import '../../../settings/domain/app_preferences.dart';
import '../../../settings/domain/settings_use_cases.dart';
import '../../domain/auth_repository.dart';
import '../../domain/auth_use_cases.dart';
import '../../domain/session_alert_notifier.dart';

/// Screens of the signed-out flow. [welcome] shows once on a fresh install;
/// [signUp] is the "Tạo tài khoản Freeva" choice; [reset] opens from the link
/// in the email.
enum AuthStep { welcome, signUp, login, register, forgot, reset, resetExpired }

enum AuthNotice { verificationSent, resetSent, passwordChanged, accountDeleted }

/// What was typed on "Tạo tài khoản", kept for as long as the app runs so
/// opening Điều khoản or Chính sách (or any rebuild) and coming back loses
/// nothing. Memory only; cleared on success and on sign-out.
class RegisterDraft {
  String email = '';
  String password = '';
  String repeat = '';
  bool agreed = false;

  void clear() {
    email = '';
    password = '';
    repeat = '';
    agreed = false;
  }
}

abstract class AuthViewModel extends ChangeNotifier {
  RegisterDraft get registerDraft;

  AuthStage get stage;
  AuthStep get step;

  /// Email last typed on sign-in, sign-up or "Quên mật khẩu".
  String get email;
  AuthNotice? get notice;
  Future<void> login(String email, String password);

  /// MOB-P6-006: whether "Tiếp tục với Apple" signs in (iPhone and the
  /// `apple_sign_in` flag on); otherwise the button says "Sắp có".
  bool get appleSignInAvailable;

  /// Signs in with Apple. [signUp]: from Tạo tài khoản, where the terms note
  /// is shown, so a new account may be made. From Đăng nhập, an Apple ID
  /// without an account moves to Tạo tài khoản with a note.
  Future<void> signInWithApple({required bool signUp});

  /// Whether "Tiếp tục với Google" signs in (iPhone or Android and the
  /// `google_sign_in` flag on); otherwise the button says "Sắp có".
  bool get googleSignInAvailable;

  /// Signs in with Google; [signUp] as for [signInWithApple].
  Future<void> signInWithGoogle({required bool signUp});

  /// The account was just made with Apple: its email is already verified, so
  /// setup starts at the questions.
  bool get emailVerifiedAtSignUp;
  Future<void> register(
    String email,
    String password,
    String confirmation, {
    required bool termsAccepted,
  });
  Future<void> requestReset(String email);
  Future<void> resetPassword(
    String token,
    String password,
    String confirmation,
  );
  Future<void> resendVerification();
  void goTo(AuthStep step);

  /// Keeps what was typed in the email field so the next screen can start
  /// from it ("Quên mật khẩu" opens with the sign-in email).
  void draftEmail(String value);

  /// Leaves Welcome for [next] and remembers it was shown, so it never repeats.
  Future<void> leaveWelcome(AuthStep next);

  /// Opens the new-password screen for the token from the reset email.
  void startReset(String token);

  /// Opens the screen for a reset link: first asks the server whether the
  /// token is still good, and says "Link đã hết hạn" at once if not, instead
  /// of letting the person type a password first. A check that cannot be made
  /// (offline, server busy) opens the form; the save will tell.
  Future<void> openReset(String token);

  /// Ends the first-run setup (verify email, PIN) and opens the app.
  void finishSetup();

  /// Whether this device has a PIN; without one a locked app asks for the
  /// account's own sign-in.
  bool get hasPin;

  /// Signed in on a phone without a PIN: the app offers to set one.
  bool get pinOffer;
  void answerPinOffer();

  /// Unlocks a phone without a PIN: [password] for a password account, the
  /// Apple or Google sheet otherwise.
  Future<void> reauthenticate({String? password, String reason});

  /// `apple`, `google` or null (password).
  Future<String?> signInProvider();

  /// Re-reads whether Face ID / fingerprint can unlock; Settings changes it.
  Future<void> refreshBiometric();

  /// Name kept on this device for the lock screen greeting; null if unknown.
  String? get name;
  Future<void> rememberName(String? name);
  bool get loading;
  bool get ready;
  bool get biometricAvailable;
  bool get biometricPrompt;
  AuthFailure? get failure;
  bool get succeeded;
  bool get newSessionAlert;
  List<AuthSession> get sessions;
  Future<void> initialize();
  Future<void> setupPin(
    String pin,
    String confirmation,
    bool biometric,
    String reason,
  );
  Future<void> unlockPin(String pin);
  Future<void> unlockBiometric(String reason);
  Future<void> loadSessions();
  Future<void> deliverSessionNotification(
    String title,
    String body, {
    String timeZone = 'Asia/Ho_Chi_Minh',
  });
  Future<void> openSessionAlert();
  Future<void> revoke(AuthSession? session);
  Future<void> logout();
  Future<void> forgetDevice();

  /// Deletes the account after the server re-checks [password] (SEC-P6-002).
  Future<void> deleteAccount({String? password});
  void lock();
  void sessionExpired();
  void clearMessage();

  /// Signed out because the session reached its end date: the sync queue may
  /// wait for the same account to sign in again. False for every other way out.
  bool get keepsSyncQueue;

  /// Email of the signed-in account (as typed at sign-in); null when unknown.
  Future<String?> accountEmail();
}

class DefaultAuthViewModel extends AuthViewModel {
  DefaultAuthViewModel(
    this._useCases, {
    this.settings,
    this.alerts,
    this.analytics,
    this.notifications,
    bool Function()? appleSignIn,
    bool Function()? googleSignIn,
  }) : _appleSignIn = appleSignIn ?? (() => false),
       _googleSignIn = googleSignIn ?? (() => false);
  final AuthUseCases _useCases;
  final bool Function() _appleSignIn;
  final bool Function() _googleSignIn;
  final SettingsUseCases? settings;
  final SessionAlertNotifier? alerts;
  final AnalyticsService? analytics;
  final NotificationUseCases? notifications;
  @override
  AuthStep step = AuthStep.login;
  @override
  final registerDraft = RegisterDraft();
  @override
  String email = '';
  @override
  AuthNotice? notice;
  @override
  bool hasPin = false;
  @override
  bool pinOffer = false;
  @override
  String? name;
  String _resetToken = '';

  @override
  bool get appleSignInAvailable => _appleSignIn();

  @override
  bool get googleSignInAvailable => _googleSignIn();

  @override
  bool emailVerifiedAtSignUp = false;

  @override
  Future<void> signInWithApple({required bool signUp}) =>
      _socialSignIn(() => _useCases.signInWithApple(termsAccepted: signUp));

  @override
  Future<void> signInWithGoogle({required bool signUp}) =>
      _socialSignIn(() => _useCases.signInWithGoogle(termsAccepted: signUp));

  Future<void> _socialSignIn(
    Future<Either<AuthFailure, bool>> Function() attempt,
  ) async {
    await _run(attempt, (created) {
      succeeded = true;
      emailVerifiedAtSignUp = created;
      stage = created ? AuthStage.setup : AuthStage.unlocked;
      hasPin = false;
      pinOffer = !created;
    });
    switch (failure?.code) {
      // Closing the provider's sheet is not an error.
      case AuthError.cancelled:
        failure = null;
        notifyListeners();
      // Same sheet again from Tạo tài khoản makes the account; the
      // failure stays as the note there.
      case AuthError.termsRequired:
        step = AuthStep.signUp;
        notifyListeners();
      default:
        if (succeeded) await _afterSignIn();
    }
  }

  @override
  Future<void> login(String value, String password) async {
    email = value.trim().toLowerCase();
    await _signIn(password);
    if (succeeded) await _afterSignIn();
  }

  Future<void> _afterSignIn() async {
    await refreshBiometric();
    await _noticeSessions();
  }

  @override
  Future<void> reauthenticate({String? password, String reason = ''}) async {
    await _run(
      () => _useCases.reauthenticate(password: password, reason: reason),
      (online) {
        succeeded = true;
        stage = AuthStage.unlocked;
        // Setting a PIN needs the server.
        pinOffer = online;
      },
    );
    if (failure?.code == AuthError.cancelled) {
      failure = null;
      notifyListeners();
    }
    if (succeeded) await _afterSignIn();
  }

  @override
  Future<String?> signInProvider() async =>
      (await _useCases.signInProvider()).fold((_) => null, (value) => value);

  @override
  Future<void> refreshBiometric() async {
    final available = (await _useCases.biometricAvailable()).getOrElse(
      () => false,
    );
    if (available == biometricAvailable) return;
    biometricAvailable = available;
    notifyListeners();
  }

  /// Signs in with [email]; a new account lands in [AuthStage.setup].
  Future<void> _signIn(String password, {bool firstRun = false}) => _run(
    () => _useCases.submit(AuthAction.login, {
      'email': email,
      'password': password,
    }),
    (_) {
      succeeded = true;
      stage = firstRun ? AuthStage.setup : AuthStage.unlocked;
      hasPin = false;
      pinOffer = !firstRun;
      emailVerifiedAtSignUp = false;
    },
  );

  @override
  Future<void> register(
    String value,
    String password,
    String confirmation, {
    required bool termsAccepted,
  }) async {
    if (loading) return;
    if (password != confirmation) {
      _fail(const AuthFailure(AuthError.passwordMismatch));
      return;
    }
    email = value.trim().toLowerCase();
    await _run(
      () => _useCases.submit(AuthAction.register, {
        'email': email,
        'password': password,
        'termsAccepted': '$termsAccepted',
      }),
      (_) {},
    );
    // A timeout or dropped connection (the API waking up) says nothing about
    // whether the server went on to make the account; a second try then meets
    // "email taken" for the account this very form made. Either way, try the
    // sign-in with what was typed: if it works, carry on; if not, keep the
    // original error (network, or "this email already has an account").
    final lost = failure;
    final code = lost?.code;
    if (code == AuthError.network || code == AuthError.emailTaken) {
      await _signIn(password, firstRun: true);
      if (!succeeded) {
        failure = lost;
        notifyListeners();
      }
    } else if (failure == null) {
      await _signIn(password, firstRun: true);
    }
    if (succeeded) registerDraft.clear();
  }

  @override
  Future<void> requestReset(String value) async {
    email = value.trim().toLowerCase();
    await _run(
      () => _useCases.submit(AuthAction.requestReset, {'email': email}),
      (_) => notice = AuthNotice.resetSent,
    );
  }

  @override
  void startReset(String token) {
    _resetToken = token;
    step = AuthStep.reset;
    clearMessage();
  }

  @override
  Future<void> openReset(String token) async {
    if (loading) return;
    final epoch = _epoch;
    loading = true;
    notifyListeners();
    final result = await _useCases.submit(AuthAction.checkReset, {
      'token': token,
    });
    loading = false;
    // Locked, signed out or replaced meanwhile: the link is moot.
    if (epoch != _epoch || stage != AuthStage.signedOut) {
      notifyListeners();
      return;
    }
    final error = result.fold<AuthFailure?>((e) => e, (_) => null);
    if (error != null &&
        (error.code == AuthError.invalidToken ||
            error.code == AuthError.invalidInput)) {
      _resetToken = '';
      step = AuthStep.resetExpired;
      clearMessage();
      return;
    }
    startReset(token);
  }

  @override
  Future<void> resetPassword(
    String token,
    String password,
    String confirmation,
  ) async {
    if (loading) return;
    if (password != confirmation) {
      _fail(const AuthFailure(AuthError.passwordMismatch));
      return;
    }
    await _run(
      () => _useCases.submit(AuthAction.resetPassword, {
        'token': token.isEmpty ? _resetToken : token,
        'password': password,
      }),
      (_) {
        stage = AuthStage.signedOut;
        step = AuthStep.login;
        notice = AuthNotice.passwordChanged;
      },
    );
  }

  void _fail(AuthFailure error) {
    failure = error;
    succeeded = false;
    notifyListeners();
  }

  @override
  Future<void> resendVerification() => _run(
    () => _useCases.submit(AuthAction.requestVerification, {'email': email}),
    (_) => notice = AuthNotice.verificationSent,
  );

  @override
  void draftEmail(String value) => email = value.trim().toLowerCase();

  @override
  void goTo(AuthStep next) {
    if (loading) return;
    step = next;
    clearMessage();
  }

  @override
  Future<void> rememberName(String? value) async {
    final trimmed = value?.trim();
    name = trimmed == null || trimmed.isEmpty ? null : trimmed;
    // Best effort: without it the lock screen greets without a name.
    await _useCases.rememberName(name);
  }

  @override
  Future<void> leaveWelcome(AuthStep next) async {
    step = next;
    notifyListeners();
    final cases = settings;
    if (cases == null) return;
    final loaded = await cases.load();
    final prefs = loaded.fold<AppPreferences?>((_) => null, (value) => value);
    // Best effort: if saving fails Welcome simply shows once more.
    if (prefs != null && !prefs.welcomeSeen) {
      await cases.save(prefs.copyWith(welcomeSeen: true));
    }
  }

  @override
  void finishSetup() {
    if (stage != AuthStage.setup) return;
    stage = AuthStage.unlocked;
    notifyListeners();
    // A new account is asked by the first-run checklist instead.
    _resetChecklist().then((_) => _noticeSessions());
  }

  /// The checklist is kept on the phone: a new account must not inherit what
  /// the previous one skipped or hid.
  Future<void> _resetChecklist() async {
    final cases = settings;
    if (cases == null) return;
    final prefs = (await cases.load()).fold((_) => null, (value) => value);
    if (prefs == null) return;
    if (!prefs.pinStepSkipped &&
        !prefs.checklistHidden &&
        prefs.checklistSkipped.isEmpty) {
      return;
    }
    await cases.save(
      prefs.copyWith(
        pinStepSkipped: false,
        checklistHidden: false,
        checklistSkipped: const {},
      ),
    );
  }

  @override
  void answerPinOffer() {
    pinOffer = false;
    notifyListeners();
  }

  void _resetFlow() {
    keepsSyncQueue = false;
    step = AuthStep.login;
    registerDraft.clear();
    email = '';
    notice = null;
    newSessionAlert = false;
    _delivered = false;
    hasPin = false;
    pinOffer = false;
    name = null;
    _resetToken = '';
    emailVerifiedAtSignUp = false;
  }

  @override
  AuthStage stage = AuthStage.signedOut;
  @override
  bool keepsSyncQueue = false;
  @override
  Future<String?> accountEmail() async =>
      (await _useCases.accountEmail()).fold((_) => null, (email) => email);
  @override
  bool loading = false;
  @override
  bool ready = false;
  @override
  bool biometricAvailable = false;
  @override
  bool biometricPrompt = false;
  @override
  AuthFailure? failure;
  @override
  bool succeeded = false;
  @override
  bool newSessionAlert = false;
  bool _delivered = false;
  @override
  List<AuthSession> sessions = [];
  int _epoch = 0;

  Future<void> _run<T>(
    Future<Either<AuthFailure, T>> Function() operation,
    void Function(T) success,
  ) async {
    if (loading) return;
    loading = true;
    failure = null;
    succeeded = false;
    notice = null;
    final epoch = _epoch;
    notifyListeners();
    final result = await operation();
    if (epoch != _epoch && stage == AuthStage.signedOut) {
      loading = false;
      notifyListeners();
      return;
    }
    result.fold(
      (error) {
        failure = error;
        if (error.code == AuthError.expired) {
          stage = AuthStage.signedOut;
          _resetFlow();
          sessions = [];
          keepsSyncQueue = _useCases.sessionEndedNaturally;
        }
      },
      (value) {
        success(value);
        if (epoch != _epoch && stage == AuthStage.unlocked) {
          stage = AuthStage.locked;
        }
      },
    );
    loading = false;
    notifyListeners();
  }

  @override
  Future<void> initialize() async {
    if (ready || loading) return;
    await _run(_useCases.restore, (value) => stage = value);
    if (stage != AuthStage.signedOut) {
      hasPin = (await _useCases.pinSet()).getOrElse(() => false);
      name = (await _useCases.savedName()).getOrElse(() => null);
    } else if (settings != null) {
      final prefs = await settings!.load();
      final seen = prefs.fold((_) => true, (value) => value.welcomeSeen);
      if (!seen) step = AuthStep.welcome;
    }
    final available = await _useCases.biometricAvailable();
    biometricAvailable = available.getOrElse(() => false);
    ready = true;
    notifyListeners();
  }

  @override
  Future<void> setupPin(
    String pin,
    String confirmation,
    bool biometric,
    String reason,
  ) async {
    biometricPrompt = biometric;
    await _run(() => _useCases.setupPin(pin, confirmation, biometric, reason), (
      _,
    ) {
      stage = AuthStage.unlocked;
      hasPin = true;
      pinOffer = false;
      biometricAvailable = biometric;
    });
    biometricPrompt = false;
    await _noticeSessions();
  }

  @override
  Future<void> unlockPin(String pin) async {
    await _run(
      () => _useCases.unlockPin(pin),
      (_) => stage = AuthStage.unlocked,
    );
    await _noticeSessions();
  }

  @override
  Future<void> unlockBiometric(String reason) async {
    biometricPrompt = true;
    await _run(
      () => _useCases.unlockBiometric(reason),
      (_) => stage = AuthStage.unlocked,
    );
    biometricPrompt = false;
    await _noticeSessions();
  }

  Future<void> _noticeSessions() async {
    final cases = settings;
    if (cases == null || stage != AuthStage.unlocked) return;
    final loaded = await cases.load();
    final enabled = loaded.fold<bool?>(
      (_) => null,
      (value) => value.sessionAlertsEnabled,
    );
    if (enabled == null || stage != AuthStage.unlocked) return;
    final result = await _useCases.observeSessions();
    if (stage == AuthStage.signedOut) return;
    result.fold((_) {}, (notice) {
      if (enabled && notice.alert) {
        newSessionAlert = true;
        _delivered = false;
      }
    });
    notifyListeners();
  }

  @override
  Future<void> deliverSessionNotification(
    String title,
    String body, {
    String timeZone = 'Asia/Ho_Chi_Minh',
  }) async {
    if (_delivered || !newSessionAlert) return;
    final cases = settings;
    final notifier = alerts;
    if (cases == null || notifier == null) return;
    _delivered = true;
    final loaded = await cases.load();
    final prefs = loaded.fold<AppPreferences?>((_) => null, (value) => value);
    if (prefs == null || !prefs.sessionAlertsEnabled || !newSessionAlert) {
      return;
    }
    final quiet = await notifications?.suppressLocalAlerts(timeZone) ?? false;
    if (quiet) return;
    var access = await notifier.access();
    var current = prefs;
    var grantedNow = false;
    if (access != NotificationAccess.granted && !current.notificationPrompted) {
      access = await notifier.requestAccess();
      grantedNow = access == NotificationAccess.granted;
      final saved = await cases.save(
        current.copyWith(notificationPrompted: true),
      );
      saved.fold((_) {}, (value) => current = value);
    }
    if (access == NotificationAccess.granted) {
      await notifier.show(title: title, body: body);
    }
    if (grantedNow && !current.notificationsOptInTracked) {
      analytics?.track(AnalyticsEvent.notificationsOptIn);
      await cases.save(current.copyWith(notificationsOptInTracked: true));
    }
  }

  @override
  Future<void> openSessionAlert() async {
    newSessionAlert = false;
    notifyListeners();
    if (stage == AuthStage.unlocked) await loadSessions();
  }

  @override
  Future<void> loadSessions() => _run(_useCases.sessions, (value) {
    if (stage == AuthStage.unlocked) sessions = value;
  });
  @override
  Future<void> revoke(AuthSession? session) async {
    await _run(() => _useCases.revoke(session?.id), (_) {
      if (session == null || session.current) {
        stage = AuthStage.signedOut;
        _resetFlow();
        sessions = [];
      } else {
        sessions = sessions.where((s) => s.id != session.id).toList();
      }
    });
  }

  @override
  Future<void> logout() => _run(_useCases.logout, (_) {
    stage = AuthStage.signedOut;
    _resetFlow();
    sessions = [];
  });
  @override
  Future<void> forgetDevice() => _run(_useCases.forgetDevice, (_) {
    stage = AuthStage.signedOut;
    _resetFlow();
    sessions = [];
  });
  @override
  Future<void> deleteAccount({String? password}) async {
    await _run(() => _useCases.deleteAccount(password: password), (_) {
      stage = AuthStage.signedOut;
      _resetFlow();
      sessions = [];
      notice = AuthNotice.accountDeleted;
    });
  }

  @override
  void sessionExpired() {
    _epoch++;
    stage = AuthStage.signedOut;
    sessions = [];
    _resetFlow();
    keepsSyncQueue = _useCases.sessionEndedNaturally;
    failure = const AuthFailure(AuthError.expired);
    succeeded = false;
    notifyListeners();
  }

  @override
  void lock() {
    _epoch++;
    sessions = [];
    if (stage == AuthStage.unlocked) stage = AuthStage.locked;
    clearMessage();
  }

  @override
  void clearMessage() {
    failure = null;
    succeeded = false;
    notice = null;
    notifyListeners();
  }
}
