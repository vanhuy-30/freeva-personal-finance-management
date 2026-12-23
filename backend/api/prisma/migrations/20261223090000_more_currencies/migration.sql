-- BE-P6-007: onboarding offers 22 currencies, in this order.
INSERT INTO "Currency" ("code", "minorDigits", "name", "symbol", "sortOrder") VALUES
  ('VND', 0, 'Vietnamese dong', '₫', 1),
  ('USD', 2, 'US dollar', '$', 2),
  ('EUR', 2, 'Euro', '€', 3),
  ('JPY', 0, 'Japanese yen', '¥', 4),
  ('GBP', 2, 'British pound', '£', 5),
  ('CNY', 2, 'Chinese yuan', 'CN¥', 6),
  ('CHF', 2, 'Swiss franc', 'Fr', 7),
  ('AUD', 2, 'Australian dollar', 'A$', 8),
  ('CAD', 2, 'Canadian dollar', 'C$', 9),
  ('HKD', 2, 'Hong Kong dollar', 'HK$', 10),
  ('SGD', 2, 'Singapore dollar', 'S$', 11),
  ('INR', 2, 'Indian rupee', '₹', 12),
  ('KRW', 0, 'South Korean won', '₩', 13),
  ('SEK', 2, 'Swedish krona', 'kr', 14),
  ('MXN', 2, 'Mexican peso', '$', 15),
  ('NZD', 2, 'New Zealand dollar', 'NZ$', 16),
  ('NOK', 2, 'Norwegian krone', 'kr', 17),
  ('TWD', 2, 'Taiwan dollar', 'NT$', 18),
  ('BRL', 2, 'Brazilian real', 'R$', 19),
  ('ZAR', 2, 'South African rand', 'R', 20),
  ('PLN', 2, 'Polish zloty', 'zł', 21),
  ('THB', 2, 'Thai baht', '฿', 22)
ON CONFLICT ("code") DO UPDATE SET
  "symbol" = COALESCE("Currency"."symbol", EXCLUDED."symbol"),
  "sortOrder" = EXCLUDED."sortOrder";
