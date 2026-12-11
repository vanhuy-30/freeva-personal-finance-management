# Website v2 (hướng C) Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Rebuild the public home page of `apps/web` in direction C (crisp palette tiles, no blurred washes) and carry the new header, footer, font and colours to every public page.

**Architecture:** Static Next.js App Router pages, no new API. Colours come from `packages/design-tokens` (primitive palette newly exported to `tokens.css`, aliased as `--web-*` in `globals.css`). Motion is CSS (keyframes, `animation-timeline`) plus two small client components (`Reveal`, `CountUp`); the throwaway spike in `apps/web/src/app/spike/` is the visual reference and is deleted at the end.

**Tech Stack:** Next.js 16 App Router, React 19, TypeScript, plain CSS, `next/font/google` (Be Vietnam Pro), Node test runner (`node --experimental-strip-types --test`).

**Spec:** [website-v2-design.md](website-v2-design.md). Copy rules: [copy-guidelines.md](../brand/copy-guidelines.md). Visual reference: `apps/web/src/app/spike/c/page.tsx` + `spike/spike.css` (`.sc-*` rules), canvas board `WebV2C.dc.html` (now archived in `docs/brand/canvas-history/website-v2/`).

## Global Constraints

- Task ID `WA-P2-106`; commit subjects `feat(WA-P2-106): …` / `docs(WA-P2-106): …`. **Commit only when the owner has asked** (CLAUDE.md); otherwise leave changes staged-free in the working tree.
- No hex colour in `apps/web` UI code or CSS: every colour is a `var(--…)` from `tokens.css` or a `--web-*` alias of one. `color-mix()` over token vars is allowed for alpha.
- Font for the public site: Be Vietnam Pro 400/500/600/700, subsets `latin`, `vietnamese`.
- Text colours: ink `--ink-900` `#22283A`, secondary `--ink-500` `#5C6378`, caption `--ink-450` `#6B7288`; borders `--ink-200` `#E4E7F0`. Primary button `--blue-600` `#3F67D1`. White text only on `--blue-600` / `--violet-600`; ink text on `--cyan-300`.
- Radius: tiles and cards 28px; buttons and chips pill (999px).
- Copy is exactly the spec's "Câu chữ" table; no other new marketing copy.
- Keep routes and anchors `/#features`, `/#privacy`, `/#download`; keep CSP/security headers; no new npm dependency.
- `prefers-reduced-motion: reduce` ⇒ nothing moves, nothing stays hidden, numbers show final values.
- Below 900px: one-column hero, 2-column tile grid, one-column feature grid, ☰ menu.

## Review Focus

1. **JavaScript not running / not yet hydrated** — every `[data-reveal]` section must still be visible; hiding is allowed only after `Reveal` has mounted (class `reveal-ready` on its wrapper). Pinned in Task 3.
2. **Reduced motion** — counters render their final value (server-rendered text is the final number, the client only animates from 0 when motion is allowed); marquee and tiles still. Pinned in Task 3 (`CountUp` initial value) and Task 8 (browser check).
3. **Narrow phones (320–375px)** — `4.131.000 ₫` in tile 1 and chip text must not overflow; tile font uses `clamp()`. Pinned in Task 8 at 320 and 375.
4. **Browsers without `animation-timeline`** (Firefox) — no parallax, layout identical, nothing invisible. Parallax rules live only inside `@supports (animation-timeline: scroll())`. Pinned in Task 4.
5. **Anchor jumps under the sticky header** — `#features`, `#privacy`, `#download` headings land below the 76px header (`scroll-margin-top: 92px`). Pinned in Task 8.

---

### Task 1: Export the primitive palette from design tokens

**Files:**
- Modify: `packages/design-tokens/scripts/build.mjs` (light block, after "Semantic colours")
- Regenerate: `packages/design-tokens/tokens.css`

**Interfaces:**
- Produces CSS vars `--{family}-{step}` for families `blue`, `cyan`, `violet`, `lavender`, `ink` and every step present in `tokens.primitive.color[family]`, lower-case hex (e.g. `--blue-600: #3f67d1;`, `--cyan-300: #84ceeb;`, `--violet-600: #7048b8;`, `--ink-900: #22283a;`). Also `--green-…` if the income green `#23795A` lives in `primitive.color.green`; otherwise later tasks use `--color-money-income`.

- [ ] **Step 1:** Add a `'  /* Primitive palette (web). */'` block to `light` that maps each family/step with `decl(\`${family}-${step}\`, value)`; read the value through `resolveValue` if a primitive leaf is an object.
- [ ] **Step 2:** Run `node packages/design-tokens/scripts/build.mjs`. Expected: `Wrote …/tokens.css`; `grep -- '--blue-600: #3f67d1' packages/design-tokens/tokens.css` prints one line.
- [ ] **Step 3:** Run `pnpm --filter @freeva/design-tokens check`. Expected: contrast check passes, "tokens.css is up to date", Dart check up to date (Dart output unchanged).
- [ ] **Step 4:** Run `pnpm --filter @freeva/web-admin build`. Expected: success (additive vars only).
- [ ] **Step 5: Commit** (if asked) `feat(WA-P2-106): export primitive palette to tokens.css`.

### Task 2: Site foundation — font, aliases, lockup, header, footer, nav

**Files:**
- Modify: `apps/web/src/app/layout.tsx` (font, metadata)
- Modify: `apps/web/src/app/globals.css` (`:root` aliases, header/footer rules)
- Create: `apps/web/src/lib/nav.ts`, `apps/web/src/lib/nav.test.ts`
- Modify: `apps/web/package.json` (`test` script adds `src/lib/nav.test.ts`)
- Modify: `apps/web/src/components/logo.tsx`, `site-header.tsx`, `site-footer.tsx`
- Uses: `apps/web/public/brand/freeva-logo-lockup.png` (already present, 2172×724)

**Interfaces:**
- Produces `mainNav: readonly { href: string; label: string; key: "features" | "privacy" | "support" }[]` and `downloadLink: { href: string; label: "Tải app" }` in `lib/nav.ts`.
- Produces `Logo({ height?: number })` rendering the lockup image (`alt="Freeva"`, link `aria-label="Freeva, về trang chủ"`), default height 28.
- Produces CSS aliases in `:root`: `--web-ink: var(--ink-900)`, `--web-muted: var(--ink-500)`, `--web-caption: var(--ink-450)`, `--web-line: var(--ink-200)`, `--web-primary: var(--blue-600)`, `--web-primary-pressed: var(--blue-700)`, `--web-tile-blue: var(--blue-600)`, `--web-tile-sky: var(--cyan-300)`, `--web-tile-violet: var(--violet-600)`, `--web-tint-blue: var(--blue-50)`, `--web-tint-sky: var(--cyan-50)`, `--web-tint-violet: var(--violet-50)`, `--web-dot: var(--ink-250)`, `--web-income: var(--color-money-income)`; keep existing `--web-*` names other pages use, re-pointed where they conflict.
- `.wrap` max-width stays 1200px, padding 40px (20px under 900px).

- [ ] **Step 1: Write the failing test** `src/lib/nav.test.ts`:

```ts
describe("WA-P2-106 main navigation", () => {
  it("lists the three sections in order and no Công cụ", () => {
    assert.deepEqual(mainNav.map((l) => [l.label, l.href]), [
      ["Tính năng", "/#features"],
      ["Riêng tư", "/#privacy"],
      ["Hỏi đáp", "/support"],
    ]);
  });
  it("points Tải app at the download block", () => {
    assert.deepEqual(downloadLink, { href: "/#download", label: "Tải app" });
  });
});
```

- [ ] **Step 2:** Run `pnpm --filter @freeva/web test`. Expected: FAIL, cannot find `./nav.ts`.
- [ ] **Step 3:** Implement `lib/nav.ts` from `routes` in `lib/site.ts`; switch `site-header.tsx` (desktop links and ☰ menu) to `mainNav` + `downloadLink`.
- [ ] **Step 4:** Run `pnpm --filter @freeva/web test`. Expected: PASS (all suites).
- [ ] **Step 5:** Layout: replace `Inter` with `Be_Vietnam_Pro` (variable `--font-site`, weights 400–700, subsets `latin`, `vietnamese`); body `font-family: var(--font-site), system-ui, sans-serif`. Metadata default title and OG title `Freeva · Biết mình đã tiêu gì, còn bao nhiêu`; `site.description` unchanged.
- [ ] **Step 6:** Header: sticky `top: 0`, height 76, white 90% background with `backdrop-filter: blur(12px)`, 1px bottom border `--web-line`; lockup left; links `--web-muted` 15px/500 hover `--web-ink`; "Tải app" pill 44px high, background `--web-ink`, white text, hover `--web-primary`. Under 900px only lockup + ☰ (existing `<details>` menu).
- [ ] **Step 7:** Footer: lockup height 26; line "Sổ chi tiêu gọn cho người muốn rõ tiền mỗi tháng."; links Hỏi đáp · Điều khoản sử dụng · Chính sách bảo mật · Xoá tài khoản (+ support email when set); "© 2026 Freeva. Làm tại Việt Nam."; one layout that wraps instead of separate `only-sm`/`hide-sm` copies.
- [ ] **Step 8:** Run `pnpm --filter @freeva/web lint && pnpm --filter @freeva/web build`. Expected: both pass.
- [ ] **Step 9: Commit** (if asked) `feat(WA-P2-106): new font, lockup, header and footer for the public site`.

### Task 3: Motion helpers

**Files:**
- Create: `apps/web/src/lib/count.ts`, `apps/web/src/lib/count.test.ts`
- Create: `apps/web/src/components/motion/reveal.tsx`, `apps/web/src/components/motion/count-up.tsx`
- Modify: `apps/web/package.json` (`test` adds `src/lib/count.test.ts`)
- Modify: `apps/web/src/app/globals.css` (reveal + reduced-motion rules)

**Interfaces:**
- Produces `easeOutCubic(p: number): number` (clamps p to [0,1]) and `formatVnd(n: number): string` (vi-VN grouping, no currency sign) in `lib/count.ts`.
- Produces `"use client"` `Reveal({ children }: { children: ReactNode })`: wrapper `div`; on mount adds `reveal-ready` to itself, observes descendants with `[data-reveal]`, adds `is-in` when ≥15% visible (rootMargin `0px 0px -12% 0px`), then unobserves.
- Produces `"use client"` `CountUp({ to, ms = 1400 }: { to: number; ms?: number })`: renders `<span className="num">{formatVnd(value)}</span>`; initial state is `to` (so SSR, no-JS and reduced motion show the final number); when visible and motion allowed, animates 0 → `to` with `easeOutCubic`.
- CSS: `.reveal-ready [data-reveal]:not(.is-in) { opacity: 0; transform: translateY(28px); }`, transition 0.7s; `@media (prefers-reduced-motion: reduce)` disables all animations/transitions under `main` and forces `[data-reveal]` visible.

- [ ] **Step 1: Write the failing test** `src/lib/count.test.ts`:

```ts
describe("WA-P2-106 count-up helpers", () => {
  it("eases out and clamps", () => {
    assert.equal(easeOutCubic(0), 0);
    assert.equal(easeOutCubic(1), 1);
    assert.equal(easeOutCubic(2), 1);
    assert.equal(easeOutCubic(-1), 0);
    assert.ok(easeOutCubic(0.5) > 0.5);
  });
  it("groups thousands the Vietnamese way", () => {
    assert.equal(formatVnd(4131000), "4.131.000");
    assert.equal(formatVnd(0), "0");
  });
});
```

- [ ] **Step 2:** Run `pnpm --filter @freeva/web test`. Expected: FAIL, cannot find `./count.ts`.
- [ ] **Step 3:** Implement `lib/count.ts`, then `Reveal` and `CountUp` per Interfaces.
- [ ] **Step 4:** Run `pnpm --filter @freeva/web test && pnpm --filter @freeva/web lint`. Expected: PASS.
- [ ] **Step 5: Commit** (if asked) `feat(WA-P2-106): reveal and count-up helpers`.

### Task 4: Hero mosaic and chip band

**Files:**
- Rewrite: `apps/web/src/components/home/hero.tsx`
- Create: `apps/web/src/components/home/band.tsx` (replaces `marquee.tsx`)
- Modify: `apps/web/src/app/globals.css` (`.hero-*`, `.tile*`, `.band*` rules; delete old `.hero-card`, `.grid-bg`, `.glass*`, `.f1–.f3`, `.marquee*`)
- Reference: `spike/c/page.tsx` (hero + band markup), `spike/spike.css` `.sc-hero` … `.sc-chip-dot`

**Interfaces:**
- Consumes: `CountUp`, `Reveal` (Task 3), `--web-*` aliases (Task 2).
- Produces `Hero()` and `Band()` server components (only `CountUp` is client).

- [ ] **Step 1:** Hero left column, copy from spec: chip "Sắp ra mắt trên iPhone và Android"; H1 "Biết mình đã tiêu gì, " + `<span class="hero-mark">còn bao nhiêu.</span>` (underline bar `--web-tile-sky`, 0.28em, grows on load); sub "Ghi một khoản chi mất vài giây. Không cần liên kết ngân hàng."; buttons "Tải app" → `/#download` (filled `--web-primary`) and "Xem tính năng" → `/#features` (outline). H1 `clamp(42px, 5.6vw, 70px)`, `text-wrap: balance`.
- [ ] **Step 2:** Mosaic, 6-column grid gap 14, the five tiles with the spec's exact content and colours (tile 1 `--web-tile-blue` with `CountUp to={4131000}` + " ₫" and 59% bar; tile 2 `--web-tile-sky` ring 62% "Đi Đà Lạt" "6,2 / 10 triệu"; tile 3 white bordered "Ăn uống" 80% "Còn 800.000 ₫"; tile 4 `--web-tint-blue` "Chi tiêu tuần này" `CountUp to={2380000}` + 7 bars T2…CN, T7 highlighted; tile 5 `--web-tile-violet` "Đã lưu Cà phê" "−29.000 ₫ · Tiền mặt · 8:05" "Hoàn tác"). Tile text stays readable by screen readers; only SVG rings and bar columns get `aria-hidden="true"`. Tile 1 number font `clamp(30px, 3.6vw, 46px)`.
- [ ] **Step 3:** Load motion: tiles `@keyframes tile-pop` (from opacity 0, translateY 24px, scale .96), delays .1/.2/.3/.4/.55s; bars scaleY from 0; ring dash from `0 132`. Scroll parallax only inside `@supports (animation-timeline: scroll())`: tiles 1 & 4 `translate: 0 -40px`, tiles 2 & 3 `translate: 0 -90px` over `0 100vh` (second animation using `translate`, timelines `auto, scroll(root)`). Under 900px: 2-column grid (tiles 1, 4, 5 span 2), no parallax.
- [ ] **Step 4:** Hero background: dot grid `radial-gradient(var(--web-dot) 1.2px, transparent 1.2px)` 22px, masked `radial-gradient(70% 70% at 70% 40%, #000, transparent 75%)` (mask colour is not a UI colour). No blur anywhere.
- [ ] **Step 5:** `Band()`: `<section aria-label="Ví dụ các khoản thu chi">`, two lanes of the spike's 10 chips (duplicated for a seamless loop, second copy `aria-hidden="true"`), opposite directions 48s/56s, pause on hover, edge fade mask; dot colours from `--blue-500`, `--cyan-500`, `--violet-500`, income chips `--web-income` dot and amount.
- [ ] **Step 6:** Temporarily render `<Hero /><Band />` in `app/page.tsx` in place of `Hero`/`Marquee`; run `pnpm --filter @freeva/web lint && pnpm --filter @freeva/web build`. Expected: pass. Open `http://localhost:3002/` at 1440 and 375 (preview `web`): matches `spike/c` hero and band; in Firefox-like conditions (DevTools: disable `animation-timeline` not possible — instead confirm parallax rules sit inside `@supports`).
- [ ] **Step 7: Commit** (if asked) `feat(WA-P2-106): hero tile mosaic and chip band`.

### Task 5: "Freeva có gì" and "Riêng tư"

**Files:**
- Create: `apps/web/src/components/home/features.tsx` (replaces `quick.tsx`, `showcase.tsx`, `bento.tsx`)
- Rewrite: `apps/web/src/components/home/privacy.tsx`
- Modify: `apps/web/src/app/globals.css` (`.feat*`, `.privacy*`; delete `.quick-*`, `.show-*`, `.bento*`, `.steps`, `.c2`, `.c4`)

**Interfaces:**
- Consumes: `Reveal` markers (`data-reveal`), aliases.
- Produces `Features()` (`<section id="features">`) and `Privacy()` (`<section id="privacy">`).

- [ ] **Step 1:** `Features()`: heading "Freeva có gì", sub "Những phần bạn sẽ mở mỗi ngày.", 3-column grid gap 16, five cards numbered 01–05 with the spec's titles/lines and mini mocks (port `KeypadMock`, `BudgetMock`, `DonutMock`, `GoalMock`, `WalletMock` from `spike/parts.tsx` into this file, colours as vars): 01 spans 2 columns on `--web-tint-blue`; 02, 03 white with 1.5px `--web-line` border; 04 `--web-tint-sky`; 05 `--web-tint-violet`. Each card `data-reveal`, stagger `transition-delay: (i % 3) * 90ms`. Donut order blue → violet → cyan → lavender-300 ("Khác").
- [ ] **Step 2:** `Privacy()`: rounded 28 block on `--web-ink`, white text. Left: H2 "Freeva giữ gì, không giữ gì", sub "Freeva chỉ giữ những gì cần để app chạy cho bạn." Right: three items (title + line, exact copy from the spec) on `color-mix(in srgb, white 8%, transparent)`-style tiles built from `--color-bg-surface`, plus a lock tile "Nhập mã PIN" / "Tổng số dư" / "•••••••• ₫" drawn as a tile (no phone). Under 900px stacks.
- [ ] **Step 3:** Run `pnpm --filter @freeva/web lint && pnpm --filter @freeva/web build`. Expected: pass. Browser 1440 + 375: cards reveal on scroll; with JS disabled (DevTools) all cards visible.
- [ ] **Step 4: Commit** (if asked) `feat(WA-P2-106): features grid and privacy block`.

### Task 6: FAQ, download, page assembly, cleanup

**Files:**
- Rewrite: `apps/web/src/components/home/faq.tsx`, `apps/web/src/components/home/cta.tsx` → rename to `download.tsx`
- Modify: `apps/web/src/components/store-buttons.tsx` (styles via classes/vars, keep behaviour)
- Modify: `apps/web/src/app/page.tsx`
- Delete: `components/home/marquee.tsx`, `quick.tsx`, `showcase.tsx`, `bento.tsx`, `cta.tsx`; `apps/web/src/app/spike/` (whole folder); unused CSS left in `globals.css`
- Keep: `components/app-mock.tsx` (used by `delete-account` and `support-content`)

**Interfaces:**
- Consumes: `loadFaq("web_home")`, `StoreButtons`, all section components.
- Produces final `Home()` order: `SiteHeader`, `<Reveal><main>` Hero, Band, Features, Privacy, Faq, Download `</main></Reveal>`, `SiteFooter`.

- [ ] **Step 1:** `Faq({ items })`: unchanged data and empty-list behaviour (returns null). Left: H2 "Câu hỏi thường gặp", link "Xem thêm ở trang Hỏi đáp" → `/support`. Right: `<details>` list, first open, 28-radius white cards with `--web-line` border, chevron in `--web-tint-blue` circle.
- [ ] **Step 2:** `Download()` `<section id="download">`: tile `--web-tile-blue`, white text, H2 "Freeva sắp có trên iPhone và Android", line "Khi app lên cửa hàng, hai nút này sẽ dẫn thẳng tới trang tải.", `StoreButtons onBlue`. Store buttons stay inert `<span aria-disabled="true" title="Sắp ra mắt">` until `site.appStoreUrl`/`playStoreUrl` are set.
- [ ] **Step 3:** Assemble `page.tsx`; add `scroll-margin-top: 92px` to `#features`, `#privacy`, `#download`.
- [ ] **Step 4:** Delete the listed files and the spike folder; remove CSS rules no file references (`grep` each removed class in `src/` before deleting).
- [ ] **Step 5:** Run `pnpm --filter @freeva/web lint && pnpm --filter @freeva/web test && pnpm --filter @freeva/web build`. Expected: all pass, no `/spike` routes in build output.
- [ ] **Step 6: Commit** (if asked) `feat(WA-P2-106): assemble v2 home, remove old sections and spike`.

### Task 7: Secondary pages on the new foundation

**Files:**
- Modify as needed: `apps/web/src/components/page-hero.tsx`, `legal-page.tsx`, `link/link-card.tsx`, `support/support-content.tsx`, `flows/*`, and their rules in `globals.css` (`.page-hero`, `.doc`, `.toc`, `.del-*`, `.link-*`)

**Interfaces:**
- Consumes: aliases and font from Task 2. No logic, route, copy or CSP change.

- [ ] **Step 1:** Open `/terms`, `/privacy`, `/support`, `/delete-account`, `/delete-account/sent`, `/delete-account/confirm`, `/verify-email`, `/reset-password` at 1440 and 375. List any element still on old values (Inter, 24px card radius where the spec says 28, hex colours, old logo).
- [ ] **Step 2:** Fix only those: radius 28 for cards, buttons pill, colours through `--web-*`. Layout and text unchanged.
- [ ] **Step 3:** `grep -rnE '#[0-9a-fA-F]{3,8}\b' apps/web/src --include=*.tsx --include=*.css` returns nothing except the `#000` inside `mask-image` gradients (a mask, not a colour on screen).
- [ ] **Step 4:** Run lint/test/build. Expected: pass.
- [ ] **Step 5: Commit** (if asked) `feat(WA-P2-106): secondary pages on the v2 look`.

### Task 8: Docs, backlog and full verification

**Files:**
- Modify: `docs/brand/patterns/W-website.md` (new "W1 v2" section; replace the public-site rule "theo token dự án, Inter" with the v2 rules: Be Vietnam Pro, original palette via primitive tokens, tiles 28, no blur washes, copy guideline link)
- Modify: `tasks/phase-02.md` (add `WA-P2-106`)
- Modify: `docs/project-state/STATUS.md` / `CHANGELOG.md` only if the repo's DoD requires it (see `CONTRIBUTING.md`)

- [ ] **Step 1:** Add to `tasks/phase-02.md` after `WA-P2-105`:

```markdown
### WA-P2-106 — Trang công khai v2 theo hướng C
- Status: doing
- Module: website
- Gate: v1
- Depends: WA-P2-101, WA-P2-102
- DoD: trang chủ theo [website-v2-design.md](../docs/product/website-v2-design.md) (cụm ô màu, dải khoản thu chi, Freeva có gì, Riêng tư, Hỏi đáp, Tải app), header và footer mới dùng lockup, Be Vietnam Pro, màu bảng gốc qua token primitive; các trang phụ đổi theo, không đổi logic. Câu chữ theo [copy-guidelines.md](../docs/brand/copy-guidelines.md). Máy tính tự do tài chính để đợt sau.
```

- [ ] **Step 2:** Update `W-website.md` as listed.
- [ ] **Step 3:** Full checks: `pnpm --filter @freeva/design-tokens check`, `pnpm --filter @freeva/web lint`, `test`, `build`, `pnpm --filter @freeva/web-admin build`. Expected: all pass.
- [ ] **Step 4:** Browser (preview `web`), home at 1440, 375 and 320: all six sections plus header/footer present; nothing overlaps or overflows (tile 1 number on one line at 320); anchors `Tính năng`, `Riêng tư`, `Tải app` land with the heading below the sticky header; ☰ menu opens and links work.
- [ ] **Step 5:** Browser with reduced motion emulated: no movement, all sections visible, counters show `4.131.000` and `2.380.000`. With JavaScript disabled: all sections visible.
- [ ] **Step 6:** Contrast spot-check (DevTools or `check.mjs` pairs): white on `--blue-600`, white on `--violet-600`, ink on `--cyan-300`, `--ink-500` on white all ≥ 4.5:1.
- [ ] **Step 7:** Screenshot home at 1440 and 375 for the owner.
- [ ] **Step 8: Commit** (if asked) `docs(WA-P2-106): website v2 spec, pattern and backlog`.
