import 'package:dartz/dartz.dart';

import '../../auth/domain/auth_repository.dart';
import 'consent_state.dart';

/// What the person agreed to (MOB-P6-010, `GET/PUT /v1/consents`).
abstract class ConsentRepository {
  Future<Either<AuthFailure, ConsentState>> load();

  /// Agrees to core processing and sets both switches, in one step. Also how
  /// a paused account is allowed again.
  Future<Either<AuthFailure, ConsentState>> agree({
    required bool autoSuggest,
    required bool diagnostics,
  });

  Future<Either<AuthFailure, ConsentState>> setChoice(
    ConsentPurpose purpose,
    bool granted,
  );

  /// "Ngừng cho phép xử lý dữ liệu": pauses the account, keeps the data.
  Future<Either<AuthFailure, ConsentState>> withdraw();
}
