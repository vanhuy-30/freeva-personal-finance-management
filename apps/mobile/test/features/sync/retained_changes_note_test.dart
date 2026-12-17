import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/features/sync/presentation/widgets/retained_changes_note.dart';

import 'sync_fakes.dart';

void main() {
  Widget app(FixedSync sync, {Locale locale = const Locale('vi')}) =>
      MaterialApp(
        locale: locale,
        localizationsDelegates: S.localizationsDelegates,
        supportedLocales: S.supportedLocales,
        home: Scaffold(body: RetainedChangesNote(sync: sync)),
      );

  testWidgets('says how many changes wait for the next sign-in', (t) async {
    final sync = FixedSync(const [])..retained = 3;
    await t.pumpWidget(app(sync));
    expect(
      find.text('Còn 3 thay đổi chưa gửi. Đăng nhập lại để gửi.'),
      findsOneWidget,
    );
    sync.retained = 1;
    sync.notifyListeners();
    await t.pump();
    expect(
      find.text('Còn 1 thay đổi chưa gửi. Đăng nhập lại để gửi.'),
      findsOneWidget,
    );
  });

  testWidgets('English uses the singular for one change', (t) async {
    final sync = FixedSync(const [])..retained = 1;
    await t.pumpWidget(app(sync, locale: const Locale('en')));
    expect(
      find.text("1 change hasn't been sent. Sign in again to send it."),
      findsOneWidget,
    );
  });

  testWidgets('nothing is shown when nothing waits', (t) async {
    await t.pumpWidget(app(FixedSync(const [])));
    expect(find.byType(RetainedChangesNote), findsOneWidget);
    expect(find.textContaining('chưa gửi'), findsNothing);
  });
}
