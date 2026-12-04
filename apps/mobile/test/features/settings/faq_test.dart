import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/l10n/generated/app_localizations.dart';
import 'package:mobile/features/auth/data/auth_api.dart';
import 'package:mobile/features/auth/domain/auth_repository.dart';
import 'package:mobile/features/settings/data/faq_repository_impl.dart';
import 'package:mobile/features/settings/data/faq_vault.dart';
import 'package:mobile/features/settings/domain/faq.dart';
import 'package:mobile/features/settings/presentation/pages/faq_page.dart';

class _MemoryFaqVault implements FaqVault {
  final values = <String, String>{};

  @override
  Future<String?> read(String locale) async => values[locale];

  @override
  Future<void> write(String locale, String value) async =>
      values[locale] = value;
}

class _Api implements AuthApi {
  Map<String, dynamic>? response;
  final paths = <String>[];

  @override
  Future<Map<String, dynamic>> request(
    String method,
    String path, {
    Map<String, dynamic>? body,
    String? token,
    Map<String, String>? headers,
  }) async {
    paths.add('$method $path');
    final value = response;
    if (value == null) throw const AuthFailure(AuthError.network);
    return value;
  }

  @override
  Future<String> requestText(
    String method,
    String path, {
    String? token,
    Map<String, dynamic>? body,
  }) => throw UnimplementedError();

  @override
  Future<List<int>> requestBytes(String method, String path, {String? token}) =>
      throw UnimplementedError();
}

class _Repository implements FaqRepository {
  List<FaqEntry>? cached;
  final fresh = Completer<List<FaqEntry>?>();

  @override
  Future<List<FaqEntry>?> readCached(String locale) async => cached;

  @override
  Future<List<FaqEntry>?> fetch(String locale) => fresh.future;
}

Widget _app(Widget child) => MaterialApp(
  locale: const Locale('vi'),
  supportedLocales: S.supportedLocales,
  localizationsDelegates: S.localizationsDelegates,
  home: child,
);

void main() {
  group('FaqRepositoryImpl', () {
    test('fetches the app list for the language and saves it', () async {
      final api = _Api()
        ..response = {
          'items': [
            {'id': 'a', 'question': 'Q1', 'answer': 'A1'},
            {'id': 'b', 'question': 7, 'answer': 'bad'},
          ],
        };
      final vault = _MemoryFaqVault();
      final repository = FaqRepositoryImpl(api, vault);

      final items = await repository.fetch('en');

      expect(api.paths, ['GET faq?placement=app&locale=en']);
      expect(items?.map((item) => item.question), ['Q1']);
      final saved = await repository.readCached('en');
      expect(saved?.single.answer, 'A1');
      expect(await repository.readCached('vi'), isNull);
    });

    test('offline or broken data keeps the saved copy', () async {
      final api = _Api();
      final vault = _MemoryFaqVault()
        ..values['vi'] = jsonEncode({
          'items': [
            {'question': 'Cũ', 'answer': 'Đáp'},
          ],
        });
      final repository = FaqRepositoryImpl(api, vault);

      expect(await repository.fetch('vi'), isNull);
      api.response = {'items': 'nope'};
      expect(await repository.fetch('vi'), isNull);
      expect((await repository.readCached('vi'))?.single.question, 'Cũ');

      vault.values['vi'] = '{broken';
      expect(await repository.readCached('vi'), isNull);
    });
  });

  group('FaqPage', () {
    testWidgets('built-in questions without a repository', (tester) async {
      await tester.pumpWidget(_app(const FaqPage()));
      await tester.pumpAndSettle();
      expect(find.text('Ghi một khoản chi thế nào?'), findsOneWidget);
      expect(find.byType(Divider), findsNWidgets(5));
    });

    testWidgets('saved copy first, then the fresh list', (tester) async {
      final repository = _Repository()
        ..cached = const [FaqEntry('Câu đã lưu', 'Đáp đã lưu')];
      await tester.pumpWidget(_app(FaqPage(repository: repository)));
      await tester.pump();
      expect(find.text('Câu đã lưu'), findsOneWidget);
      expect(find.text('Đáp đã lưu'), findsOneWidget);

      repository.fresh.complete(const [
        FaqEntry('Câu mới', 'Đáp mới'),
        FaqEntry('Câu thứ hai', 'Đáp hai'),
      ]);
      await tester.pumpAndSettle();
      expect(find.text('Câu đã lưu'), findsNothing);
      expect(find.text('Câu mới'), findsOneWidget);
      expect(find.text('Câu thứ hai'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'hai');
      await tester.pump();
      expect(find.text('Câu mới'), findsNothing);
      expect(find.text('Câu thứ hai'), findsOneWidget);
    });

    testWidgets('never fetched and offline: built-in questions', (
      tester,
    ) async {
      final repository = _Repository();
      await tester.pumpWidget(_app(FaqPage(repository: repository)));
      await tester.pump();
      expect(find.text('Ghi một khoản chi thế nào?'), findsOneWidget);
      repository.fresh.complete(null);
      await tester.pumpAndSettle();
      expect(find.text('Ghi một khoản chi thế nào?'), findsOneWidget);
      expect(find.byType(Divider), findsNWidgets(5));
    });
  });
}
