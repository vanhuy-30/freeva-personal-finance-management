import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/home/domain/first_run_checklist.dart';

import 'fixtures.dart';

void main() {
  FirstRunChecklist of({
    bool wallets = true,
    bool rows = true,
    int pending = 0,
    bool hasPin = true,
    bool pinSkipped = false,
    bool hidden = false,
  }) => FirstRunChecklist.of(
    overview(wallets: wallets ? null : [], rows: rows ? null : []),
    pending: pending,
    hasPin: hasPin,
    pinSkipped: pinSkipped,
    hidden: hidden,
  );

  test('a set-up account with a PIN shows nothing', () {
    expect(of().visible, isFalse);
  });

  test('nothing yet: three steps, a PIN already set counts as done', () {
    final none = of(wallets: false, rows: false, hasPin: false);
    expect(none.visible, isTrue);
    expect((none.done, none.total), (0, 3));
    final withPin = of(wallets: false, rows: false);
    expect((withPin.done, withPin.total), (1, 3));
    expect(withPin.pinDone, isTrue);
  });

  test('a queued expense counts as the first expense', () {
    final list = of(rows: false, pending: 1);
    expect(list.expenseDone, isTrue);
    expect(list.visible, isFalse);
  });

  test('without a PIN the card stays until the PIN step is done', () {
    expect(of(hasPin: false).visible, isTrue);
    expect((of(hasPin: false).done), 2);
  });

  test('only the PIN left: full Overview with the card', () {
    final list = of(hasPin: false);
    expect(list.visible, isTrue);
    expect(list.firstRunLayout, isFalse);
    expect(of(rows: false, hasPin: false).firstRunLayout, isTrue);
  });

  test('"Để sau" on the PIN step counts it as done', () {
    final skipped = of(hasPin: false, pinSkipped: true);
    expect(skipped.pinDone, isTrue);
    expect(skipped.visible, isFalse);
    expect(of(wallets: false, hasPin: false, pinSkipped: true).done, 2);
  });

  test('✕ hides the card for good, whatever is left', () {
    expect(
      of(wallets: false, rows: false, hasPin: false, hidden: true).visible,
      isFalse,
    );
  });
}
