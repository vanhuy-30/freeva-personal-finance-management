import 'package:sign_in_with_apple/sign_in_with_apple.dart';

import '../domain/auth_repository.dart';

/// What Apple's sheet hands back.
class AppleCredential {
  const AppleCredential({required this.idToken, this.authorizationCode});

  /// Carries the server's nonce; proves who signed in.
  final String idToken;

  /// One-time code the server trades for a refresh token, so deleting the
  /// account can revoke it (MOB-P6-007).
  final String? authorizationCode;
}

/// The Sign in with Apple sheet (MOB-P6-006), behind an interface so tests
/// never reach the platform.
abstract class AppleIdentity {
  /// Shows Apple's sheet and returns its credential, whose ID token carries
  /// [nonce]. Throws [AuthFailure] with [AuthError.cancelled] when the person
  /// closes the sheet, [AuthError.unavailable] when Apple refuses.
  Future<AppleCredential> credential(String nonce);
}

class PlatformAppleIdentity implements AppleIdentity {
  const PlatformAppleIdentity();

  @override
  Future<AppleCredential> credential(String nonce) async {
    try {
      final credential = await SignInWithApple.getAppleIDCredential(
        // The server needs a verified email only the first time; the name
        // is never asked (the app asks it itself on Cá nhân).
        scopes: const [AppleIDAuthorizationScopes.email],
        nonce: nonce,
      );
      final token = credential.identityToken;
      if (token == null || token.isEmpty) {
        throw const AuthFailure(AuthError.unavailable);
      }
      final code = credential.authorizationCode;
      return AppleCredential(
        idToken: token,
        authorizationCode: code.isEmpty ? null : code,
      );
    } on SignInWithAppleAuthorizationException catch (error) {
      throw AuthFailure(
        error.code == AuthorizationErrorCode.canceled
            ? AuthError.cancelled
            : AuthError.unavailable,
      );
    } on SignInWithAppleException {
      throw const AuthFailure(AuthError.unavailable);
    }
  }
}
