# Onboarding currency step (MOB-P6-005 / BE-P6-003) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Onboarding asks for the account currency before the income question; income bands, the saving amount and later income/budget features use that currency, with band thresholds configured per currency.

**Architecture:** Backend seeds eight currencies (with a display order), adds a currency column to declared income, accepts `currencyCode` on `PATCH /profile/onboarding`, and gets one `money_minor_list` config key per currency. The app reads the bands for the chosen currency, adds a currency step (A3 · 2) shared with the Cá nhân currency sheet, and only uses declared income where its currency matches.

**Tech Stack:** NestJS + Prisma (Postgres), Jest; Flutter (Dart), flutter_test goldens (macOS); Next.js web-admin (label only).

**Spec:** [docs/superpowers/specs/2026-12-11-onboarding-currency-design.md](../specs/2026-12-11-onboarding-currency-design.md). Canvas boards: `docs/brand/canvas/ObCurrency.dc.html`, `ObIncome`, `ObSaving`, `ObSavingOther`, `MeMoney`.

## Global Constraints

- Currencies (code · minorDigits · symbol · sortOrder): VND 0 ₫ 1 · USD 2 $ 2 · EUR 2 € 3 · JPY 0 ¥ 4 · KRW 0 ₩ 5 · CNY 2 CN¥ 6 · SGD 2 S$ 7 · THB 2 ฿ 8. `NEW_USER_CURRENCY_CODE` stays `'VND'`.
- Band defaults in major units: VND 5.000.000/10.000.000/20.000.000/40.000.000 · USD 1.000/2.500/5.000/10.000 · EUR same as USD · JPY 200.000/300.000/500.000/800.000 · KRW 2.000.000/3.000.000/5.000.000/8.000.000 · CNY 5.000/10.000/20.000/40.000 · SGD 3.000/5.000/8.000/12.000 · THB 15.000/30.000/50.000/100.000. Stored as minor-unit strings (USD 1.000 → `'100000'`).
- Config keys: `onboarding.incomeBands` + code with only the first letter upper case (`onboarding.incomeBandsUsd`). Each `money_minor_list`, `minItems: 1`, `maxItems: 8`. Web admin label: `Khoảng thu nhập (USD)`.
- Copy (vi): step title "Thiết lập loại tiền tệ mặc định cho bạn"; sub "Số dư, ngân sách và mục tiêu sẽ hiện theo tiền tệ này. Bạn có thể đổi lại trong Cá nhân." Progress is 1/4…4/4.
- Band labels: VND whole millions keep "Dưới 5 triệu" / "5 – 10 triệu" / "Trên 40 triệu". Anything else is the full amount and the symbol once at the end: "Dưới 1.000 $", "1.000 – 2.500 $", "Trên 10.000 $". No decimals when the minor part is zero.
- UI colours only from `packages/design-tokens` (AGENTS.md). No new dependencies.
- No migration may touch prod-named config files. Commit only when the owner asks.

## Review Focus

1. Going back from Thu nhập to Tiền tệ and picking another currency: the picked band and the typed saving amount are cleared (they were in the old currency).
2. The currency save and the income save are fire-and-forget and may arrive in either order: the income save carries `currencyCode` too, so the stored income currency always equals what the person saw.
3. A currency with no band key (old config, or a currency added later): question 3 is skipped, and the Cá nhân income row opens no empty sheet.
4. Existing accounts that already declared income: the migration fills `declaredIncomeCurrencyCode` from `defaultCurrencyCode`; after a later currency change, Cá nhân shows the band in its own currency and the budget suggestion / goal "% thu nhập" are hidden.
5. Integration tests that seed USD with `create` or assert a currency list now meet the seeded rows (USD already exists with symbol `$`); FX-rate refresh now covers eight currencies.

---

### Task 1: Migration — currencies, display order, income currency column

**Files:**
- Create: `backend/api/prisma/migrations/20261211090000_onboarding_currency/migration.sql`
- Modify: `backend/api/prisma/schema.prisma` (`Currency`, `User`)
- Modify: `backend/api/src/modules/profile/infrastructure/prisma-profile.repository.ts` (`currencies()` order)
- Test: `backend/api/test/auth.integration-spec.ts`

**Interfaces:**
- Produces: `Currency.sortOrder Int @default(100)`; `User.declaredIncomeCurrencyCode String? @db.Char(3)` (FK → `Currency.code`, relation name `"UserDeclaredIncomeCurrency"`); `/profile/options` currencies ordered by `sortOrder`, then `code`.

- [ ] **Step 1: Write the failing test** in `auth.integration-spec.ts`:

```ts
it('BE-P6-003 seeds eight currencies in display order', async () => {
  const user = await verified('currency-options@example.test');
  const res = await request('profile/options', undefined, user.accessToken, 'GET');
  expect(res.body.currencies.map((c: { code: string }) => c.code))
    .toEqual(['VND', 'USD', 'EUR', 'JPY', 'KRW', 'CNY', 'SGD', 'THB']);
  expect(res.body.currencies.find((c: { code: string }) => c.code === 'CNY')).toMatchObject({ minorDigits: 2, symbol: 'CN¥', isDefault: false });
});
```

Also add a DB-level case: a user with `declaredIncomeMinMinor` set and `declaredIncomeCurrencyCode` null is rejected by the check constraint, and the reverse (currency set, band null) too.

- [ ] **Step 2: Run it.** `pnpm --filter @freeva/api test:integration -- -t "BE-P6-003"` → FAIL (only VND seeded).
- [ ] **Step 3: Write the migration.** `ALTER TABLE "Currency" ADD COLUMN "sortOrder" INTEGER NOT NULL DEFAULT 100`; `INSERT … ON CONFLICT ("code") DO UPDATE SET "symbol" = COALESCE("Currency"."symbol", EXCLUDED."symbol"), "sortOrder" = EXCLUDED."sortOrder"` for the eight rows (English `name`s: Vietnamese dong, US dollar, Euro, Japanese yen, South Korean won, Chinese yuan, Singapore dollar, Thai baht). Add `"declaredIncomeCurrencyCode" CHAR(3)` with FK `ON DELETE RESTRICT`. Backfill `= "defaultCurrencyCode"` where `"declaredIncomeMinMinor" IS NOT NULL`. Add CHECK `("declaredIncomeMinMinor" IS NULL) = ("declaredIncomeCurrencyCode" IS NULL)`. Mirror in `schema.prisma`, then `orderBy: [{ sortOrder: 'asc' }, { code: 'asc' }]` in `currencies()`.
- [ ] **Step 4: Run it.** Same command → PASS. Then `pnpm --filter @freeva/api test:integration` → whole suite green; fix any test that `create`s a seeded code without `upsert`.
- [ ] **Step 5: Commit** `feat(BE-P6-003): seed onboarding currencies and income currency column`.

### Task 2: Config keys per currency + web admin labels

**Files:**
- Modify: `backend/api/src/modules/app-config/domain/app-config-registry.ts:81-85`
- Modify: `apps/web-admin/src/app/(admin)/config/app_config_format.ts:244`
- Test: `backend/api/src/modules/app-config/app-config.spec.ts`, `backend/api/test/app-config.integration-spec.ts:105`

**Interfaces:**
- Produces: config keys `onboarding.incomeBands{Vnd,Usd,Eur,Jpy,Krw,Cny,Sgd,Thb}`, defaults from Global Constraints, each with its own `currencyCode`.

- [ ] **Step 1: Failing test** in `app-config.spec.ts`: for each of the eight codes, `CONFIG_DEFINITIONS[\`onboarding.incomeBands${cap(code)}\`]` has `type 'money_minor_list'`, `currencyCode === code`, and `default` equal to the table (e.g. Usd `['100000','250000','500000','1000000']`, Jpy `['200000','300000','500000','800000']`, Thb `['1500000','3000000','5000000','10000000']`). Integration: published config has `onboarding.incomeBandsKrw` = `['2000000','3000000','5000000','8000000']`.
- [ ] **Step 2: Run** `pnpm --filter @freeva/api test -- app-config` → FAIL.
- [ ] **Step 3: Implement** the seven entries next to the VND one (description `Các mốc chia khoảng thu nhập ở câu hỏi onboarding (USD).`); VND description unchanged. Web admin: change VND label to `Khoảng thu nhập (VND)` and add the seven `Khoảng thu nhập (XXX)` labels.
- [ ] **Step 4: Run** unit + `pnpm --filter @freeva/api test:integration -- app-config` + `pnpm --filter @freeva/web-admin lint` + its `tsc --noEmit` → PASS.
- [ ] **Step 5: Commit** `feat(BE-P6-003): income band config per currency`.

### Task 3: Profile API — currency on onboarding, income currency everywhere

**Files:**
- Modify: `backend/api/src/modules/profile/profile.dto.ts` (`OnboardingAnswersDto`)
- Modify: `backend/api/src/modules/profile/profile.service.ts` (`saveOnboarding`, `saveDeclaredIncome`)
- Modify: `backend/api/src/modules/profile/domain/profile.repository.ts` (`OnboardingAnswers`, `DeclaredIncomeView`, `declaredIncomeView`)
- Modify: `backend/api/src/modules/profile/infrastructure/prisma-profile.repository.ts`
- Modify: `backend/api/src/modules/goals/infrastructure/prisma-goal.repository.ts:111-120`
- Modify: `backend/api/src/modules/account/domain/account-export.ts`, `.../infrastructure/prisma-account.repository.ts:73`
- Test: `backend/api/test/auth.integration-spec.ts:233-260`, `test/goals.integration-spec.ts:222`, `src/modules/account/account.spec.ts`

**Interfaces:**
- Consumes: Task 1 column.
- Produces: `PATCH /profile/onboarding { currencyCode?: string, goals?, declaredIncome? }`; `OnboardingAnswers.currencyCode?: string`; `DeclaredIncomeView = { minMinor, maxMinor, midpointMinor, currencyCode: string }`; `declaredIncomeView(band, currencyCode)`; account export `declaredIncome: { minMinor, maxMinor, currencyCode } | null`.

- [ ] **Step 1: Failing tests** (integration, through HTTP):
  - `PATCH /profile/onboarding { currencyCode: 'USD' }` → 204; `GET /profile` has `defaultCurrencyCode 'USD'` and `version` one higher.
  - `PATCH { currencyCode: 'USD', declaredIncome: { minMinor: '100000', maxMinor: '250000' } }` → `declaredIncome.currencyCode === 'USD'`.
  - `PATCH { declaredIncome: … }` alone on a VND user → `currencyCode 'VND'`.
  - `PATCH { currencyCode: 'XXX' }` → 400 `VALIDATION_ERROR`; `currencyCode: 'usd'` → 400 (DTO `^[A-Z]{3}$`).
  - `PUT /profile/declared-income` stores the user's current default currency; `null` clears both band and currency.
  - Goals: user with VND default but declared income in USD → goal preview in VND has no income share (`goals.integration-spec.ts` near line 222).
  - `account.spec.ts`: export carries `currencyCode`.
- [ ] **Step 2: Run** `pnpm --filter @freeva/api test:integration -- -t "BE-P6-003"` and `pnpm --filter @freeva/api test -- account` → FAIL.
- [ ] **Step 3: Implement.** DTO: optional `@IsString() @Matches(/^[A-Z]{3}$/) currencyCode`. Service: unknown code (not in `repository.currencies()`) → 400. Repository `saveOnboarding`: one `updateMany`; when `currencyCode` is given set `defaultCurrencyCode` and `version: { increment: 1 }`; when `declaredIncome` is given also set `declaredIncomeCurrencyCode` to `currencyCode` if given, else to the stored default (read in the same transaction). `saveDeclaredIncome(userId, band)`: band null → all three columns null; else currency = stored default. Goals `previewContext` returns `income.currencyCode` = declared currency (or default when none). Select `declaredIncomeCurrencyCode` wherever the band columns are selected.
- [ ] **Step 4: Run** both commands, then the full unit and integration suites and `pnpm --filter @freeva/api lint` → all green.
- [ ] **Step 5: Commit** `feat(BE-P6-003): onboarding currency and declared income currency`.

### Task 4: App data — bands per currency, income currency, answers

**Files:**
- Modify: `apps/mobile/lib/features/server_config/domain/app_limits.dart` (replace `onboardingIncomeBandsVnd`)
- Modify: `apps/mobile/lib/features/profile/domain/declared_income.dart`
- Modify: `apps/mobile/lib/features/onboarding/domain/onboarding_answers.dart`
- Modify: `apps/mobile/lib/features/profile/domain/profile_use_cases.dart` (validation of `currencyCode`)
- Modify: `apps/mobile/test/support/server_config_fixture.dart` (all eight keys; `testCurrencies` gains the six new rows with symbols)
- Test: `apps/mobile/test/features/server_config/app_limits_test.dart`, `test/features/profile/profile_test.dart`

**Interfaces:**
- Produces: `AppLimits.onboardingIncomeBands: Map<String, List<BigInt>>` and `List<BigInt> incomeBoundsFor(String currency)` (empty when no key); `String incomeBandsKey(String code)` → `'onboarding.incomeBands${code[0]}${code.substring(1).toLowerCase()}'`; `DeclaredIncome.currencyCode` (`String?`, from json `currencyCode`, sent nowhere); `OnboardingAnswers({goals, declaredIncome, currencyCode})` with `toJson` adding `'currencyCode'` when non-null and `isEmpty` counting it.

- [ ] **Step 1: Failing tests:** `testLimits().incomeBoundsFor('USD')` equals `[100000,250000,500000,1000000]` as BigInt; `incomeBoundsFor('GBP')` is empty; `AppLimits.from` still succeeds when only the VND key exists. `DeclaredIncome.fromJson({…, 'currencyCode': 'USD'}).currencyCode == 'USD'`. `OnboardingAnswers(currencyCode: 'USD').toJson()` equals `{'currencyCode': 'USD'}`; a code not in the options list fails validation in `saveOnboarding`.
- [ ] **Step 2: Run** `cd apps/mobile && flutter test test/features/server_config test/features/profile` → FAIL.
- [ ] **Step 3: Implement.** `AppLimits.from` loops over `config.currencies` and keeps each key that `config.moneyMinor` returns. Update every reader of `onboardingIncomeBandsVnd` to `incomeBoundsFor(currency)` (it is consumed in Tasks 6–7; leave a compile-ready call with the profile/onboarding currency here).
- [ ] **Step 4: Run** the same tests + `flutter analyze` → PASS.
- [ ] **Step 5: Commit** `feat(MOB-P6-005): income bands per currency in app data`.

### Task 5: Band labels by currency

**Files:**
- Modify: `apps/mobile/lib/features/profile/presentation/widgets/income_band_label.dart`
- Modify: `apps/mobile/lib/features/profile/presentation/widgets/income_band_list.dart` (take `currency` instead of `digits`)
- Modify: `apps/mobile/lib/core/l10n/app_vi.arb`, `app_en.arb` (+ `flutter gen-l10n`)
- Test: `apps/mobile/test/features/profile/income_band_label_test.dart` (create)

**Interfaces:**
- Produces: `String incomeBandLabel(S s, DeclaredIncome band, String currency, String locale)`; `IncomeBandList({required String currency, …})`; arb keys `incomeBandUnderAmount` "Dưới {amount}" / "Under {amount}", `incomeBandOverAmount` "Trên {amount}" / "Over {amount}", `incomeBandRange` "{from} – {to}" (same in en).

- [ ] **Step 1: Failing tests (vi locale):** VND 10M–20M → `10 – 20 triệu`; VND open 40M → `Trên 40 triệu`; VND 7.5M–10M → `7.500.000 – 10.000.000 ₫`; USD [0, 100000] → `Dưới 1.000 $`; USD [100000, 250000] → `1.000 – 2.500 $`; KRW [2000000, 3000000] → `2.000.000 – 3.000.000 ₩` (never "triệu"); JPY open 800000 → `Trên 800.000 ¥`; USD exact [123456,123456] → `1.234,56 $`.
- [ ] **Step 2: Run** `flutter test test/features/profile/income_band_label_test.dart` → FAIL.
- [ ] **Step 3: Implement.** "triệu" only when `currency == 'VND'` and both bounds are whole millions. Otherwise amount = `formatMoneyText` without the fraction when the minor part is zero; symbol from `CurrencyCatalog.current.symbol(currency)` appended once with a space.
- [ ] **Step 4: Run** test + `flutter analyze` → PASS.
- [ ] **Step 5: Commit** `feat(MOB-P6-005): income band labels follow the currency`.

### Task 6: Onboarding currency step (A3 · 2)

**Files:**
- Create: `apps/mobile/lib/features/onboarding/presentation/widgets/currency_step.dart`
- Create: `apps/mobile/lib/features/profile/presentation/widgets/currency_list.dart` (shared radio list, board `ObCurrency`)
- Modify: `apps/mobile/lib/features/onboarding/presentation/viewmodels/onboarding_view_model.dart`
- Modify: `apps/mobile/lib/features/onboarding/presentation/widgets/onboarding_frame.dart` (`total = 4`), `goals_step.dart` (step 1), `income_step.dart` (step 3), `saving_step.dart` (step 4, `suffix` = symbol)
- Modify: `apps/mobile/lib/features/auth/presentation/pages/setup_page.dart` (`SetupStep.currency` between goals and income; back order)
- Modify: arb files (`onbCurrencyTitle`, `onbCurrencySub`)
- Test: `apps/mobile/test/features/onboarding/onboarding_view_model_test.dart`, `test/features/auth/auth_golden_test.dart` (+ new `a3_currency`, `a3_currency_dark`), regenerate `a3_goals*`, `a3_income*`, `a3_saving*`

**Interfaces:**
- Consumes: Task 4 `incomeBoundsFor`, `OnboardingAnswers.currencyCode`; Task 5 `IncomeBandList(currency:)`.
- Produces: `OnboardingViewModel.currencies` (`List<CurrencyInfo>` = `CurrencyCatalog.current.items`, server order), `void pickCurrency(String code)`, `Future<void> saveCurrency()`, `bool get hasIncomeQuestion` (bands non-empty); `CurrencyList({required List<CurrencyInfo> items, required String selected, required ValueChanged<String> onPick})` — rows: 32 px symbol tile (`bgSubtle` / `textOnWash`), name from `currencyLabel`'s name part (fallback the code), code in `textSecondary`, radio.

- [ ] **Step 1: Failing VM tests:** `pickCurrency('USD')` after `pickIncome(band)` and `setTargetMinor(…)` clears `income`, `incomeNotShared` and `targetMinor`, and `digits == 2`; `incomeBands` follow USD bounds; `saveCurrency()` sends `OnboardingAnswers(currencyCode: 'USD')` only when it differs from the loaded profile currency; `saveIncome()` sends `currencyCode` with the band; with `currency` = a code without a band key `hasIncomeQuestion` is false.
- [ ] **Step 2: Run** `flutter test test/features/onboarding` → FAIL.
- [ ] **Step 3: Implement** the VM members, `CurrencyList`, `CurrencyStep` (frame step 2, title/sub from arb, "Để sau" = keep current and go on, "Tiếp tục" = `unawaited(saveCurrency())` and go on), setup routing (goals → currency → income → saving; skip income when `!hasIncomeQuestion`), progress numbers, `suffix: CurrencyCatalog.current.symbol(model.currency)` on the saving amount field.
- [ ] **Step 4: Run** VM tests, then `flutter test --update-goldens test/features/auth/auth_golden_test.dart` on macOS; compare `a3_currency.png` side by side with `ObCurrency.dc.html` using `tool/design_compare/render.py` + `pairs.py` (add the pair), and check `a3_income`, `a3_saving` show 3/4 and 4/4 and `₫` in the field. Then `flutter test` (all) + `flutter analyze` → green.
- [ ] **Step 5: Commit** `feat(MOB-P6-005): currency step before the income question`.

### Task 7: After onboarding — Cá nhân, budget sheet, goals

**Files:**
- Modify: `apps/mobile/lib/features/settings/presentation/widgets/income_sheet.dart:55-66`
- Modify: `apps/mobile/lib/features/settings/presentation/pages/money_settings_page.dart:40-53, 104-112`
- Modify: `apps/mobile/lib/features/home/presentation/viewmodels/home_view_model.dart:114-115`
- Modify: `apps/mobile/lib/features/goals/presentation/viewmodels/goal_view_model.dart:76-79`
- Test: `apps/mobile/test/features/settings/settings_widget_test.dart`, `g1_golden_test.dart` (regenerate MeMoney), home/goal VM tests next to their existing ones

**Interfaces:**
- Consumes: Task 4 `incomeBoundsFor`, `DeclaredIncome.currencyCode`; Task 5 label; Task 6 `CurrencyList`.

- [ ] **Step 1: Failing tests:** income row label uses `declaredIncome.currencyCode ?? profile.currency` (USD band on a VND profile shows `1.000 – 2.500 $`); the income sheet lists the profile currency's bands; the row is disabled (no sheet) when that currency has no bands; tapping Tiền tệ opens a sheet built from `CurrencyList` and saving still goes through `applyProfile`; `HomeViewModel.incomeMidpointMinor` is null when declared currency ≠ profile currency; `GoalViewModel.incomeFor('VND')` is null for a USD declared income.
- [ ] **Step 2: Run** `flutter test test/features/settings test/features/home test/features/goals` → FAIL.
- [ ] **Step 3: Implement** as tested; the currency sheet uses `showFreevaSheet` with title `s.meCurrency` and pops the picked code.
- [ ] **Step 4: Run** the same + `flutter test --update-goldens test/features/settings/g1_golden_test.dart` (macOS), compare the MeMoney golden with `MeMoney.dc.html`, then full `flutter test` + `flutter analyze` → green.
- [ ] **Step 5: Commit** `feat(MOB-P6-005): currency-aware income in Cá nhân, budget and goals`.

### Task 8: Docs and task close-out

**Files:**
- Modify: `docs/brand/patterns/A3-onboarding-three-questions.md` (four questions, new row 2, renumbered table, band label rule, income currency rule)
- Modify: `docs/architecture/app-config.md:43`, `docs/architecture/mobile-app-config.md:40`, `docs/architecture/mobile-onboarding-three-questions.md:8`
- Modify: `tasks/phase-06.md:126-132` (Status done + Note), `docs/project-state/CHANGELOG.md`, `docs/project-state/STATUS.md`

- [ ] **Step 1:** Update the docs to match what shipped (keys, copy, flow 1/4–4/4, label rule, "suggestion only when currencies match").
- [ ] **Step 2:** `pnpm --filter @freeva/api lint && pnpm --filter @freeva/api test && (cd apps/mobile && flutter analyze && flutter test)` → green.
- [ ] **Step 3: Commit** `docs(MOB-P6-005): onboarding currency step`.
