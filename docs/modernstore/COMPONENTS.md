# Components

The reusable building blocks. Each view-component override lives at
`Views/Shared/Components/<Name>/Default.cshtml` and is resolved automatically by nop's theme
view engine. Shared partials live under `Views/Shared/`.

To **replace** a component, edit its file in place. To **add** a component, create a nop
view component (C#, in a plugin or the web project) and add your `Default.cshtml` here — the
theme will pick it up by folder name.

## View components (19)

| Component | What it renders | Key hooks to preserve |
|---|---|---|
| `Logo` | Brand: admin logo if set, else the Atelier wordmark. | `LogoModel.LogoPath`, `StoreName`. Falls back to the wordmark when no logo uploaded. |
| `HeaderLinks` | Cart/wishlist/account links + the AJAX-cart init. | Cart selectors passed to `AjaxCart.init`; `#topcartlink`; `cart-qty`/`wishlist-qty`. |
| `FlyoutShoppingCart` | The slide-out mini cart. | `#flyout-cart` (core's AJAX `replaceWith` destroys/rebuilds it). |
| `MainMenu` (`Default`, `_MenuItem`, `.List`, `.Grid`) | Primary navigation. | `public.menu.js` contract: `.menu__item-toggle` is a direct child of `.menu__item`. |
| `FooterMenu` | Footer link columns. | `mainMenu.init` invocation; absolute `_FooterItem` partial path. |
| `CategoryNavigation` | Sidebar category tree with disclosure. | `data-at-category-toggle`, `aria-controls`/`aria-expanded`, sublist ids. |
| `CustomerNavigation` | Account sidebar / mobile sheet. | `.block`/`.title`/`.listbox`; drawer trigger. |
| `SearchBox` | Header/overlay search + autocomplete. | `#small-search-box-form`, `#small-searchterms`, `appendTo: '.search-box'`, jQuery UI autocomplete. Autocomplete builds result nodes with DOM APIs (no HTML injection). |
| `Footer` | Footer bands, social, newsletter, legal, powered-by. | Newsletter component, social buttons, `HidePoweredByNopCommerce`, theme selector, Footer widget zone. |
| `SocialButtons` | Social icon links. | Platform links/classes. |
| `EuCookieLaw` | Cookie consent. | Consent cookie + close hooks. |
| `PollBlock` | Homepage poll section chrome; the poll itself is the `_Poll` partial. | Keeps `section.block.block-poll`, `.title`, `.listbox` and the single `Html.PartialAsync("_Poll", Model)` call; the AJAX vote replaces `#poll-block-{Id}` inside `_Poll`, so this wrapper must not carry that id. |
| `OrderSummary` | **Cart/order line items + totals trigger.** | Quantity inputs `itemquantity{Id}`, `updatecart`/`removefromcart`/`addtocart`, coupon/gift-card forms, estimate-shipping, checkout button, terms. |
| `OrderTotals` | Totals breakdown. | Core totals markup/ids. |
| `HomepageCategories`, `HomepageProducts`, `HomepageBestSellers`, `HomepageNews`, `HomepagePolls` | Homepage bands. | Each keeps its `Model.Count > 0` guard; empty bands collapse (see below). |

> `HomepageBestSellers` and the `HomepageText` topic block are **not invoked** by this
> theme's homepage (the editorial layout replaces them). Their overrides remain for stores
> that re-enable them.

## Shared partials

| File | Purpose | Notes |
|---|---|---|
| `_Root.cshtml` | Layout: `RenderBody` + BodyStart/ContentBefore/ContentAfter/BodyEnd widget zones, AdminHeaderLinks, Footer, EuCookieLaw. | Don't remove zones — plugins depend on them. |
| `_Header.cshtml` | Masthead: utility strip, wordmark, menu, search overlay, cart. | Invokes Logo/MainMenu/HeaderLinks; `id="mobile-nav"` on the menu (no-JS safe). |
| `_ColumnsTwo.cshtml` | Two-column page layout. | Category page suppresses some left blocks (see backlog). |
| `_ProductBox.cshtml` | The product card used by every listing/band. | Keeps add-to-cart/compare/wishlist hooks; review stars shown when reviews exist. |
| `_ProductBreadcrumb.cshtml` | Product breadcrumb. | Emits its own separators (`ms-crumb__sep`). |
| `_Notifications.cshtml` | Toast/notification + popups. | Keeps `#dialog-notifications-*`, `data-close`, bar-notification hooks. |
| `_Poll.cshtml` | Poll voting block. | Keeps vote ids, antiforgery, `POLL_VOTE` route. |

## Theme-added behaviours (CSS + JS)

A theme can override pages and view components but cannot register a new nop view
component, so the richness pass is delivered as CSS plus progressive `theme.js`
behaviours. They live in `atelier.css` §36–40 and are inert without JavaScript
unless noted.

| Behaviour | Where | What it does | Contract |
|---|---|---|---|
| Cart cross-sell rail | `atelier.css` §36 | Styles core `CrossSellProducts` output (`.product-grid.cross-sells`, title is `T("ShoppingCart.CrossSells")`): four tracks on desktop, three on tablet, a horizontal snap rail ≤640px. | Pure CSS, no markup change. Suppresses the legacy `.item-grid::after` clearfix — a pseudo-element is a grid item and was claiming a fifth track. |
| Specification ledger | `atelier.css` §37 | Muted keys, ink values, tabular figures, one rule per specification group, row hover. | Reads the core `_ProductSpecifications` cells `.spec-name` / `.spec-value` / `.spec-group-name`. Replaces the inherited zebra and group slab. Values use `unicode-bidi: plaintext` with a pinned edge: on an RTL page a Latin value that opens with a number ("38 mm brushed steel") otherwise reorders to "mm brushed steel 38". |
| Sticky purchase bar | `atelier.css` §38 + `initBuyBar()` | Fixed price/action row after the buy-box is scrolled past. | Built only when `.at-pdp__buybox` and a real `.add-to-cart-button` exist. The CTA forwards `click()` to the core button, so the AJAX route, quantity field and forced redirect stay intact. Title, price and label are copied from the page — no new copy. Visibility is measured geometry (rAF-throttled on scroll/resize/load), not intersection: on phones the gallery stacks above the buy-box, so "off-screen" alone must not raise the bar before the shopper has seen the product, and a jump or restored scroll that crosses the buy-box without intersecting it must still raise it. Hides at the footer and never while it holds focus. Z-index 350 keeps it under drawers (400/500) and the consent bar (600), so the one-time consent bar covers it until accepted; while shown it lifts `.ms-back-to-top` clear of itself. |
| Scroll reveal | `atelier.css` §39 + `initReveal()` | Fades/rises `[data-at-reveal]` bands as they enter the viewport. | Opt-in attribute; only elements below the fold at init are armed, so there is no flash on load or reload. Reduced motion and no-JS leave content visible. Applied to the home editorial bands and the PDP dossier/collateral. |
| Gallery zoom affordance | `atelier.css` §40 | `zoom-in` cursor and a corner magnifier badge on the lightbox picture. | Keyed to `:has(> a[id^="main-product-img-lightbox-anchor"])`; multi-picture galleries render no lightbox anchor, so the affordance never lies. Glyph is a light SVG because product photography keeps dark overlays in both themes. |

## Page shells

`Views/{Home,Catalog,Product,Customer,Checkout,Order,ShoppingCart,ReturnRequest}/*.cshtml`
override the matching core pages. They preserve every `asp-for`/`asp-validation-for`,
antiforgery token, element id and widget zone from core. `Checkout/OnePageCheckout.cshtml`
additionally derives its side "protocol" rail from the real checkout steps.

## Empty / loading / error states

- Listing empty state: `_ProductsInGridOrLines.cshtml` (`ms-empty`).
- Cart/wishlist/compare/orders empty states are component-specific.
- Homepage bands self-collapse when their data is empty via
  `atelier.css: .at-journal:not(:has(*)) { display:none }` (same for `.at-poll`,
  `.at-bestsellers`, `.at-departments`).

## Third-party assets

- **Fonts:** Google Fonts (SIL OFL 1.1) loaded from CDN — Playfair Display, Inter, Plus
  Jakarta Sans, Cairo.
- **Icons:** inline SVG throughout (no icon-font dependency).
- **UI icons:** the PNGs in `Content/images/` are nopCommerce's stock set.
- **Demo imagery:** the Atelier hero/editorial JPEGs are the store identity art. AI-generated
  catalog demo shots and their provenance manifest were moved out of the shipped theme to
  `_samples/ModernStore-atelier-demo-content/catalog/` (they are not referenced by the theme).

## Adding a new reusable component — convention

1. Give it a scoped class prefix (`ms-` for structural, `at-` for identity/editorial).
2. Build it from tokens, not raw values.
3. Keep all nop hooks (ids/names/AJAX attributes) if it wraps commerce behaviour.
4. Provide an empty state; don't render a styled band with no content.
5. Test both `data-ms-theme` modes and RTL.
