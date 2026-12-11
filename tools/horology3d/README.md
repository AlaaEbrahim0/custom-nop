# Horology 3D stage — build source

The homepage's scroll-driven "exploded watch" band is a Three.js scene that is
**committed as a pre-built bundle**: the theme has no build step (its CSS is
hand-written and its `theme.js` is plain ES5), and the staging deploy publishes
`Themes/**` verbatim. So the source lives here, outside the served theme, and
only the artefact ships.

| | |
| --- | --- |
| Shipped bundle | `src/Presentation/Nop.Web/Themes/Horology/Content/js/horology-3d.min.js` (~850 KB minified, ~260 KB gzip) |
| Mount point | `[data-horology-3d]` in `Themes/Horology/Views/Home/Index.cshtml` |
| Styles | `.horology-stage` block at the end of `Themes/Horology/Content/css/horology.css` |
| Script registration | `Themes/Horology/Views/Shared/Head.cshtml`, homepage only, `ResourceLocation.Footer` |

## Provenance

Ported from the Google AI Studio export *"holology — fine mechanical horology"*
(`src/components/WatchScrollStage.tsx`, `src/three/watchAssembly.ts`,
`src/three/proceduralTextures.ts`, `src/utils/watchLogic.ts`). The React and
Tailwind shell was replaced by the theme's own Razor markup and CSS; the scene,
the scroll→explosion curve, the camera orbit, the software-WebGL fallbacks and
the disposal path are the export's.

`watchAssembly.ts`, `proceduralTextures.ts`, `watchLogic.ts` and `watches.ts` are
the export's files, unmodified apart from the import paths. `chapters.ts` is the
export's chapter copy for both store cultures (`en`, `ar`) — it lives in the
bundle so no locale resources are needed; the Razor markup carries English text
as the no-JS fallback. `main.ts` is the port.

## Changes made for the storefront

- Mounts on `[data-horology-3d]` instead of a React ref; chapter copy, dots and
  the live region are read/written through `data-chapter-*` hooks.
- Scroll progress is measured against the *pinned* viewport
  (`section.height − sticky.height`), so the reassembly finishes while the stage
  is still pinned rather than after it has scrolled away.
- `touch-action: pan-y` on the canvas (OrbitControls forces `none`, which would
  trap vertical scrolling on phones over a 3-screen-tall band), and the camera
  returns to the scroll narrative 3 s after a manual orbit ends.
- Portrait framing is fitted, not fixed: the camera distance is derived from the
  watch's half-width plus the *exploded* stack's depth projected through the
  current azimuth, so the layers stay whole in the profile chapters (where a flat
  ×1.4 multiplier cropped them). The subject is also nudged down, out from under
  the copy card.
- Back/forward-cache safe: the stage tears down on `pagehide` and remounts on a
  persisted `pageshow`; the canvas mount is cleared before re-init.
- `prefers-reduced-motion` keeps the static assembly and snaps the explosion.

## Rebuilding

```sh
cd tools/horology3d
npm install          # three 0.187.0, vite 7, typescript 5.9
npm run build        # -> dist/horology-3d.js
```

Then replace the theme file, keeping the `/*! ... */` banner at the top of it
(the banner is what records the licence/provenance in the shipped artefact):

```sh
{ cat /tmp/banner.js; cat dist/horology-3d.js; } \
  > ../../src/Presentation/Nop.Web/Themes/Horology/Content/js/horology-3d.min.js
```

There is no test project for this code; verification is manual — load the home
page at 1440×900, 390×844 and with `dir="rtl"`, and step through the six
chapters.

## Known constraints

- WebGL is required for the 3D view. Without it (or when the GPU reports
  SwiftShader/llvmpipe) the bundle renders a reduced-fidelity scene; if context
  creation fails outright the section keeps its photo backdrop and the copy card,
  so it still reads as a hero. The class `horology-stage--no-webgl` marks that
  state.
- The band is ~3 screens of scroll (2.6 on phones). It is a homepage-only
  section, mounted below the hero and assurances, above the department mosaic.
