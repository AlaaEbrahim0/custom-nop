# Changelog

## [Unreleased] — homepage exploded-watch 3D stage

### Added
- **Homepage 3D stage** (`#anatomy`, below the assurances): the scroll-driven exploded
  watch from the Google AI Studio "Holology" export, ported to the theme. Three.js scene,
  six chapters, EN/AR copy, scroll-linked disassembly and reassembly, drag-to-orbit that
  hands the camera back to the narrative after 3 s, and `prefers-reduced-motion` support.
- `Themes/Horology/Content/js/horology-3d.min.js` — committed pre-built bundle (~850 KB,
  ~260 KB gzip, three.js included, no CDN). Registered homepage-only in `Head.cshtml`
  with `excludeFromBundle: true` so the rest of the footer does not wait on it, and
  named `.min.js` so `NopJsMinifier` passes it through instead of re-minifying ES2020.
- `tools/horology3d/` — build source (`main.ts` port + the export's `watchAssembly`,
  `proceduralTextures`, `watchLogic`, `watches`, `chapters`) and README with provenance
  and rebuild steps. Not shipped; `.dockerignore`d with the rest of `tools/`.
- `.horology-stage` styles at the end of `horology.css`, plus the copy-card, dots and
  progress primitives they use.

### Behaviour notes
- The section's tall scroll runway (`320vh`, `260vh` on phones) is only applied once a
  renderer has mounted (`horology-stage--webgl`); without JS or WebGL it is a single
  screen of archival photography with the same copy, so there is no empty scroll trap.
- Portrait viewports fit the camera to the exploded assembly (half-width plus the
  layer stack's depth projected through the current azimuth) and nudge the subject down,
  so neither the closed watch nor the separated layers are cropped; `dir="rtl"` mirrors
  the orbit target.
- Scroll progress is measured as `section height − viewport height` (the CSS sizes the
  section in viewport units), so progress 1 coincides with the moment the stage unpins and
  the reassembly completes while it is still pinned. Subtracting the sticky box instead
  overstated the travel by the header offset, which let the copy card slide under the
  header over the last stretch of the runway.
- bfcache-safe: tears down on `pagehide` and remounts on a persisted `pageshow`.

## [Unreleased] — upstream upgrade to nopCommerce 5.00.2 (2026-12-04)

Source tree replaced from upstream tag `release-5.00.2` (.NET 10, SDK 10.0.401). The
repository now tracks `nopSolutions/nopCommerce` as the `upstream` remote; `Horology`
and local tooling/docs were re-applied on top. Local DB was backed up to
`~/.local/state/nop-backups/pre-upgrade-4.90.8.bak`, then auto-migrated on first start
(80 migration rows; 465 products, 1,437 picture mappings, 588 spec mappings preserved).

### Changed — theme vs 5.00
- Removed overrides for features deleted upstream: `HomepageNews`, `HomepagePolls`,
  `PollBlock`, `_Poll`; their calls were removed from `Home/Index` and `_ColumnsTwo`.
- `_ViewImports.cshtml` re-synced with core (drops `Models.Boards/News/Polls`), plus
  `Nop.Services.Helpers` and `Nop.Services.Themes` for moved `IWebHelper`/`IThemeContext`.
- `Customer/Info` drops the removed signature fields; preferences now timezone-only.
- `SocialButtons` uses `XLink` (was `TwitterLink`) and drops the removed RSS/news link.
- Theme views now compile at build time (5.00 Razor build), so contract breaks surface in
  `dotnet build` instead of at runtime.
- `theme.json` PreviewText targets 5.00.

### Changed — infrastructure
- `global.json` → SDK `10.0.401`; `Dockerfile` → SDK/ASP.NET `10.0-alpine`; CI → `10.0.x`.
- Dev stack needs `wwwroot/images/3d/` in the existing images volume (5.00 ELF/3D static
  handler); fresh volumes get it from the image.
- `.dockerignore` excludes `.git/`, `catalog-import/`, `publish/`, `tools/`, `scripts/`,
  `docs/`, source zips and stitch assets.

### Kept from 4.90
- Frontend performance pass, WebP catalog images (`PictureBinary`, MIME `image/webp`),
  Horology identity, RTL, all preserved nop form/AJAX/widget contracts.

## [2026-12-10] — complete Arabic (RTL) localization

The storefront is now fully Arabic with no hardcoded English in the theme, and no
language-specific code in the views. Verified by crawling 21 public and 8
authenticated pages for raw resource keys: **0 found**.

### Added — translation data
- `scripts/localization/ar-EG.nopres.xml` — 2,615 locale string resources in nop's
  native language-pack format (admin-importable). Covers all 2,484 public nop keys
  plus 129 theme keys (136 call sites).
- `scripts/localization/ar-eg-resources.sql` — the same pack as idempotent SQL,
  generated from the XML, for seeding a fresh database in one command.
- `scripts/localization/ar-eg-localized-entities.sql` — 348 `LocalizedProperty`
  rows for record names the pack cannot reach: 249 countries, 27 governorates,
  20 menu items, 15 topic titles/bodies, 12 currencies, 5 menus, 4 store
  title/description fields, plus categories, delivery dates, availability ranges,
  shipping methods and return reasons/actions.
- `scripts/localization/ar-eg-message-templates.sql` — 108 rows localizing all 54
  active email templates (subject + body). Tokens (`%Order.OrderNumber%`),
  `%if (...) … endif%` control flow and HTML are preserved verbatim; verified by
  diffing token and tag multisets against the English originals.
- `scripts/localization/en-horology-resources.sql` — the 129 theme keys in English.
  Required, not optional: moving the theme's copy into `@T()` means *every*
  published language must define those keys, or the English storefront renders
  them raw. Caught by crawling the English storefront, which had 41–58 raw keys
  per page before this file existed.

### Fixed — nop architecture compatibility
Three defects found by auditing the localization against nop's own code rather
than assuming it was fine:

- **Pack moved out of `App_Data/Localization/`.** nop's installer
  (`InstallLanguagesAsync`) imports *every* `*.nopres.xml` in that folder into the
  **default** language. `ar-EG.nopres.xml` sitting there would have been imported
  as English on a fresh install. It now lives in `scripts/localization/` and is
  applied via Admin → Languages → Import.
- **Resource keys stored lowercase.** `LoadLocaleResourcesFromStream` calls
  `name.ToLowerInvariant()` and `GetResourceAsync` lowercases the lookup key, so
  nop's 7,832 built-in keys are all lowercase. The generated SQL wrote PascalCase,
  which only worked because this database's collation is case-insensitive. The SQL
  now lowercases on insert (and normalizes existing rows); the XML keeps PascalCase,
  matching nop's own shipped pack.
- **English theme keys were missing.** Covered above — this was a real regression
  introduced by the localization, not a pre-existing gap.

Note: the 856 pre-existing Arabic-language rows contained **English text** (zero
Arabic script), so the pack translates the full 2,484-key public corpus rather than
filling gaps in a partial translation.

### Changed — theme
- Removed the `bool Rtl` + `string L(en, ar)` bilingual helper from 14 views
  (113 hardcoded string pairs). Copy now goes through `@T("Horology.*")`, so it is
  editable in Admin → Languages instead of in Razor. Net −129 lines.
- Interpolated labels became format resources (`Horology.Catalog.IndexSummary.Objects`,
  `Horology.Product.Views`, `Horology.Catalog.DepartmentDescription`) so the count
  and its noun stay one translatable unit — Arabic word order differs from English.
- Localized the remaining bare English text nodes and a11y attributes found by a
  full sweep: product assurance strip, dossier eyebrow, homepage section eyebrows,
  carousel `aria-label`s, hero image `alt`, and `MPN`.
- Replaced nop's untranslated `Payment is not required` checkout placeholder with
  `Horology.Checkout.PaymentNotRequired`.

### Changed — RTL CSS
- Dropped 12 `direction: ltr` workarounds that existed only to prop up English
  copy. On Arabic they reversed the bidi run and parked terminal punctuation at the
  visual start of each line. Two remain, both for genuinely Latin/numeric runs
  (rating stars, prices/SKUs).
- Removed `letter-spacing` and `text-transform: uppercase` from RTL eyebrow rules —
  tracking splits Arabic cursive joins and the script has no case.
- Loosened Arabic display leading (`line-height` 1.02→1.32, 1.04→1.34) and dropped
  negative tracking on the auth headline; two-line Arabic headlines were colliding.

### Verified
- 0 raw resource keys across `/`, catalog, cart, login, register, contact, checkout
  and the 8 authenticated customer pages — in **both** Arabic and English.
- Theme keys symmetric across languages: 129 in each, 0 one-sided.
- All four SQL scripts re-run against the live DB produce identical row counts.
- Contact form submits and the queued email renders with an Arabic subject and body.
- Registration and login validation messages render in Arabic.
- `<html lang="ar" dir="rtl">` with no horizontal overflow (`scrollWidth ==
  clientWidth`). Remaining Latin text is brand/model names, SKUs and the language
  selector — product data, not UI.

## [2026-12-02] — frontend performance pass

First-load work: image bytes, font loading, lazy/decoding attributes, script parsing,
and homepage render cost. No markup contracts, ids, names, or widget zones changed.

### Changed — images
- **Hero and editorial images** now ship responsive WebP (640/960/1408 w) with
  `<picture>`, `srcset`/`sizes`, and the 121 KB hero / 169 KB bench JPEGs as fallbacks.
  At full width the hero drops to 60 KB and the bench to 100 KB. The hero is preloaded
  (`imagesrcset`/`imagesizes`), `fetchpriority="high"` and `decoding="async"`; the
  editorial image is lazy.
- **Department tiles** request 600 px pictures instead of 900 px.
- **Image attributes** added across theme views: `loading="lazy"`, `decoding="async"` on
  compare, order, cart/order-summary, flyout cart, wishlist, homepage categories, menu
  grid, and product cards.
- AVIF variants were generated but are **not served**: the theme static-file handler
  rejects the unknown `.avif` extension (`ServeUnknownFileTypes` is off), so the markup
  uses WebP only to avoid a 404 source.

### Changed — fonts
- Google Fonts request trimmed to the weights the sheets actually use; Cairo (the Arabic
  fallback) is now requested only on RTL stores.
- The font stylesheet loads without blocking first paint (`media="print"` +
  `onload`), with a `<noscript>` fallback. It is emitted via `Html.Raw` because
  WebOptimizer's `LinkTagHelper` otherwise rewrites it into a blocking link.

### Changed — homepage render cost
- The editorial release band no longer probes 48 products and prepares overview models
  for every available candidate. It reads 12 candidates, keeps four, and caches the
  chosen product ids per store (`IStaticCacheManager`); each render re-loads the four in
  one query.

### Changed — scripts
- `theme.js` now runs one rAF-throttled scroll handler for the sticky-menu shadow and
  the back-to-top button instead of two separate scroll listeners.
- The body-wide `MutationObserver` for quantity steppers is only attached on pages that
  contain a `input.qty-input`; catalog/search grids no longer pay for it.

### Known config levers (admin / hosting, not theme code)
- `CommonSettings.EnableHtmlMinification` is **off** in the installed database; enabling
  it (Admin → Settings → General → Minification) shrinks the ~70 KB homepage HTML.
- ASP.NET Core response compression does not compress over HTTPS by default
  (`EnableForHttps` is false); the CSS/JS bundles are Brotli-compressed by WebOptimizer,
  but the HTML document itself is sent uncompressed. Enable IIS/MonsterASP dynamic
  compression or a proxy-level Brotli layer to cover the HTML.

## [Unreleased] — stabilization pass

Stability/correctness fixes, light-mode completeness, de-branding cleanup, and a
storefront richness pass. No performance or security changes in this pass (explicitly out
of scope for this round).

### Added — storefront richness (CSS + progressive JS only)
- **Cart cross-sell rail**: `.cross-sells` gained its first rules in any sheet — editorial
  title, 4/3-column grid and a phone snap rail. Also suppresses the legacy `.item-grid::after`
  clearfix that was adding a phantom fifth track.
- **Specification ledger**: `.spec-value` styled for the first time; keys move off
  `--color-text-light` (below AA) to `--color-text-muted`, values use ink with tabular
  figures, and groups are separated by rules instead of the inherited zebra/slab. Measured
  5.22–17.80:1 across both themes. Values are `unicode-bidi: plaintext` so Latin
  measurements keep their order on the RTL store ("38 mm brushed steel" no longer renders
  as "mm brushed steel 38"), with the cell edge pinned so the ledger stays aligned.
- **Sticky purchase bar** on the product page. Built from the real buy-box, with a proxy CTA
  that forwards the click to nop's add-to-cart button — no duplicated ids, no form state, no
  new copy. Shows after the buy-box is scrolled past, hides at the footer, never hides
  while focused, and lifts the theme's back-to-top button clear of itself (it previously sat
  behind the bar's 44px corner and was unclickable on phones). Visibility is measured
  geometry rather than an intersection flag: on phones the gallery stacks above the buy-box,
  so the bar used to appear at page load before the product had been seen; a jump or
  restored scroll that crosses the buy-box without intersecting it now also raises it.
- **Scroll reveal** for home editorial bands and the PDP dossier/collateral. Opt-in
  `data-at-reveal`; only below-the-fold elements are armed, so there is no flash, and
  reduced-motion/no-JS leave everything visible.
- **Gallery zoom affordance**: cursor and corner magnifier keyed to the lightbox anchor, so
  it appears only when the picture actually enlarges.

### Fixed
- **RTL price filter "Clear all"** collapsed the catalogue to the single cheapest price and
  never recovered; a full reset is now the ascending `[min,max]` in both directions, with a
  slider-init guard so clearing can't abort the catalogue refresh.
- **Search autocomplete DOM-XSS**: result/"view all" links and thumbnails are built with DOM
  APIs + `URLSearchParams`; the raw query is never spliced into HTML or an `href`; the search
  URL is routed instead of hardcoded.
- **Store logo restored**: new `Logo` view-component override renders the admin-uploaded logo
  when configured, otherwise the Horology wordmark.
- **Mobile navigation works without JavaScript**: `.header-menu` carries `id="mobile-nav"` and
  a `@media (scripting: none)` reveal; previously it depended on `theme.js`.
- **Review stars restored** on the shared product card (shown when reviews exist).
- **Checkout side rail** derives its step numbers from the real checkout steps (respects the
  disable-billing-address option).
- **Breadcrumb** double separator removed for the product breadcrumb.
- **Footer block accordion** is scoped to the footer (no longer hijacks drawer headings).
- **`aria-expanded`** is kept in sync on every trigger of a drawer (not just the first).
- **Header count regex** handles Arabic-Indic digits (the RTL storefront no longer leaves
  `(٣)` unformatted).
- **Quantity stepper** buttons have accessible names and are no longer `aria-hidden` while
  focusable.
- **Light-mode contrast**: status colours (success/danger/warning/info) and accent are
  re-tuned in `horology.css` to meet WCAG AA as text on the ivory canvas. The resolved dark
  palette is unchanged (verified).

### Changed / de-branding
- **Homepage feature-category** is now a documented, editable slug constant (matched by slug,
  RTL/rename-safe) instead of a buried literal category name; hardcoded theme-name image paths
  use the working theme name.
- **Wordmark fallback finished**: a store with its own name no longer shows a stray
  `ATELIER`; the header, footer and auth panels use the shared `Logo` component.
- **`theme.json`** metadata corrected (removed the stale "Tailwind" / "built on DefaultClean"
  claims; declares nopCommerce 4.90, hand-written token CSS, Horology identity, RTL).
- **Demo assets and log moved out of the served theme**: the 20 orphan catalogue
  images + `SOURCES.txt` now live in `_samples/` (local only); the
  engineering log lives at the repo root (`Horology-ENGINEERING-LOG.md`). The theme folder
  no longer publicly serves them.
- Reverted an over-engineered attempt to move shared chrome primitives into the base sheet;
  the cascade remains `styles → design-system → horology` where `horology.css` owns the identity
  palette.

### Documentation
- Added this documentation set under `docs/horology/`.

### Known limitations (not changed)
- `preview.jpg` is still the stock nop image.
- Some heavy POST partials (checkout `Opc*` step bodies, product-detail internals) and
  low-traffic informational pages remain core-rendered and are styled by the design system
  rather than overridden — this is intentional to protect nopCommerce form/AJAX contracts.
- The base `styles.css` / `styles.rtl.css` remain forked from upstream (merge on nop upgrade).
- Google Fonts is an external CDN dependency.

### Owner actions required (not performed by tooling)
- Rotate the API key that was exposed via `.qoder/settings.local.json`. (`.qoder/` is now
  gitignored and was never tracked, so no untracking step remains.)
- Review and commit the working-tree theme changes.
