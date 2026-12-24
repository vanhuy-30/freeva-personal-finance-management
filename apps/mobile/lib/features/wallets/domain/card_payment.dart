enum CardPaymentKind { period, minimum, all }

class CardPaymentChoice {
  const CardPaymentChoice(this.kind, this.amount);

  final CardPaymentKind kind;
  final BigInt amount;
}

/// Amounts offered when paying a card that owes [debt]: this period's bill,
/// the minimum, then everything. Unknown, zero and repeated ones are left
/// out, and none is above the debt.
List<CardPaymentChoice> cardPaymentChoices({
  required BigInt debt,
  BigInt? period,
  BigInt? minimum,
}) {
  if (debt <= BigInt.zero) return const [];
  bool useful(BigInt? value) =>
      value != null && value > BigInt.zero && value < debt;
  return [
    if (useful(period)) CardPaymentChoice(CardPaymentKind.period, period!),
    if (useful(minimum) && minimum != period)
      CardPaymentChoice(CardPaymentKind.minimum, minimum!),
    CardPaymentChoice(CardPaymentKind.all, debt),
  ];
}
