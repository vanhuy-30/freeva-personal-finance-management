import 'dart:io';

import 'package:google_sign_in/google_sign_in.dart';

import '../domain/auth_repository.dart';

/// Google OAuth client IDs of the Freeva project. Public identifiers (they
/// ship inside every app), not secrets. The server accepts tokens whose
/// audience is the web client ([googleWebClientId]).
const googleWebClientId =
    '178364413934-cqarsrjdf0l57d12lmn8rqdspi8r4q44.apps.googleusercontent.com';
const googleIosClientId =
    '178364413934-6i3k8b3fdlg36bmuqgm7a7tbo0h4lrhn.apps.googleusercontent.com';

/// What Google's account sheet hands back.
class GoogleCredential {
  const GoogleCredential({required this.idToken, this.serverAuthCode});

  /// Carries the server's nonce; proves who signed in.
  final String idToken;

  /// One-time code the server trades for a refresh token, so deleting the
  /// account can revoke what the person granted. Null when Google gave none;
  /// signing in works without it.
  final String? serverAuthCode;
}

/// The Google account sheet, behind an interface so tests never reach the
/// platform.
abstract class GoogleIdentity {
  /// Shows Google's account sheet and returns its credential, whose ID token
  /// carries [nonce]. Throws [AuthFailure] with [AuthError.cancelled] when the
  /// person closes the sheet, [AuthError.unavailable] when Google refuses.
  Future<GoogleCredential> credential(String nonce);
}

class PlatformGoogleIdentity implements GoogleIdentity {
  const PlatformGoogleIdentity();

  @override
  Future<GoogleCredential> credential(String nonce) async {
    try {
      // The server's nonce changes on every attempt and the plugin takes it
      // only here, so this runs each time. On iOS and Android `initialize`
      // just stores its arguments and configures the SDK; it opens no stream.
      await GoogleSignIn.instance.initialize(
        clientId: Platform.isIOS ? googleIosClientId : null,
        serverClientId: googleWebClientId,
        nonce: nonce,
      );
      final account = await GoogleSignIn.instance.authenticate();
      final token = account.authentication.idToken;
      if (token == null || token.isEmpty) {
        throw const AuthFailure(AuthError.unavailable);
      }
      final code = await _serverAuthCode(account);
      // The app keeps its own session; nothing stays signed in to Google.
      await GoogleSignIn.instance.signOut();
      return GoogleCredential(idToken: token, serverAuthCode: code);
    } on GoogleSignInException catch (error) {
      throw AuthFailure(switch (error.code) {
        GoogleSignInExceptionCode.canceled ||
        GoogleSignInExceptionCode.interrupted => AuthError.cancelled,
        _ => AuthError.unavailable,
      });
    }
  }

  /// Best effort: the person is already signed in, so a refusal here (or a
  /// closed consent sheet on Android) only loses the revoke at deletion.
  Future<String?> _serverAuthCode(GoogleSignInAccount account) async {
    try {
      final authorization = await account.authorizationClient.authorizeServer(
        const ['email'],
      );
      final code = authorization?.serverAuthCode;
      return code == null || code.isEmpty ? null : code;
    } on Object {
      return null;
    }
  }
}
