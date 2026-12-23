import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/di/injection.dart';
import 'package:mobile/core/widgets/error_retry.dart';
import 'package:mobile/features/auth/data/auth_repository_impl.dart';
import 'package:mobile/features/auth/domain/auth_repository.dart';
import 'package:mobile/features/auth/domain/auth_use_cases.dart';
import 'package:mobile/features/auth/presentation/viewmodels/auth_view_model.dart';
import 'package:mobile/features/transactions/presentation/pages/record_transaction_page.dart';
import 'package:mobile/features/transactions/presentation/widgets/transaction_editor.dart';

import '../../support/server_config_fixture.dart';
import '../auth/fakes.dart';
import 'c1_stub.dart';

/// Nothing loaded yet: the first load fails with [error], the next one works.
class _FailsOnce extends StubTransactionViewModel {
  _FailsOnce(this.error) {
    composerReady = false;
  }

  final AuthError error;
  var loads = 0;

  @override
  Future<void> load() async {
    loads++;
    if (loads == 1) {
      failure = AuthFailure(error);
    } else {
      failure = null;
      composerReady = true;
    }
    notifyListeners();
  }
}

class _NoWallet extends StubTransactionViewModel {
  @override
  String? preferredAccountId() => null;
}

void main() {
  tearDown(() => getIt.reset());

  /// The form sits behind its own AuthGate.
  void signIn() {
    final auth =
        DefaultAuthViewModel(
            DefaultAuthUseCases(
              AuthRepositoryImpl(
                FakeApi(),
                MemoryVault(),
                FakeBiometrics(),
                testServerConfigModel(),
              ),
              testServerConfigModel(),
            ),
          )
          ..stage = AuthStage.unlocked
          ..ready = true;
    getIt.registerSingleton<AuthViewModel>(auth);
    addTearDown(auth.dispose);
  }

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  for (final (error, title) in const [
    (AuthError.network, 'Không có mạng'),
    (AuthError.unavailable, 'Chưa tải được giao dịch'),
  ]) {
    testWidgets('a failed load (${error.name}) offers a retry, not a wallet', (
      tester,
    ) async {
      final model = _FailsOnce(error);
      final page = await c1App(const RecordTransactionPage(), model: model);
      signIn();
      await tester.pumpWidget(page);
      await settle(tester);
      expect(find.text('Tạo ví'), findsNothing);
      expect(find.text(title), findsOneWidget);
      // The card hugs its text instead of filling the page.
      expect(tester.getSize(find.byType(ErrorRetry)).height, lessThan(120));
      await tester.tap(find.text('Thử lại'));
      await settle(tester);
      expect(model.loads, 2);
      expect(find.byType(TransactionEditor), findsOneWidget);
    });
  }

  testWidgets('loaded without a wallet still asks to create one', (
    tester,
  ) async {
    await tester.pumpWidget(
      await c1App(const RecordTransactionPage(), model: _NoWallet()),
    );
    await settle(tester);
    expect(find.text('Tạo ví'), findsOneWidget);
    expect(find.text('Thử lại'), findsNothing);
    expect(find.byType(TransactionEditor), findsNothing);
  });
}
