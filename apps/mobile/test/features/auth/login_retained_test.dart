import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/di/injection.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/features/auth/data/auth_repository_impl.dart';
import 'package:mobile/features/auth/domain/auth_use_cases.dart';
import 'package:mobile/features/auth/presentation/pages/login_page.dart';
import 'package:mobile/features/auth/presentation/viewmodels/auth_view_model.dart';
import 'package:mobile/features/sync/presentation/viewmodels/sync_view_model.dart';

import '../../support/server_config_fixture.dart';
import '../sync/sync_fakes.dart';
import 'fakes.dart';

void main() {
  late DefaultAuthViewModel model;
  late FixedSync sync;

  setUp(() async {
    await getIt.reset();
    registerTestServerConfig();
    sync = FixedSync(const []);
    getIt.registerSingleton<SyncViewModel>(sync);
    model = DefaultAuthViewModel(
      DefaultAuthUseCases(
        AuthRepositoryImpl(
          FakeApi(),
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
    home: LoginPage(model: model),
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
}
