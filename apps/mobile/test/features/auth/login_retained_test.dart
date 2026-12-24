import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/di/injection.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/core/widgets/freeva_banner.dart';
import 'package:mobile/core/widgets/freeva_button.dart';
import 'package:mobile/features/auth/data/auth_repository_impl.dart';
import 'package:mobile/features/auth/domain/auth_repository.dart';
import 'package:mobile/features/auth/domain/auth_use_cases.dart';
import 'package:mobile/features/auth/presentation/pages/forgot_page.dart';
import 'package:mobile/features/auth/presentation/pages/login_page.dart';
import 'package:mobile/features/auth/presentation/viewmodels/auth_view_model.dart';
import 'package:mobile/features/sync/presentation/viewmodels/sync_view_model.dart';

import '../../support/server_config_fixture.dart';
import '../sync/sync_fakes.dart';
import 'fakes.dart';

void main() {
  late FakeApi api;
  late DefaultAuthViewModel model;
  late FixedSync sync;

  setUp(() async {
    await getIt.reset();
    registerTestServerConfig();
    sync = FixedSync(const []);
    getIt.registerSingleton<SyncViewModel>(sync);
    api = FakeApi();
    model = DefaultAuthViewModel(
      DefaultAuthUseCases(
        AuthRepositoryImpl(
          api,
          MemoryVault(),
          FakeBiometrics(),
          testServerConfigModel(),
        ),
        testServerConfigModel(),
      ),
    );
  });

  tearDown(() async {
    model.dispose();
    await getIt.reset();
    registerTestServerConfig();
  });

  Widget app() => MaterialApp(
    theme: AppTheme.light,
    locale: const Locale('vi'),
    localizationsDelegates: S.localizationsDelegates,
    supportedLocales: S.supportedLocales,
    home: ListenableBuilder(
      listenable: model,
      builder: (_, _) => switch (model.step) {
        AuthStep.forgot => ForgotPage(model: model),
        _ => LoginPage(model: model),
      },
    ),
  );

  testWidgets('sign-in tells how many changes wait after a session ran out', (
    t,
  ) async {
    sync.retained = 2;
    await t.pumpWidget(app());
    expect(
      find.text('Còn 2 thay đổi chưa gửi. Đăng nhập lại để gửi.'),
      findsOneWidget,
    );
  });

  testWidgets('sign-in has no note when nothing waits', (t) async {
    await t.pumpWidget(app());
    expect(find.textContaining('chưa gửi'), findsNothing);
  });

  testWidgets(
    'a wrong email keeps the password and the error goes once fixed',
    (t) async {
      api.failure = const AuthFailure(AuthError.credentials);
      await t.pumpWidget(app());
      await t.enterText(find.byType(TextField).at(0), 'mihn@example.test');
      await t.enterText(find.byType(TextField).at(1), 'typed-pass-1');
      await t.tap(find.widgetWithText(FreevaButton, 'Đăng nhập'));
      await t.pumpAndSettle();
      expect(find.byType(FreevaBanner), findsOneWidget);
      expect(
        t.widget<TextField>(find.byType(TextField).at(1)).controller?.text,
        'typed-pass-1',
      );

      await t.enterText(find.byType(TextField).at(0), 'minh@example.test');
      await t.pump();
      expect(find.byType(FreevaBanner), findsNothing);
    },
  );

  testWidgets('forgot password: the error goes once the email is edited', (
    t,
  ) async {
    model.goTo(AuthStep.forgot);
    api.failure = const AuthFailure(AuthError.network);
    await t.pumpWidget(app());
    await t.enterText(find.byType(TextField), 'minh@example.test');
    await t.testTextInput.receiveAction(TextInputAction.go);
    await t.pumpAndSettle();
    expect(find.byType(FreevaBanner), findsOneWidget);
    await t.enterText(find.byType(TextField), 'minh2@example.test');
    await t.pump();
    expect(find.byType(FreevaBanner), findsNothing);
  });
}
