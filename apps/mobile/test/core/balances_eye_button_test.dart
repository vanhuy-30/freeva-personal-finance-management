import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/di/injection.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/features/settings/presentation/viewmodels/settings_view_model.dart';
import 'package:mobile/features/settings/presentation/widgets/balances_eye_button.dart';

class _Settings extends ChangeNotifier implements SettingsViewModel {
  @override
  bool balancesHidden = false;

  @override
  Future<void> setBalancesHidden(bool value) async {
    balancesHidden = value;
    notifyListeners();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late _Settings settings;

  setUp(() {
    settings = _Settings();
    getIt.registerSingleton<SettingsViewModel>(settings);
  });
  tearDown(() => getIt.reset());

  Future<void> pump(WidgetTester tester) => tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      locale: const Locale('vi'),
      localizationsDelegates: S.localizationsDelegates,
      supportedLocales: S.supportedLocales,
      home: const Scaffold(
        body: SizedBox(
          width: 200,
          child: AmountWithEye(
            child: Text('1.234.567.890.000', softWrap: false),
          ),
        ),
      ),
    ),
  );

  testWidgets('the eye flips the setting and says what it will do', (
    tester,
  ) async {
    await pump(tester);
    final s = S.of(tester.element(find.byType(AmountWithEye)));
    await tester.tap(find.bySemanticsLabel(s.balanceHide));
    await tester.pump();
    expect(settings.balancesHidden, isTrue);
    await tester.tap(find.bySemanticsLabel(s.balanceShow));
    await tester.pump();
    expect(settings.balancesHidden, isFalse);
  });

  testWidgets('a long figure shrinks to leave room for the eye', (
    tester,
  ) async {
    await pump(tester);
    final figure = tester.getRect(find.text('1.234.567.890.000'));
    final eye = tester.getRect(find.byType(BalancesEyeButton));
    expect(figure.right, lessThanOrEqualTo(eye.left));
    expect(tester.takeException(), isNull);
  });
}
