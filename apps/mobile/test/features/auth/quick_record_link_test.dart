import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/auth/domain/deep_link_service.dart';
import 'package:mobile/features/auth/domain/quick_record_link.dart';

import '../settings/fakes.dart';
import 'deep_link_service_test.dart' show FakeLinkSource;

void main() {
  group('QuickRecordLinkParser', () {
    QuickRecordLink? parse(String uri) =>
        QuickRecordLinkParser.parse(Uri.parse(uri));

    test('opens expense by default and by name', () {
      expect(parse('freeva://record'), QuickRecordLink.expense);
      expect(parse('freeva://record?type=expense'), QuickRecordLink.expense);
    });

    test('opens income', () {
      expect(parse('freeva://record?type=income'), QuickRecordLink.income);
      expect(parse('FREEVA://Record?type=INCOME'), QuickRecordLink.income);
    });

    test('ignores unknown parameters but rejects unknown types', () {
      expect(parse('freeva://record?amount=5&x=1'), QuickRecordLink.expense);
      expect(parse('freeva://record?type=transfer'), isNull);
      expect(parse('freeva://record?type='), isNull);
    });

    test('ignores other hosts, paths and schemes', () {
      expect(parse('freeva://reset-password?token=abc'), isNull);
      expect(parse('freeva://record/extra'), isNull);
      expect(parse('https://freeva.io.vn/record'), isNull);
      expect(parse('other://record'), isNull);
    });

    test('uri and location round-trip', () {
      for (final link in QuickRecordLink.values) {
        expect(QuickRecordLinkParser.parse(link.uri), link);
      }
      expect(QuickRecordLink.expense.location, '/record');
      expect(QuickRecordLink.income.location, '/record?type=income');
    });
  });

  group('DeepLinkService record shortcut', () {
    late FakeLinkSource source;
    late DeepLinkService service;
    var now = DateTime(2026, 12, 17, 9);
    setUp(() {
      source = FakeLinkSource();
      now = DateTime(2026, 12, 17, 9);
      service = DeepLinkService(source, RecordingLogger())..clock = () => now;
    });
    tearDown(() async {
      service.dispose();
      await source.controller.close();
    });

    test('keeps a launch link until consumed, apart from auth links', () async {
      source.initial = Uri.parse('freeva://record?type=income');
      await service.start();
      expect(service.pendingRecord, QuickRecordLink.income);
      expect(service.pending, isNull);
      expect(service.consumeRecord(QuickRecordLink.expense), isFalse);
      expect(service.consumeRecord(QuickRecordLink.income), isTrue);
      expect(service.pendingRecord, isNull);
    });

    test('the launch link echoed on the stream counts once', () async {
      source.initial = Uri.parse('freeva://record');
      await service.start();
      service.consumeRecord(QuickRecordLink.expense);
      source.controller.add(Uri.parse('freeva://record'));
      await pumpEventQueue();
      expect(service.pendingRecord, isNull);
    });

    test('a real second tap later opens again', () async {
      await service.start();
      source.controller.add(Uri.parse('freeva://record'));
      await pumpEventQueue();
      service.consumeRecord(QuickRecordLink.expense);
      now = now.add(const Duration(seconds: 5));
      source.controller.add(Uri.parse('freeva://record'));
      await pumpEventQueue();
      expect(service.pendingRecord, QuickRecordLink.expense);
    });

    test('a different tap is never an echo', () async {
      await service.start();
      service.openRecord(QuickRecordLink.expense);
      service.consumeRecord(QuickRecordLink.expense);
      service.openRecord(QuickRecordLink.income);
      expect(service.pendingRecord, QuickRecordLink.income);
    });
  });
}
