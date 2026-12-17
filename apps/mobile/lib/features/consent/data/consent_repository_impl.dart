import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../auth/data/authorized_api.dart';
import '../../auth/domain/auth_repository.dart';
import '../domain/consent_repository.dart';
import '../domain/consent_state.dart';

@LazySingleton(as: ConsentRepository)
class ConsentRepositoryImpl implements ConsentRepository {
  ConsentRepositoryImpl(this._api);
  final AuthorizedApi _api;

  Future<Either<AuthFailure, ConsentState>> _call(
    String method,
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final result = await _api.request(method, path, body: body);
    return result.fold(left, (json) {
      try {
        return right(_state(json));
      } catch (_) {
        return left(const AuthFailure(AuthError.unavailable));
      }
    });
  }

  ConsentChoice _choice(Object? json) {
    final map = json as Map<String, dynamic>;
    final at = map['at'] as String?;
    return ConsentChoice(
      granted: map['granted'] as bool,
      at: at == null ? null : DateTime.parse(at).toLocal(),
    );
  }

  ConsentState _state(Map<String, dynamic> json) {
    final purposes = json['purposes'] as Map<String, dynamic>;
    return ConsentState(
      version: json['version'] as String,
      status: ConsentStatus.values.byName(json['status'] as String),
      core: _choice(purposes['core']),
      autoSuggest: _choice(purposes['autoSuggest']),
      diagnostics: _choice(purposes['diagnostics']),
    );
  }

  @override
  Future<Either<AuthFailure, ConsentState>> load() => _call('GET', 'consents');

  @override
  Future<Either<AuthFailure, ConsentState>> agree({
    required bool autoSuggest,
    required bool diagnostics,
  }) => _call(
    'PUT',
    'consents',
    body: {
      'version': consentVersion,
      'autoSuggest': autoSuggest,
      'diagnostics': diagnostics,
    },
  );

  @override
  Future<Either<AuthFailure, ConsentState>> setChoice(
    ConsentPurpose purpose,
    bool granted,
  ) => _call('PUT', 'consents/${purpose.wire}', body: {'granted': granted});

  @override
  Future<Either<AuthFailure, ConsentState>> withdraw() =>
      _call('PUT', 'consents/core', body: {'granted': false});
}
