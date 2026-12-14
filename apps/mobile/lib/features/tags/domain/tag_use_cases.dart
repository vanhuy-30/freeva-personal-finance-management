import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';

import '../../auth/domain/auth_repository.dart';
import 'tag.dart';
import 'tag_repository.dart';
import '../../server_config/domain/app_limits.dart';

abstract class TagUseCases {
  Future<Either<AuthFailure, List<Tag>>> list();
  Future<Either<AuthFailure, Tag>> create({
    required String clientId,
    required String name,
  });
  Future<Either<AuthFailure, Tag>> rename(Tag tag, String name);
  Future<Either<AuthFailure, Unit>> delete(Tag tag);

  /// Fires after a tag was added, renamed or deleted, so screens that keep
  /// their own copy (the transaction composer and filters) reload.
  Stream<void> get changes;
}

@LazySingleton(as: TagUseCases)
class DefaultTagUseCases implements TagUseCases {
  DefaultTagUseCases(this._repository, this._limits);

  /// Server limits (MOB-P5-001).
  final AppLimitsSource _limits;
  final TagRepository _repository;
  final _changes = StreamController<void>.broadcast();

  @override
  Stream<void> get changes => _changes.stream;

  Future<Either<AuthFailure, T>> _announce<T>(
    Future<Either<AuthFailure, T>> result,
  ) async {
    final done = await result;
    if (done.isRight() && !_changes.isClosed) _changes.add(null);
    return done;
  }

  @override
  Future<Either<AuthFailure, List<Tag>>> list() => _repository.list();

  @override
  Future<Either<AuthFailure, Tag>> create({
    required String clientId,
    required String name,
  }) {
    final trimmed = name.trim();
    if (trimmed.isEmpty ||
        trimmed.length > _limits.requireLimits.tagNameMaxLength) {
      return Future.value(left(const AuthFailure(AuthError.invalidInput)));
    }
    return _announce(_repository.create(clientId: clientId, name: trimmed));
  }

  @override
  Future<Either<AuthFailure, Tag>> rename(Tag tag, String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty ||
        trimmed.length > _limits.requireLimits.tagNameMaxLength) {
      return Future.value(left(const AuthFailure(AuthError.invalidInput)));
    }
    return _announce(_repository.rename(tag, trimmed));
  }

  @override
  Future<Either<AuthFailure, Unit>> delete(Tag tag) =>
      _announce(_repository.delete(tag));
}
