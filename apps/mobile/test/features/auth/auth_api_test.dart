import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mobile/features/auth/data/auth_api.dart';
import 'package:mobile/features/auth/domain/auth_repository.dart';

void main() {
  test(
    'HTTPS contract path, bearer and body with redirects disabled',
    () async {
      final api = HttpAuthApi.withClient(
        MockClient((request) async {
          expect(
            request.url.toString(),
            'https://api.example.com/api/v1/auth/login',
          );
          expect(request.followRedirects, false);
          expect(request.headers['Authorization'], 'Bearer secret');
          expect(request.body, '{"password":" secret "}');
          return http.Response('{}', 200);
        }),
        'https://api.example.com',
      );
      await api.request(
        'POST',
        'auth/login',
        body: {'password': ' secret '},
        token: 'secret',
      );
    },
  );
  test(
    'rejects insecure or missing endpoint without sending credentials',
    () async {
      var calls = 0;
      final client = MockClient((_) async {
        calls++;
        return http.Response('{}', 200);
      });
      for (final base in [
        '',
        'http://api.example.com',
        'https://user:pass@api.example.com',
      ]) {
        await expectLater(
          HttpAuthApi.withClient(client, base).request('POST', 'auth/login'),
          throwsA(isA<AuthFailure>()),
        );
      }
      expect(calls, 0);
    },
  );
  test('maps Retry-After and never surfaces raw server payloads', () async {
    final api = HttpAuthApi.withClient(
      MockClient(
        (_) async => http.Response(
          'sensitive response',
          429,
          headers: {'retry-after': '42'},
        ),
      ),
      'https://api.example.com',
    );
    await expectLater(
      api.request('POST', 'auth/login'),
      throwsA(
        isA<AuthFailure>()
            .having((e) => e.code, 'code', AuthError.rateLimited)
            .having((e) => e.retryAfter, 'seconds', 42),
      ),
    );
  });
  test(
    'authenticated 401 maps to expired; login 401 to invalid credentials',
    () async {
      final api = HttpAuthApi.withClient(
        MockClient((_) async => http.Response('', 401)),
        'https://api.example.com',
      );
      await expectLater(
        api.request('GET', 'sessions', token: 'secret'),
        throwsA(
          isA<AuthFailure>().having((e) => e.code, 'code', AuthError.expired),
        ),
      );
      await expectLater(
        api.request('POST', 'auth/login'),
        throwsA(
          isA<AuthFailure>().having(
            (e) => e.code,
            'code',
            AuthError.credentials,
          ),
        ),
      );
    },
  );
  test(
    'SEC-P6-002: 403 REAUTH_REQUIRED signs out, other 403 is a wrong password',
    () async {
      Future<AuthError?> codeFor(String body) async {
        final api = HttpAuthApi.withClient(
          MockClient((_) async => http.Response(body, 403)),
          'https://api.example.com',
        );
        try {
          await api.requestText('POST', 'account/export', token: 'secret');
          return null;
        } on AuthFailure catch (failure) {
          return failure.code;
        }
      }

      expect(
        await codeFor('{"error":{"code":"REAUTH_REQUIRED"}}'),
        AuthError.expired,
      );
      expect(
        await codeFor('{"error":{"code":"INVALID_CREDENTIALS"}}'),
        AuthError.credentials,
      );
    },
  );

  test(
    'WA-P7-E01: 403 ACCOUNT_LOCKED on sign-in is a locked account',
    () async {
      final api = HttpAuthApi.withClient(
        MockClient(
          (_) async =>
              http.Response('{"error":{"code":"ACCOUNT_LOCKED"}}', 403),
        ),
        'https://api.example.com',
      );
      await expectLater(
        api.request('POST', 'auth/login'),
        throwsA(
          isA<AuthFailure>().having(
            (e) => e.code,
            'code',
            AuthError.accountLocked,
          ),
        ),
      );
    },
  );

  test('SEC-P6-002: requestText sends the JSON body', () async {
    late http.Request sent;
    final api = HttpAuthApi.withClient(
      MockClient((request) async {
        sent = request;
        return http.Response('{}', 200);
      }),
      'https://api.example.com',
    );
    await api.requestText(
      'POST',
      'account/export',
      token: 'secret',
      body: {'password': 'mk-bi-mat-7'},
    );
    expect(sent.method, 'POST');
    expect(sent.url.path, '/api/v1/account/export');
    expect(sent.body, '{"password":"mk-bi-mat-7"}');
  });

  test('keeps the server error code next to the mapped error', () async {
    Future<AuthFailure> failureFor(int status, String body) async {
      final api = HttpAuthApi.withClient(
        MockClient((_) async => http.Response(body, status)),
        'https://api.example.com',
      );
      try {
        await api.request('POST', 'sync', token: 'secret');
      } on AuthFailure catch (failure) {
        return failure;
      }
      throw StateError('expected a failure');
    }

    final mismatch = await failureFor(
      409,
      '{"error":{"code":"SYNC_SCHEMA_MISMATCH","message":"x"}}',
    );
    expect(mismatch.code, AuthError.conflict);
    expect(mismatch.serverCode, 'SYNC_SCHEMA_MISMATCH');
    // MOB-P6-006: the two Apple sign-in refusals.
    expect(
      (await failureFor(409, '{"error":{"code":"OAUTH_EMAIL_IN_USE"}}')).code,
      AuthError.emailInUse,
    );
    expect(
      (await failureFor(409, '{"error":{"code":"OAUTH_TERMS_REQUIRED"}}')).code,
      AuthError.termsRequired,
    );
    final other = await failureFor(409, '{"error":{"code":"SOMETHING_ELSE"}}');
    expect(other.code, AuthError.conflict);
    expect(other.serverCode, 'SOMETHING_ELSE');
    // No code at all (HTML from a proxy, empty body, bad JSON): none kept.
    for (final body in ['', '<html>conflict</html>', '[]', '{"error":"x"}']) {
      expect((await failureFor(409, body)).serverCode, isNull, reason: body);
    }
  });
}
