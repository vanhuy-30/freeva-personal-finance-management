import 'dart:convert';

import '../../../../core/config/app_config.dart';
import '../../../../core/logging/app_logger.dart';
import '../../../../core/logging/log_scrub.dart';
import '../../../../core/network/create_http_client.dart';

import 'package:http/http.dart' as http;
import 'package:injectable/injectable.dart';

import '../domain/auth_repository.dart';

abstract class AuthApi {
  Future<Map<String, dynamic>> request(
    String method,
    String path, {
    Map<String, dynamic>? body,
    String? token,
    Map<String, String>? headers,
  });

  /// Same as [request] but returns the 2xx body exactly as received.
  Future<String> requestText(
    String method,
    String path, {
    String? token,
    Map<String, dynamic>? body,
  });

  /// Same as [requestText] but the raw bytes, so a UTF-8 BOM survives.
  Future<List<int>> requestBytes(String method, String path, {String? token});
}

@LazySingleton(as: AuthApi)
class HttpAuthApi implements AuthApi {
  HttpAuthApi(AppConfig config, AppLogger logger)
    : this.withClient(createHttpClient(config), config.apiBaseUrl, logger);

  HttpAuthApi.withClient(this._client, this._baseUrl, [this._logger]);

  final http.Client _client;
  final String _baseUrl;
  final AppLogger? _logger;

  @override
  Future<Map<String, dynamic>> request(
    String method,
    String path, {
    Map<String, dynamic>? body,
    String? token,
    Map<String, String>? headers,
  }) async {
    final text = (await _send(
      method,
      path,
      body: body,
      token: token,
      headers: headers,
    )).body;
    return text.isEmpty ? {} : jsonDecode(text) as Map<String, dynamic>;
  }

  @override
  Future<String> requestText(
    String method,
    String path, {
    String? token,
    Map<String, dynamic>? body,
  }) async => (await _send(method, path, token: token, body: body)).body;

  @override
  Future<List<int>> requestBytes(
    String method,
    String path, {
    String? token,
  }) async => (await _send(method, path, token: token)).bodyBytes;

  Future<http.Response> _send(
    String method,
    String path, {
    Map<String, dynamic>? body,
    String? token,
    Map<String, String>? headers,
  }) async {
    final base = Uri.tryParse(_baseUrl);
    if (base == null ||
        base.scheme != 'https' ||
        base.host.isEmpty ||
        base.userInfo.isNotEmpty ||
        base.hasQuery ||
        base.hasFragment) {
      throw const AuthFailure(AuthError.unavailable);
    }
    final started = DateTime.now();
    _logger?.http(
      '→ $method $path body=${summarizePayload(body)}'
      '${token != null ? ' auth=Bearer' : ''}',
    );
    try {
      final request = http.Request(method, base.resolve('/api/v1/$path'))
        ..followRedirects = false
        ..headers['Content-Type'] = 'application/json';
      if (token != null) request.headers['Authorization'] = 'Bearer $token';
      if (headers != null) request.headers.addAll(headers);
      if (body != null) request.body = jsonEncode(body);
      final response = await _client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(const Duration(seconds: 45));
      final ms = DateTime.now().difference(started).inMilliseconds;
      if (response.statusCode >= 200 && response.statusCode < 300) {
        _logger?.http('← $method $path ${response.statusCode} ${ms}ms');
        return response;
      }
      _logger?.http('← $method $path ${response.statusCode} ${ms}ms');
      throw AuthFailure(
        switch (response.statusCode) {
          401 => token == null ? AuthError.credentials : AuthError.expired,
          // SEC-P6-002: the server wants a fresh sign-in before export/delete.
          403
              when token != null &&
                  _errorCode(response.body) == 'REAUTH_REQUIRED' =>
            AuthError.expired,
          // MOB-P6-010: processing was paused (consent withdrawn); not a wrong password.
          403
              when token != null &&
                  _errorCode(response.body) == 'CONSENT_WITHDRAWN' =>
            AuthError.unavailable,
          // Signed in but refused: the current password was wrong.
          403 when token != null => AuthError.credentials,
          // WA-P7-E01: right password, but staff locked the account.
          403 when _errorCode(response.body) == 'ACCOUNT_LOCKED' =>
            AuthError.accountLocked,
          429 => AuthError.rateLimited,
          400 =>
            _errorCode(response.body) == 'CATEGORY_KIND_MISMATCH'
                ? AuthError.categoryKind
                : AuthError.invalidToken,
          409 => switch (_errorCode(response.body)) {
            'OAUTH_EMAIL_IN_USE' => AuthError.emailInUse,
            'EMAIL_TAKEN' => AuthError.emailTaken,
            'OAUTH_TERMS_REQUIRED' => AuthError.termsRequired,
            'REFUND_EXISTS' => AuthError.refundExists,
            'REFUND_EXCEEDS_ORIGINAL' => AuthError.refundExceeds,
            _ => AuthError.conflict,
          },
          422 => switch (_errorCode(response.body)) {
            'INVESTMENT_OVERSELL' => AuthError.investmentOversell,
            'INVESTMENT_UNSUPPORTED' => AuthError.investmentUnsupported,
            _ => AuthError.unavailable,
          },
          _ => AuthError.unavailable,
        },
        retryAfter: int.tryParse(response.headers['retry-after'] ?? ''),
        serverCode: _errorCode(response.body),
      );
    } on AuthFailure {
      rethrow;
    } catch (error, stackTrace) {
      final ms = DateTime.now().difference(started).inMilliseconds;
      _logger?.error('http $method $path failed ${ms}ms', error, stackTrace);
      throw const AuthFailure(AuthError.network);
    }
  }
}

/// The API's `error.code`, or null when the body is not the usual envelope.
String? _errorCode(String body) {
  try {
    final error = (jsonDecode(body) as Map<String, dynamic>)['error'];
    return error is Map<String, dynamic> ? error['code'] as String? : null;
  } catch (_) {
    return null;
  }
}
