import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/di/injection.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/core/widgets/freeva_switch.dart';
import 'package:mobile/features/consent/domain/consent_state.dart';
import 'package:mobile/features/consent/presentation/pages/consent_page.dart';
import 'package:mobile/features/consent/presentation/pages/paused_page.dart';
import 'package:mobile/features/consent/presentation/pages/privacy_page.dart';
import 'package:mobile/features/consent/presentation/viewmodels/consent_view_model.dart';
import 'package:mobile/features/consent/presentation/widgets/consent_gate.dart';

import '../../core/widgets/widget_test_app.dart' show loadTestFonts;
import 'consent_fakes.dart';

Future<StubConsentViewModel> pump(
  WidgetTester t,
  Widget home,
  StubConsentViewModel model, {
  Size size = const Size(390, 844),
}) async {
  t.view.physicalSize = size;
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  getIt.registerSingleton<ConsentViewModel>(model);
  await t.pumpWidget(
    MaterialApp(
      theme: AppTheme.light,
      locale: const Locale('vi'),
      localizationsDelegates: S.localizationsDelegates,
      supportedLocales: S.supportedLocales,
      home: home,
    ),
  );
  await t.pump(const Duration(milliseconds: 400));
  return model;
}

void main() {
  setUpAll(loadTestFonts);
  tearDown(() => getIt.reset());

  group('Dữ liệu cá nhân của bạn', () {
    testWidgets('says what is used and starts with both switches off', (
      t,
    ) async {
      final model = await pump(
        t,
        const ConsentPage(),
        StubConsentViewModel(ConsentStage.required),
      );
      expect(find.text('Dữ liệu cá nhân của bạn'), findsOneWidget);
      expect(find.text('Những dữ liệu được sử dụng'), findsOneWidget);
      expect(find.text('Dữ liệu tài chính'), findsOneWidget);
      expect(find.text('Cần thiết'), findsOneWidget);
      expect(find.textContaining('Để ghi thu chi, tính số dư'), findsOneWidget);
      expect(find.textContaining('Nghị định 356/2025/NĐ-CP'), findsOneWidget);
      expect(
        find.text('Bạn có thể rút lại ở Cá nhân → Quyền riêng tư'),
        findsOneWidget,
      );
      expect(
        t
            .widgetList<FreevaSwitch>(find.byType(FreevaSwitch))
            .map((w) => w.value),
        [false, false],
      );
      expect(model.calls, isEmpty);
    });

    testWidgets('agreeing sends the choices made', (t) async {
      final model = await pump(
        t,
        const ConsentPage(),
        StubConsentViewModel(ConsentStage.required),
      );
      await t.tap(find.byType(FreevaSwitch).first);
      await t.pump();
      await t.tap(find.text('Đồng ý và tiếp tục'));
      await t.pump();
      expect(model.calls, ['agree:true:false']);
    });

    testWidgets('"Không đồng ý" explains and offers sign out or delete', (
      t,
    ) async {
      await pump(
        t,
        const ConsentPage(),
        StubConsentViewModel(ConsentStage.required),
      );
      await t.tap(find.text('Không đồng ý'));
      await t.pumpAndSettle();
      expect(find.text('Chưa đồng ý?'), findsOneWidget);
      expect(
        find.text('Freeva cần dữ liệu tài chính của bạn để dùng được.'),
        findsOneWidget,
      );
      expect(find.text('Xem lại'), findsOneWidget);
      expect(find.text('Đăng xuất'), findsOneWidget);
      expect(find.text('Xóa tài khoản'), findsOneWidget);
      await t.tap(find.text('Xem lại'));
      await t.pumpAndSettle();
      expect(find.text('Chưa đồng ý?'), findsNothing);
    });
  });

  group('Quyền riêng tư', () {
    StubConsentViewModel active() => StubConsentViewModel(
      ConsentStage.active,
      stateOf(ConsentStatus.active, autoSuggest: true),
    );

    testWidgets('shows the date, the switches and the red actions last', (
      t,
    ) async {
      await pump(t, const PrivacyPage(), active());
      expect(find.text('Quyền riêng tư'), findsOneWidget);
      expect(find.text('Đã đồng ý 16/12/2026'), findsOneWidget);
      expect(find.text('Đã bật từ 16/12/2026'), findsOneWidget);
      expect(find.text('Đang tắt'), findsOneWidget);
      final stop = find.text('Ngừng cho phép xử lý dữ liệu');
      final delete = find.text('Xóa tài khoản');
      expect(stop, findsOneWidget);
      expect(delete, findsOneWidget);
      expect(
        t.getTopLeft(stop).dy,
        lessThan(t.getTopLeft(delete).dy),
        reason: 'stop sits above delete, both at the bottom',
      );
      expect(find.textContaining('lúc nào cũng được'), findsNothing);
    });

    testWidgets('a switch saves at once', (t) async {
      final model = await pump(t, const PrivacyPage(), active());
      await t.tap(find.byType(FreevaSwitch).last);
      await t.pump();
      expect(model.calls, contains('diagnostics:true'));
    });

    testWidgets('stopping asks first and keeps the account', (t) async {
      final model = await pump(t, const PrivacyPage(), active());
      await t.tap(find.text('Ngừng cho phép xử lý dữ liệu'));
      await t.pumpAndSettle();
      expect(find.text('Ngừng cho phép xử lý dữ liệu?'), findsOneWidget);
      expect(
        find.textContaining('bạn có thể cho phép lại vào lúc khác'),
        findsOneWidget,
      );
      expect(find.text('Xuất dữ liệu trước'), findsOneWidget);
      await t.tap(find.text('Huỷ'));
      await t.pumpAndSettle();
      expect(model.calls.where((c) => c == 'withdraw'), isEmpty);
    });
  });

  group('Freeva đang tạm dừng', () {
    testWidgets('offers allow again, export, sign out and delete', (t) async {
      var allowed = 0;
      await pump(
        t,
        PausedPage(onAllowAgain: () => allowed++),
        StubConsentViewModel(ConsentStage.paused),
      );
      expect(find.text('Freeva đang tạm dừng'), findsOneWidget);
      expect(find.text('Xuất dữ liệu'), findsOneWidget);
      expect(find.text('Đăng xuất'), findsOneWidget);
      expect(find.text('Xóa tài khoản'), findsOneWidget);
      await t.tap(find.text('Cho phép lại'));
      expect(allowed, 1);
    });
  });

  group('the gate', () {
    Future<void> gate(WidgetTester t, ConsentStage stage) => pump(
      t,
      const ConsentGate(child: Text('APP')),
      StubConsentViewModel(stage, stateOf(ConsentStatus.active)),
    );

    testWidgets('shows the app only once agreed', (t) async {
      await gate(t, ConsentStage.active);
      expect(find.text('APP'), findsOneWidget);
    });

    testWidgets('asks first when not agreed', (t) async {
      await gate(t, ConsentStage.required);
      expect(find.text('APP'), findsNothing);
      expect(find.text('Đồng ý và tiếp tục'), findsOneWidget);
    });

    testWidgets('pauses over everything and can go back to consent', (t) async {
      await gate(t, ConsentStage.paused);
      expect(find.text('APP'), findsNothing);
      expect(find.text('Freeva đang tạm dừng'), findsOneWidget);
      await t.tap(find.text('Cho phép lại'));
      await t.pump();
      expect(find.text('Đồng ý và tiếp tục'), findsOneWidget);
    });

    testWidgets('offers a retry when it cannot tell', (t) async {
      await gate(t, ConsentStage.failed);
      expect(find.text('Thử lại'), findsOneWidget);
    });
  });
}
