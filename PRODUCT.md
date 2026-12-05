# Product

<!-- impeccable:product-schema 1 -->

## Platform

web

## Users

**Primary: shoppers on a single luxury goods storefront** (confirmed 2026-06). They arrive to
browse and buy watches, leather goods, eyewear, and objets — high-consideration purchases
where the visitor evaluates craft, materials, provenance, and price before committing. They
are evaluating one brand, not comparing themes.

The storefront ships as the `ModernStore` theme, so a **secondary, non-primary audience** is
the store's own developer (largely the owner), who installs the theme and customizes it per
store. Their needs constrain how the code is built; they are not who the design persuades.

## Product Purpose

A production luxury-goods storefront on nopCommerce 5.00 that is **pre-launch and going live
for real** (confirmed 2026-06). It must carry a full commercial storefront — catalog,
product detail, cart, one-page checkout, account, RTL/Arabic — not a marketing demo.

Success means the store can open for real customers: every purchase path complete and
correct in both dark and light mode and in both LTR and RTL, with an identity distinctive
enough that the store does not read as stock nopCommerce.

## Positioning

**A luxury retail experience built directly on stock nopCommerce, with no build step and no
theme framework in between.** The storefront's craft is hand-authored CSS and Razor overrides
layered over the platform, so the visual identity is fully bespoke while every nopCommerce
commerce contract — forms, antiforgery, AJAX cart, checkout steps, plugin widget zones —
keeps working untouched. A neighboring store could copy the palette; it could not copy the
combination of bespoke editorial craft and unbroken platform upgrade compatibility without
the same hand-written three-layer architecture.

## Operating Context

- **Platform:** nopCommerce 5.00.2 on .NET 10, ASP.NET Core, Razor views and ViewComponents.
- **Theme resolution:** nop scans `Themes/<SystemName>/theme.json` at startup; themes override
  core views by matching relative path and fall back to core. There is no theme inheritance.
- **Styling:** three hand-written CSS layers loaded in cascade order — `styles(.rtl).css`
  (upstream base) → `design-system.css` (tokens + components) → `atelier.css` (identity).
  Load order is set in `Views/Shared/Head.cshtml` via `NopHtml.AppendCssFileParts`, which
  prepends, so the file registered last renders last and wins.
- **Token authority (resolved):** both sheets declare the same `:root` `--color-brand-*` ramp
  and ~102 other token names; `atelier.css` loads last and wins. `design-system.css`'s header now
  states this explicitly, so the rebrand instruction is to edit **`atelier.css`**, not the base
  sheet. The layering inversion is also real: `design-system.css` consumes `--at-*` primitives that
  `atelier.css` defines, so the base sheet cannot stand alone — acceptable while the identity layer
  always loads last, but worth fixing if a second identity is ever introduced.
- **Modes:** `<html data-ms-theme="dark|light">`, dark default, persisted in
  `localStorage['ms-theme']`, applied before first paint by an inline script.
- **Localization:** full RTL/Arabic support; logical properties, `[dir="rtl"]` rules, Cairo
  fallback font.
- **Runtime:** Docker Compose (web + SQL Server + Redis) for local dev; MonsterASP WebDeploy
  pipeline in `.github/` for deploys; `dotnet build` / `dotnet publish` only.
- **Content and catalog data** are entered through nopCommerce admin, not in the theme.

## Capabilities and Constraints

**Confirmed constraints (binding):**

- **No build step, hand-written CSS.** No Tailwind, Webpack, Gulp, generators, or CSS
  preprocessors. The Tailwind migration is fully removed: no build config, no `package.json`
  in the theme, and `theme.json`'s stale "Tailwind design system" description was already
  corrected. The only surviving mention is a comment in `atelier.css` noting the absence.
- **Developer-led per-store customization.** Rebranding means hand-editing the identity file's
  token block plus swapping assets and locale strings. No runtime theme builder, no admin
  settings system for design. In practice the block to edit is `atelier.css` — see the token
  authority problem under Operating Context, which is why the documented instruction to edit
  `design-system.css` does not work.
- **Dark-first identity with full RTL/Arabic.** Dark is the store's identity; light mode must
  be genuinely first-class, not an afterthought. Both modes and both directions are shipping
  requirements.
- **Upstream compatibility.** Never modify nopCommerce core. Theme overrides must preserve
  every form field, antiforgery token, and AJAX contract so nop upgrades stay viable.
- **Licensing/attribution.** nopCommerce Public License (AGPLv3 plus "Powered by nopCommerce"
  attribution); the footer's admin `HidePoweredByNopCommerce` gate must not be stripped.
  Demo-image provenance is recorded in
  `_samples/ModernStore-atelier-demo-content/catalog/SOURCES.txt` — but note it records source
  URLs only and grants no license.

**Capabilities in place:** 52 Razor view overrides (30 page views + 22 ViewComponent
partials across 19 overridden ViewComponents), mini-cart drawer, search overlay with
autocomplete, mobile nav drawer, one-page checkout, cart, catalog listing, editorial homepage,
review stars, logo component (admin logo or wordmark fallback).

**Open product decisions:**

- Store name, wordmark, and logo asset are **not decided**; the theme ships an "Obsidian
  Atelier" wordmark fallback (8 hardcoded occurrences across 5 views, plus a `Logo`
  component that prefers an admin-uploaded logo when one is configured). Separately, a
  measured **~85 multi-word hardcoded English copy literals** (~94 counting single-word
  labels) sit outside `@T()` — concentrated in `Home/Index.cshtml` (34), Register (9),
  OnePageCheckout (9) and Login (7) — and will render as mixed chrome on the Arabic
  storefront until moved to locale resources. The engineering log estimates "~110"; that
  figure predates the de-branding pass and the two counts use different methods, so treat
  ~85 as the current measurement rather than a target that was already hit.
- Real product photography and catalog copy are not yet available.
- Payment, shipping, and tax provider configuration is admin-side and not yet confirmed.
- `KuroNami` (Tokyo streetwear theme) exists untracked in `Themes/`. Its relationship to this
  store — experiment, or a second product — is undecided and out of scope here.

## Brand Commitments

- **Obsidian Atelier** is the committed visual identity for this store: dark-first, obsidian
  surfaces with a champagne/bronze accent ramp, Playfair Display display type, Inter prose,
  Plus Jakarta Sans labels, sharp architectural geometry. It is binding and to be preserved,
  not replaced, by refinement work.
- The identity descends from a Google Stitch design source (`stitch-design/obsidian_atelier/`)
  and is the current source of truth.
- Category world: haute horlogerie, leather goods, eyewear, objets — described as "the
  atelier," artisanal, editorial, exhibition-grade.

## Evidence on Hand

- **Real:** a working nopCommerce 5.00.2 storefront, the full theme implementation, and
  install/architecture/design-system documentation under `docs/modernstore/`.
- **Demo catalog imagery:** `_samples/ModernStore-atelier-demo-content/catalog/` holds 20
  images — 15 product shots and 5 department headers — generated for the design source (Google
  Stitch), each with its source URL and alt text in `SOURCES.txt`. These are **project-generated
  placeholders, not third-party stock photography and not photographs of real inventory** —
  future work must not present them as the store's actual products. Note that `SOURCES.txt`
  records provenance but carries no license grant.
- **Live in-theme imagery:** only `Content/images/atelier/atelier-hero.jpg` and
  `atelier-bench.jpg` are currently referenced by the theme.
- **Absences that must not be fabricated:** no testimonials, customer logos, press mentions,
  certifications, awards, material provenance claims, or delivery/returns policy exist. No
  real product specs, prices, or inventory.
- `docs/screenshots/` referenced by `README.md` does not exist yet.

## Product Principles

1. **The commerce path outranks the composition.** A beautiful storefront that loses a
   checkout step has failed; every editorial surface must leave the buy path intact.
2. **Platform contracts are inviolable.** Forms, antiforgery tokens, AJAX endpoints, and
   widget zones stay as nopCommerce defines them, whatever the visual layer does.
3. **Dark is the identity; light is a peer, never a fallback.** Every surface is designed and
   verified in both modes.
4. **Bilingual by construction.** RTL/Arabic is a first-class layout, not a mirrored
   afterthought; no Latin-only assumptions in logic or typography.
5. **The store's own assets are the only assets.** Placeholder and demo imagery must never be
   mistaken for real inventory; gaps are stated, not filled with invented claims.

## Accessibility & Inclusion

- AA contrast (≥4.5:1) is a shipping requirement for text in both dark and light modes,
  including status colors, which were retuned in the light mode for exactly this reason.
- **Measured against the tokens (computed, not screen-reader tested).** Passing on their
  intended surfaces: body text, headings, muted text, links, brand accents, and all four
  retuned status colors **on the flat canvas** (the ratios `DESIGN-SYSTEM.md` documents).
  Two token-level failures remain, plus one caveat — none are closed:
  - `--color-text-light` (#71717A dark / #85817A light) measures 3.05–3.88:1 on every surface
    in both modes, against 4.5 required — consumed at ~62 sites (SKUs, old prices, card
    descriptions, placeholders, utility links). Either the token darkens or its usages move
    to `--color-text-muted`.
  - Status colors were retuned **on the canvas only**, but they are also painted on their own
    14% tint wash, where dark danger lands at 4.38:1 (error blocks on `--color-bg`), light
    success at 4.26:1 and light warning at 3.89:1. The documented ratios do not cover these
    surfaces.
  - Treat the documented AA contract as applying to the specific surface each ratio was
    computed on; it has not been verified per-composite-surface across the theme.
- Keyboard access and announced state are required on custom interaction surfaces: drawers,
  overlays, quantity steppers, and accordions carry `aria-expanded`/`aria-label` and move
  focus on open.
- The storefront must work without JavaScript for primary navigation and content.
- Arabic/RTL users are a first-class audience (see Product Principles).
