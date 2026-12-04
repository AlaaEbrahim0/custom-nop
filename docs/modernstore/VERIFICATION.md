# Verification Matrix

Evidence-based record of what is **actually** checked vs **not tested**. Legend:
**Passed** = executed and observed. **Inspected** = verified by code/build/static analysis
(no runtime). **Not tested** = needs a running store / browser (out of scope here — you run
nopCommerce against a live DB; that's your environment).

## Build & integration

| Check | Result | Evidence |
|---|---|---|
| Theme Razor views compile | **Passed** | `dotnet build src/Presentation/Nop.Web` → EXIT 0, 0 warnings / 0 errors (precompiles `Themes/ModernStore/Views/**`) |
| `theme.json` is valid JSON, schema-exact | **Passed** | parsed with `JSON.parse`; keys match `ThemeDescriptor` |
| `theme.js` is valid JS | **Passed** | `node --check Content/js/theme.js` |
| `theme.js` RTL/regex logic behaves | **Passed** | node unit test: "(3)"→"3", "(٣)"→"٣", "(٠)"→zero, junk→no-op |
| CSS brace balance (design-system, atelier) | **Passed** | `{`/`}` counts equal (1593/1593, 1414/1414) |
| Dark palette unchanged after light-mode work | **Passed** | cascade-aware token resolver: resolved dark map diff IDENTICAL before/after |
| No theme file served from repo-root (docs/samples) | **Passed** | docs in `docs/`, samples in `_samples/` — not under `Themes/` |

## Functional integrity (by inspection)

| Check | Result | Evidence |
|---|---|---|
| Model binding / antiforgery preserved | **Inspected** | Audit diff of every `asp-for`/`asp-validation-for`/antiforgery across all theme views: zero dropped |
| AJAX cart/catalog/poll/notifications DOM hooks | **Inspected** | ids/selectors (`#flyout-cart`, `.cart-qty`, `#poll-block-*`, `#dialog-notifications-*`) retained |
| Store logo shows when configured | **Inspected** | `Logo` override reads `LogoModel.LogoPath`, falls back to wordmark |
| Review stars render | **Inspected** | `_ProductBox` emits `product-rating-box`/`.rating`; styled by `design-system.css:1810` |
| Mobile nav reachable without JS | **Inspected** | `.header-menu` has `id`/`tabindex`; `@media (scripting: none)` reveal |
| RTL price "Clear all" returns full range | **Inspected** | `theme.js` sets `[min,max]`; server clamps descending → fix removes descending input |

## Visual / runtime

The store now runs locally against the shared remote DB (`https://localhost:59579`,
Development, dev certificate). The storefront pages below were opened in a real headed
Chromium; checkout and anything that mutates the shared database were not.

| Check | Result | Evidence |
|---|---|---|
| Home, product and cart render as designed | **Passed** | live headed Chromium: `/` 200, `/heritage-field-38mm` 200, `/cart` 200, `Content-Language: ar-EG`, `dir="rtl"` |
| Dark/light toggle visually correct | **Passed** | live PDP: toggle switched `data-ms-theme` dark→light; bar background repainted to `rgba(255,255,255,0.97)` |
| Responsive layouts; no horizontal overflow | **Passed** | live at 1280 and 390: no page overflow; mobile buy-box, bar and CTA all inside the viewport |
| Category, account, checkout pages | **Not tested** | not opened in this pass |
| Add-to-cart, variants, filtering, sorting, checkout, payments | **Not tested** | clicking add-to-cart writes to the shared remote DB; not exercised |
| Contrast ratios pass AA in light mode | **Inspected** (computed), **not** screen-reader tested | ratios computed; axe/VO run not done |
| Screen-reader / keyboard flow | **Inspected** (ARIA present), **not** run | no AT test |

> To close the remaining runtime rows: click the checklist in
> [DEVELOPMENT.md](DEVELOPMENT.md#testing-checklist-manual). Do not point a disposable instance
> at your production DB for checkout tests.

## Richness pass — live-store verification

Run in a **headed** Chromium (not headless) against the store above: real wheel input,
RTL Arabic defaults, dev certificate ignored. 22/22 checks passed.

| Check | Result | Evidence |
|---|---|---|
| Home reveal under real wheel | **Passed** | all four bands reach `state=in`, `opacity=1`; no band was blank while occupying ≥25% of the viewport, sampling past the 560ms rise |
| PDP bar stays down at load (desktop + mobile) | **Passed** | desktop buy-box at 773–1009px in a 900px viewport; mobile buy-box starts at 1361px below an 844px fold — bar `hidden` in both |
| PDP bar rises after the buy-box is passed | **Passed** | desktop at scroll 1159, mobile at 1786: `hidden=false`, height 67px |
| Bar mirrors the Arabic page | **Passed** | title `Heritage Field 38mm`, price `38٬000٫00 ج.م.‏`, CTA `أضف للسلة` |
| Back-to-top clear above the bar | **Passed** | zero overlap, element at the button's centre is `ms-back-to-top-icon`, `bottom: 80px` |
| Bar yields at the footer | **Passed** | hidden at max scroll on both viewports |
| Spec ledger bidi on the Arabic PDP | **Passed** | source `38 mm brushed steel` renders in order (not `mm brushed steel 38`) and stays aligned to the key column |
| Mobile bar geometry | **Passed** | full 390px width, 46px CTA fully inside the viewport, no horizontal overflow |
| Console | **Passed** | no page or console errors on home, PDP or cart |
| Live fixture regressions | **Passed** | 50/50 component + 20/20 regression suites still green after the bar rewrite |
| Firefox / Safari | **Not tested** | only Chromium installed on the review machine |
| Screen reader | **Not tested** | no AT run |

## Richness pass — fixture-based browser verification

The cart cross-sell rail, spec ledger, sticky bar, scroll reveal and gallery zoom were
exercised in Chromium via a one-off Playwright suite. The fixture loads the real theme
cascade (`styles.css` / `styles.rtl.css` → `design-system.css` → `atelier.css`) and the
real `theme.js` against nop's cart, PDP and home markup. This is **not** a live-store run:
no database, no checkout, no payment. The harness lives outside the repo; there is no
build step or committed test runner.

| Check | Result | Evidence |
|---|---|---|
| Component suite | **Passed** | 50/50 — markup hooks, layout, proxy click, focus guard, reveal, zoom, RTL, mobile, reduced motion |
| Regression suite | **Passed** | 20/20 — back-to-top clearance at 1280/390/RTL, rail matrix 360–1440, reload mid-page, no-JS, print |
| AA contrast, dark and light | **Passed** | composited-background ratios: spec ledger 5.22–17.80, bar 8.07–18.94, cross-sell title 16.70–17.20 |
| Sticky bar proxy click | **Passed** | one bar click fires the real button's handler exactly once |
| Reload mid-page | **Passed** | reload at scrollY 2284 → both bands above the fold, `opacity: 1`, no blank view |
| No-JS / reduced motion | **Passed** | every `[data-at-reveal]` opacity 1; no state attribute; bar entrance animation `none` |
| Horizontal overflow | **Passed** | none at 360 / 390 / 639 / 640 / 768 / 1023 / 1024 / 1440 |
| Firefox / Safari | **Not tested** | only Chromium installed on the review machine |
| Screen reader | **Not tested** | no AT run |

## Known limitations (unchanged this pass, intentional)

- `preview.jpg` still the stock nop image (needs a real screenshot).
- Checkout `Opc*` step bodies, product-detail internals, and informational modules remain
  core-rendered and styled by the design system (deliberate — see ARCHITECTURE §6).
- `styles.css`/`styles.rtl.css` remain forked from upstream (re-sync on nop upgrade).
- Google Fonts is an external CDN dependency.
- Performance and security hardening were **out of scope** for this pass by request.

## Owner actions not performed here (git / secrets)
- Rotate the API key exposed via `.qoder/settings.local.json` (the folder is now gitignored and
  was never tracked).
- Review and commit the working-tree theme changes.

> Resolved since the earlier draft: the two core views (`Nop.Web/Views/Shared/_Header.cshtml`,
> `Nop.Web/Views/Home/Index.cshtml`) now match the upstream 5.00.2 source byte-for-byte; `_samples/`,
> the design-source archives and the nop source zip are gitignored; `.qoder/` is gitignored.
