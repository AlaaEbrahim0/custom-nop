# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

A customized **nopCommerce 5.00.2** storefront: .NET 10 / ASP.NET Core / Razor, SQL Server
(Redis optional). The product is the **Horology** theme, a watch-house storefront, layered
on unmodified nopCommerce. It is the only theme customers can see.

Upstream nopCommerce is vendored under `src/Libraries`, non-theme `src/Presentation`, and
`src/Plugins`. **Never edit upstream** — all customization lives in
`src/Presentation/Nop.Web/Themes/Horology/`.

`README.md` is the human overview; `docs/horology/` is the accurate theme documentation.
`PRODUCT.md` holds binding product/design constraints for UI work.

## Commands

```bash
# Build — full solution REQUIRED: each plugin writes to Nop.Web/Plugins/<Name>
dotnet restore src/NopCommerce.sln
dotnet build src/NopCommerce.sln -c Release

# Razor syntax check for theme views (they are also runtime-compiled)
dotnet build src/Presentation/Nop.Web/Nop.Web.csproj

# Tests — upstream NUnit + SQLite in-memory; CI does NOT run them
dotnet test src/NopCommerce.sln
dotnet test src/Tests/Nop.Tests/Nop.Tests.csproj --filter "FullyQualifiedName~CommonHelperTests"

# Run (launchSettings: https://localhost:59579, http://localhost:59580, Development)
dotnet run --project src/Presentation/Nop.Web

# Docker dev stack: web :8080, SQL Server 2022 host :1434, Redis; installer on first visit
docker compose -f docker-compose.dev.yml up --build -d

# Theme checks (no build step); clear WebOptimizer cache after CSS edits
node --check src/Presentation/Nop.Web/Themes/Horology/Content/js/theme.js
rm -rf src/Presentation/Nop.Web/wwwroot/bundles/*
```

- SDK pinned `10.0.401` (rollForward latestFeature) in the **root `global.json` only**. On this
  machine the SDK on `PATH` is 9.x, so invoke the 10.x install explicitly:
  `DOTNET_ROOT=$HOME/.dotnet PATH=$HOME/.dotnet:$PATH dotnet build ...`.
- `npm run build` in `Nop.Web` is nop's **app-wide** asset pipeline (copies `lib_npm`), not a
  theme build — never run it to change theme styling.
- XERJ (from `AGENTS.md`): `xerj def "<symbol>" --prefix nopcommerce`,
  `xerj search "<words>" --prefix nopcommerce`; send `xerj feedback` after use. The xerj MCP
  server is disabled in `.claude/settings.local.json`; use the CLI.

## Architecture (big picture)

- **Solution shape:** 33 projects — `Nop.Core`/`Nop.Data`/`Nop.Services`, `Nop.Web.Framework`,
  `Nop.Web`, 27 plugins, `Nop.Tests`.
- **Theme resolution:** folder name must equal `theme.json` `SystemName`; nop discovers themes
  only at **startup**; a theme overrides a core view by the *same relative path* under `Views/`,
  with **no inheritance** (missing views fall back to core).
- **CSS cascade (important):** `styles(.rtl).css` → `design-system.css` → `atelier.css`.
  `NopHtml.AppendCssFileParts` **inserts at index 0**, so `Views/Shared/Head.cshtml` registers the
  layers in **reverse**; the last-registered file wins. `atelier.css` is the **per-store identity
  / token authority** — editing `design-system.css` brand values has no visible effect.
- **Modes & direction:** dark default via `<html data-ms-theme>`, persisted in
  `localStorage['ms-theme']` and applied pre-paint; full RTL/Arabic via logical properties and a
  Cairo fallback.
- **Behaviour:** `Content/js/theme.js` is one dependency-free IIFE (drawers, qty steppers, filter
  chips, theme toggle, sticky buy bar, scroll reveal); AJAX-safe via delegated handlers +
  `MutationObserver`.
- **Install state:** `App_Data/appsettings.json` (gitignored) drives installer-vs-store; a missing
  or empty connection string sends the site to `/install`.
- **Deployment:** `.github/workflows/ci_cd_pipeline.yml` only — build job on ubuntu, then a
  Windows WebDeploy job to MonsterASP (win-x86, `UseAppHost=false`), gated by `workflow_dispatch`
  or repo var `AUTO_DEPLOY_MONSTERASP == 'true'`. Secrets `MONSTERASP_MSDEPLOY_PASSWORD`,
  `NOP_PRODUCTION_CONNECTION_STRING`; var `PRODUCTION_SITE_URL`.

## Conventions & traps

- **Never edit upstream core** (`Libraries/`, non-theme `Nop.Web/`, `Plugins/`); customize in the theme.
- **Preserve nop contracts** in view overrides: every `asp-for`/`asp-validation-for`, element
  `id`/`name`, `data-*` AJAX attribute, antiforgery token, and widget-zone call.
- **No build step** for theme CSS/JS: no Tailwind/Webpack/preprocessors; edit literal files.
- **Edit `atelier.css`** for brand tokens; structure in `design-system.css`; leave `styles.css` alone.
- After CSS edits clear `wwwroot/bundles/*`; **restart** after adding/renaming a theme folder.
- **RTL:** use logical properties (`margin-inline`, `inset-inline`); `[dir="rtl"]` only for
  direction-specific effects.
- **Keep dev files out of `Themes/**`** — nop publishes and serves the whole theme folder.
- **Tests** are upstream NUnit only; there is no committed visual harness — verify storefront
  flows manually (checklist in `docs/horology/DEVELOPMENT.md`).
- **Frontend work must honour `PRODUCT.md`:** dark-first Obsidian Atelier identity, AA contrast,
  full RTL, upgrade compatibility, no invented commerce claims.
- **Secrets:** `.env` and `App_Data/appsettings.json` are gitignored; never commit them.
- `Themes/KuroNami/` is an untracked, undecided second theme — out of scope.

## Document hierarchy

```
CLAUDE.md                       ← this file (Claude Code)
AGENTS.md / src/AGENTS.md       ← XERJ code-search notes
README.md                       ← human overview (partly stale)
PRODUCT.md                      ← product/design constraints (binding for UI)
docs/horology/               ← accurate theme docs (architecture, design system,
                                  components, customization, install, development,
                                  troubleshooting, verification)
Horology-ENGINEERING-LOG.md  ← internal decision/engineering history
```
