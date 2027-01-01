# Kante

*Paths in this document are relative to the repo root; `./build.sh` builds everything. This repo also holds Knust, Kante's spinoff for Kimai ([`kimai/knust/`](kimai/knust/README.md)), and the Kimai plugin UI kit ([`kimai/kit/`](kimai/kit/README.md)); [`agent.md`](agent.md) has the map. The overview page and the demo data live in [shrippen.github.io](https://github.com/shrippen/shrippen.github.io) (`overview/`, `demo/`), which also serves this repo's `docs/v1/` at `https://shrippen.github.io/v1/`.*

Shared design language for [shrippen](https://github.com/shrippen) projects, **one style for the web and for apps**: the same palette, type, shapes and roles on landing pages (CSS) and in Qt Quick / Kirigami apps and Plasma widgets (QML). The name is the signature shape: every box has its top-right corner cut (*Kante*, edge).

This document defines the **palette, typographic rules, icon style, landing-page layout and app foundation** that make the family feel cohesive. `tokens/palette.json` is the single source for both sides; see [Kante in apps](#kante-in-apps-qt-quick--kirigami).

Gruvbox-inspired, warm, dark-first.

> **Rule for every project.** The GUIs of all shrippen projects are generated from Kante, not inspired by it; a missing element is added to Kante first. Only the Kimai plugins are different: they use Knust, Kante's spinoff for Kimai. The rule text for the projects' `RULES.md` is in [`AGENT-RULE.md`](AGENT-RULE.md).

---

## Quick reference

| Token | Hex | Role |
|---|---|---|
| `bg-hard` | `#1d2021` | Code blocks |
| `bg0` | `#282828` | Widget and app background; pages use `bg-void` |
| `bg1` | `#3c3836` | Hairlines, elevated surfaces; cards on pages use `bg-panel` |
| `bg2` | `#504945` | Borders, dividers, subtle outlines |
| `fg0` | `#fbf1c7` | Primary heading text (sparingly) |
| `fg1` | `#ebdbb2` | Body text |
| `fg2` | `#d5c4a1` | Secondary / muted text |
| `fg3` | `#a89984` | Placeholder, disabled, footer |
| `accent` | `#e8dcc4` | Brand warm-cream (icon fills, hero emphasis) |
| `yellow` | `#fabd2f` | Brand, primary action, selection fill, score |
| `cyan` | `#5ccfc4` | Technical layer: focus, links, data, brackets, info (lines and text, never large fills) |
| `blue` | `#83a598` | Kept for existing assets; roles moved to `cyan` |
| `aqua` | `#8ec07c` | Success, confirm, online |
| `green` | `#b8bb26` | Positive diff, badges |
| `orange` | `#fe8019` | Warning (callout, banner, middle state) |
| `red` | `#fb4934` | Error, destructive, high priority |
| `purple` | `#d3869b` | Tags, categories, decorative |

Use the **neutral** variant (e.g. `#458588` instead of `#83a598`) when the bright version is too loud on dark surfaces. Use the **faded** variant for disabled / pressed states.

See [`tokens/`](tokens/) for CSS custom-properties, QML, and SVG exports.

---

## Palette philosophy

The palette is a **warm-shifted Gruvbox Dark** subset.

- **Background** is Gruvbox `dark0` (`#282828`), not pure black. `bg-hard` (`#1d2021`) is reserved for maximum-depth areas (hero gradients, code blocks).
- **Foreground** is Gruvbox `light1` (`#ebdbb2`) for body and `light0` (`#fbf1c7`) for headings. Never pure white.
- **Brand accent** is `#e8dcc4` — the cream tone already used in the Kurrent icon mark and badges. This is the family's signature: monochrome icon fills and version badges use it.
- **Primary action** is yellow (`--primary`), a fill with dark ink. In Plasma widgets the native `Kirigami.Theme.highlightColor` takes over.
- **Cyan** (`#5ccfc4`) is amber's counterpart and the only colour Kante adds to Gruvbox. Its lightness (59 %) matches yellow (58 %) and red (59 %). Yellow is surface and action, cyan is line, bracket, counter, link and focus. Rough proportion on a page: 80 % warm neutrals, up to 15 % yellow, up to 5 % cyan. Cyan never fills a large area and never glows.
- **One task per colour**, as roles in `tokens/variables.css`: `--primary` (yellow), `--focus`, `--link`, `--info`, `--hl` (cyan), `--warn` (orange), `--danger` (red), aqua for success, purple for tags. Components use the roles, not the colour names.

### Light theme ("Leinen")

Opt-in for apps (not landing pages) via `<html data-theme="light">`, defined in [`tokens/variables.src.css`](tokens/variables.src.css) (built into `tokens/variables.css`). Token names describe **roles, not lightness**: `--bg-void` is always the page ground, `--bg-panel` the cards, `--bg2` the borders, `--fg1` the body text. Switching the theme only swaps values.

| Token | Dark | Light | Role |
|---|---|---|---|
| `bg-void` | `#141312` | `#f0e9d6` | Page ground |
| `bg-panel` | `#2a2826` | `#f7f2e4` | Cards, panels |
| `bg1` | `#3c3836` | `#fbf8ee` | Elevated / fields |
| `bg-hard` | `#1d2021` | `#e6dec6` | Sunk areas, tracks |
| `bg2` | `#504945` | `#d3c8ac` | Borders |
| `fg1` | `#ebdbb2` | `#3c3836` | Body text |
| `fg2` | `#d5c4a1` | `#665c54` | Secondary text |
| `cyan` | `#5ccfc4` | `#0f6b66` | Focus, links, data |
| `primary` | `#fabd2f` | `#fabd2f` | Primary fill (ink `#141312` on both) |
| `aqua` | `#8ec07c` | `#3a6e4e` | Success, bars (Leinen until 2026-10-12 `#427b58`, 4.12:1; now 4.92:1 on the ground, 4.62:1 on sunken areas) |
| `yellow` | `#fabd2f` | `#8a5a00` | Score, warnings |
| `orange` | `#fe8019` | `#af3a03` | Active / highlight |
| `red` | `#fb4934` | `#9d0006` | Error |

The ground sits between Gruvbox `light0` (`#fbf1c7`, too yellow) and `#f5f1e8` (too bright); cards are one step lighter than the ground but never white. **Sand** (`#ebe3cf` ground, `#f4eedd` cards) is the darker alternative. Semantic colors are the darkened counterparts, so all text pairs reach WCAG AA. The role tokens `--field`, `--score` (yellow) and `--hl` (orange) follow the theme. Icon: on light grounds use a dark square (`#3c3836`) with the yellow marks.

### App components (`.tile`, `.stage`, `.band`, `.field`, `.pill`, `.dialog`, …)

Landing pages do not need them; apps do (used by the Kader companion UI). They follow the theme roles (`--field`, `--score`, `--hl`, `--scrim`; in QML also `KanteStyle.tagColor` for topics and tags and `KanteStyle.warningColor` for mild warnings), so they work in the dark default and in the light theme. Image stages stay dark in both themes on purpose (judging colour on a beige ground is misleading); in QML `KanteStyle.stageColor`. On the web such a surface takes the dark values from `--dark-<token>` (`--dark-bg0`, `--dark-fg1`, `--dark-scrim` …), which no theme re-sets, and sets the roles again (`--link`, `--danger-text`, `--warn` …); `.stage`, `.tile-img`, `.strip button` and `.hero-album` do that, `tools/check-tokens.py` checks it. Tiers (`data-tier`): green `--aqua`, yellow `--warn` (orange, since 1.13), red `--red`. Colour labels (`data-label="green|yellow|red|blue|purple"` on `.tile`, `.band`, `.strip button`, `.fact`, `.progress-bar > i`) show a named colour that is the data itself, e.g. Kader's groups, which become darktable / Lightroom colour labels: yellow stays yellow. Status is never colour alone. Behaviour (dragging, handles, locking) is the app's job.

### Local theme override rule

> Plasmoids **never hardcode** these hex values for interactive UI. Body text, highlight, selection, buttons, and scrollbars come from `Kirigami.Theme.*`. The shared palette is for **accent elements that survive a theme switch** — icon color fills, priority bands, project/label hashes, and the brand mark in the About/config header.

Landing pages, README badges, social-preview images, and documentation use the full shared palette directly.

> **Exception: the opt-in Kante style in apps.** When a widget or app offers Kante as a style and the user picks it, colours come from `KanteStyle` (`qml/Kante`), generated from the same tokens — never hardcoded in the app. The platform theme stays the default.

---

## Typography

| Context | Stack | Weight | Size guidance |
|---|---|---|---|
| Landing hero heading | `'Rajdhani', var(--font-sans)` | 700 | `--title-size`, by default `clamp(4.2rem, 16.4vw, 13.1rem)` |
| Section headings (h2) | `'Rajdhani', var(--font-sans)` | 700 | `1.6rem` |
| Feature card headings | `'Rajdhani', var(--font-sans)` | 700 | `1.75rem` |
| Body | System sans (`-apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Oxygen, Ubuntu, Cantarell, sans-serif`) | 400 | `1rem` / `16px`, line-height `1.6` |
| Code / commands | `'JetBrains Mono', 'Fira Code', 'Cascadia Code', Consolas, monospace` | 400 | `0.85rem` |
| Plasma widget | `Kirigami.Theme.defaultFont` | — | Let Plasma decide |

[Rajdhani](https://fonts.google.com/specimen/Rajdhani) is the shared heading typeface — squared, condensed, slightly futuristic. It loads via Google Fonts (`wght@500;600;700`) on landing pages. Body text stays on the system sans stack for readability and zero FOUT. Plasma widgets ignore Rajdhani entirely and use `Kirigami.Theme.defaultFont`.

---

## Icon language

All shrippen icons share these constraints:

| Rule | Detail |
|---|---|
| Viewbox | `0 0 24 24` (matches Breeze and most Plasma icon themes) |
| Fill color | `#E8DCC4` (accent cream) for the monochrome "mark" variant |
| Stroke | None for mark variants; if a bicolor icon is needed, stroke `currentColor` with `stroke-width="2"` and `stroke-linecap="round"` / `stroke-linejoin="round"` |
| Shape language | Rounded corners, soft geometry. No sharp 90° intersections unless depicting a clear UI metaphor (checkbox, grid). This is on purpose: **soft signs in hard frames**. Frames, boxes and buttons are sharp with the cut; the icons inside stay soft and make the style friendly. |
| Themed variant | A second SVG that uses `class="ColorScheme-Text"` + `fill="currentColor"` so Plasma icon themes recolor it |

The "mark" (cream on transparent) is for landing pages, social previews, and About sections. The themed variant is the panel/tray icon.

### Naming convention

```
icons/<project>-mark.svg     # fixed cream fill, for web & branding
icons/<project>.svg           # themed, for Plasma icon themes
```

---

## Landing page template

Every project landing page follows the same vertical rhythm:

```
┌──────────────────────────────┐
│ Nav                  EN | DE │
├──────────────┬───────────────┤
│ Project name │ Install box   │
│ Tagline      │ (yellow)      │
│              │ Screenshot    │
├──────────────┴───────────────┤
│   Feature grid (1–3 cols)    │
├──────────────────────────────┤
│   Prerequisites / How it     │
│   works (prose list)         │
├──────────────────────────────┤
│   Changelog (#changes, 1.17) │
├──────────────────────────────┤
│ Footer: logo · link columns  │
│ license · author · version   │
└──────────────────────────────┘
```

### Rule: website material lives in `docs/`

Every project keeps **all screenshots and other material used by its landing page in the `docs/` folder of its own repository**, next to `docs/index.html`. That includes a version of the logo:

```
<project>/docs/
├── index.html
├── icon.svg        ← logo, cream with a yellow accent; used in the nav and as favicon
├── icon-mono.svg   ← the same logo in one colour only (cream)
├── screenshot.jpg  ← screenshots, referenced with relative paths
└── social.png      ← optional social preview (og:image)
```

Every logo comes in two versions: `icon.svg` (cream with the yellow accent) and `icon-mono.svg` (a fully monochrome version, one colour). Recolour the mono file for light backgrounds or print. The pages are served from `docs/` on GitHub Pages, so pages never reference files outside it. If a project has no screenshot yet, the hero shows only the install box.

### CSS variables (shared)

Landing pages link `shrippen.css`, which carries the variables. Values: [`tokens/palette.json`](tokens/palette.json), built into [`tokens/variables.css`](tokens/variables.css).

| Token | Use on a landing page |
|---|---|
| `--bg-void` | Page, nav, footer; ink on yellow |
| `--bg-panel` | Cards and boxes |
| `--bg-hard` | Code blocks, key caps |
| `--bg1`, `--bg2` | Hairlines, borders, neutral top bars |
| `--fg0` | Headings |
| `--fg1` | Body text |
| `--fg2` | Tagline, card and section text |
| `--fg3` | Nav links, captions, footer |
| `--accent` | Project name in the nav, feature icons, version badge |
| `--primary`, `--yellow` | Primary action, install box, big figures |
| `--link`, `--info` | Links, default callout and feature bar |
| `--warn`, `--danger`, `--aqua` | Warning, error, success |

### Rules

- **Background**: `--bg-void` for the page, `--bg-panel` for cards, `--bg-hard` for code blocks.
- **Text**: `--fg1` body, `--fg0` headings, `--fg2` secondary, `--fg3` muted and footer.
- **Links**: `--link` (cyan). **Primary buttons**: `--primary` (yellow) with ink; hover one step lighter (`--yellow-hi`), pressed `--yellow-lo`.
- **Install box** (`.install-card`): `--yellow` with `--bg-void` ink, cut top-right and bottom-left; command in a `--bg-void` box, text `--yellow`; buttons `.btn-primary` / `.btn-ghost`.
- **Copy button**: `--bg-void` on the yellow, on success `--aqua` border and tick for 1.5 s.
- **Icons in feature cards**: inline SVG (`.feat-icon`, 24×24, stroke `currentColor`, `--accent`) — no emojis.
- **Feature grid**: `--bg-panel` cards, no border, 4 px top bar in the tier colour (`data-tier`; `blue` shows `--info`, cyan), `1.5rem` gap, `auto-fit minmax(300px, 1fr)`.
- **Screenshot**: cut corner, `1px --bg1` border, no shadow (`clip-path` would cut it off).
- **Badges**: shields.io with `labelColor=1c1c20` and value color `e8dcc4` (version), `5ccfc4` (tech tag), `a89984` (license); on pages prefer `.sticker`.
- **OG image**: dark card on `--bg-hard`, project icon centered, name below in `--fg0`, tagline in `--fg2`.
- **Width**: centred, `--max-w-wide` (`1280px`) with `--gutter` at the sides; text in `.section` stops at `--max-w` (`860px`).
- **No light mode** for landing pages (matches the dark-first palette). Apps may opt in to the Light theme above; Plasma widgets use whatever the user's Plasma theme provides.
- **Changelog**: every release adds an entry at the top of `#changes` (`.changelog`, 1.17), in every language of the page: a lead, the changes grouped as new, improved, fixed and note (and breaking), and a screenshot or diagram per visible change. Older entries go into `details.changelog-more`.
- **Mobile**: at ≤900px the hero is one column; at ≤640px the nav links hide (the language switch stays), the install box gets less padding and its command `0.75rem`. The feature grid drops to 1 column when two cards do not fit.

---

## Shape, sizes and motion (Kante 1.4)

| Rule | Detail |
|---|---|
| Heights | `--h-s` 32, `--h-m` 40, `--h-l` 48 px for every control (buttons, fields, tabs, segments); below that only `--h-xs` 24 (chips, pills, stickers, inline buttons, toast actions; `--h-s` on touch) and `--h-mark` 20 (counters, hint counts, the help "?") |
| Cut | `--chamfer` 16 px on surfaces, `--cut-m` 10 px on buttons, tiles, tabs, menus, `--cut-s` 6 px on small parts. A second cut bottom-left only on primary and danger buttons, the dialog and the install box. The shape is written once, as `--cut-shape` (and `--cut-shape-2` for two cuts) in `css/landing.css`: a surface sets `--cut` to its depth and takes `clip-path:var(--cut-shape)`; `tools/check-clip.py` tests every surface |
| Holes | Fields are sunk into the surface and stay rectangular, with a 2 px bottom edge; on focus the edge turns cyan and the field gets `--cyan-tint` |
| Bars | 4 px for state and tier on every surface and bar (edit bar, bulk bar), 2 px for lines, underlines and popups (menu, combo list, help), 1 px for borders |
| Focus | Cyan, 2 px. Outside with a small gap, or inside on cut shapes (`clip-path` cuts an outer ring). Tiles and linked cards show four cyan brackets |
| Markers | Square: pill dots are squares, the radio is a diamond. Round are only icons |
| Titles | `--title-s` (cards, rows, tiles, bars), `--title-m` (blocks, sheets, dialogs, login), `--title-l` (app page); Rajdhani 700 uppercase, `--title-track` |
| Tiers | `green` aqua, `yellow` = warning = `--warn` (orange), `red` danger, `blue`/`cyan` info. The same on every app element: tile, band, strip, progress, tier and hint card, timeline, launch counts, status, callout, toast. In an app yellow is never a warning: it is the primary action; a card or hint that is only emphasised (the main thing on a page, the main kind of hint) is `data-tier="primary"` on `.tier-card` / `.hint-card`. A colour that is the data itself (a colour label) is `data-label`, not a tier. Landing pages: `.feat` and `.fact` tiers are the priority-band rotation (red, yellow, blue), decoration without a state, so their yellow stays yellow |
| Chosen vs marked | **Yellow (`--primary`) is the chosen value of a control**: one of a few (tab, segment, page, radio, ring mark). **Cyan marks entries**: filters, multi-select, list rows, edit mode (mode bar, filter chips, chip pick, option cards, selected rows). Fills that mean "active" use `--primary` with `--on-primary`, never `--yellow` (`tools/check-tokens.py` fails on it) |
| One primary per view | At most one filled primary button per view or dialog. Actions repeated per list item (hint cards, rows) are outline or quiet buttons |
| Buttons | `.btn-accent` (primary), `.btn-outline`, `.btn-danger`, `.btn-data` (cyan, mono), `.btn-quiet`; `.btn-primary` / `.btn-ghost` inside the yellow box; sizes `.btn-sm` / `.btn-lg`, `.btn-icon`, `.btn-group`, `.is-busy` |

**Motion** is warm and mechanical, modelled on devices (keys, tubes, counters, tabs, lamps), never glitch. It lives in `css/motion.css` under `prefers-reduced-motion: no-preference`; entrances also need `html.motion`, which `shrippen.js` sets, so without the script nothing is hidden. Durations `--dur-fast` 120, `--dur` 200, `--dur-slow` 450 ms; easings `--ease-out`, `--ease-snap`. Motion that loops forever changes only `transform` or `opacity`, which the compositor runs; a moving pattern is a wider copy on a pseudo-element, shifted (`tools/check-motion.py`). In QML it moves one item, not a binding per child.

| Idea | Where | How |
|---|---|---|
| Cut grows (A01) | every `.btn` | automatic on hover |
| Stanze (A02) | a big action | wrap in `<span class="press">` |
| Brackets lock on (A03) | `.tile`, `a.feat` | automatic on keyboard focus |
| Scan (A04) | `.hero-shot`, `.showcase figure`, `.shots figure` | automatic when scrolled into view |
| Value changes (L1) | `[data-live]` text, or `Kante.tick(el, text)` | a cyan strip fades behind it, whole numbers count up |
| Fresh data (L2) | `[data-live-tile]` after an htmx swap, or `Kante.fresh(el)` | a 2 px cyan line runs along the **bottom** edge of the tile once |
| Stale data (L3) | `Kante.stale(el, true, "12 min")` (class `.is-stale`) | the tile dims, warning stripes sit on the **bottom** edge with the age above; a state, no motion |
| Edit mode (L4) | `Kante.edit(box, on)` (class `.is-editing`) on a grid of `.tile`, `.feat` or `[data-editable]` | tier bars turn cyan, brackets appear one after the other |
| Drop settles (L5) | `.is-picked`, `.drop-gap`, `.drop-cell`, then `Kante.settle(el, fromRect)` | the dropped element glides into its cell with a small overshoot |
| Segment display (A10) | `.progress-segs > i` (`.on` lights a segment, `--i` staggers them, `data-tier`) | automatic |
| Fold, menu, dialog | `.fold`, `.faq details`, `details.dropdown > .menu`, `.scrim > .dialog`, native `<dialog class="dialog">` | automatic; a fold needs `::details-content`, else it opens at once. A dialog put in anew (a swap inside an open scrim) rises again |
| Out and in | `Kante.leave(el)` removes a toast (slides out) or a row (fades), `Kante.leave(el, 'hide')` hides a `.scrim`; `Kante.enter(row)` right after inserting it | what stands around glides to its new place; `leave` returns a promise |
| Whole look changes | `Kante.wipe(function () { … })` around the switch of `data-theme` or `data-kante` | the new look moves in behind a 45° edge |
| Tab panel | `[role="tab"][aria-controls]` in `.tabs` | the panel comes from the side its tab lies on |
| Page to page | every page with `body > .nav` that links Kante, on the same origin | the nav stands, the rest changes (`@view-transition`, type `kante-page`) |
| Section being read | links to `#sections` in `.nav-links` | a line glides under the link, which gets `aria-current="location"`; shown without motion too |
| Menu wider than its row | `.nav-links` with `.lang` in it (every landing page), no `.menu` inside | above 640 px it scrolls in itself: the entry being read comes to the middle, the language switch stays in view at the end |
| Charts draw themselves | `svg.chart` in the page at load: `.line` and `.bar` | once, when scrolled into view; charts and data that come later stand at once |
| Small answers | `.copy-btn` (a tick), `.table` rows under the pointer (cyan stripe), `.progress-bar > i` (glides to its value), `aria-invalid="true"` and `.field-hint.is-error` (one nudge) | automatic |
| Title and headings | `.hero h1` is cut open once at load; `.section h2` has a line that grows in | automatic |
| Bar loads (A05) | `.feat` | automatic |
| Counter (A06) | `.fact b` with a number | automatic |
| Teleprinter (A07) | mono labels | add `data-type` |
| Hazard stripes run (A08) | `.banner`, `.btn.is-busy`, `.progress-bar.is-indeterminate` | automatic |
| Tube warms up (A09) | one button per page | wrap in `<span class="tube">` |
| Tab slides (A11) | `.tabs` with `role="tab"` | automatic |
| Toast slides in (A14) | `.toast`, remaining time `.toast-life` (`--life`) | automatic |
| Tick draws (A15) | `.check` with `.check-box` / `.check-dia` | automatic |
| Status lamp (A16) | `.pill[data-state="analyzing"]` breathes; `.led[data-rhythm="puls\|atem\|takt"]` | automatic |
| Cascade (A17) | `.features`, `.tiles` | automatic |
| Switch snaps (A18) | `.switch` | automatic |
| Card lifts the cut (A19) | a whole card as link: `a.feat` | automatic |
| Scroll meter (A20) | cyan line under `.nav` | automatic |
| Running light (A21) | a surface that is working | add `<span class="runner" aria-hidden="true"></span>` |
| Header snaps in (A22) | `.nav-brand` gets a yellow bar | automatic |

The component catalogue and the motion lab with every idea live in [`proposals/2026-09-stil/bauteile.html`](proposals/2026-09-stil/bauteile.html).

---

## Plasma widget rules

A Plasma widget follows the **user's Plasma theme by default**: surfaces, text, buttons, selection and scrollbars come from `Kirigami.Theme.*`, and the shared palette is only for brand elements:

| Element | Source |
|---|---|
| Project/label accent hashes | Deterministic HSL from key (same algorithm), `saturation: 0.62`, `lightness: 0.46` |
| Priority bands | Red / yellow-amber / blue at fixed HSL (see Kurrent `colors.js`) |
| Icon mark fill in About/header | `#E8DCC4` |
| Badge backgrounds (version label) | `#E8DCC4` on `#1c1c20` |
| `PluginMissing` / onboarding | Layout follows landing page install-card pattern (copy button, monospace command, link to GitHub) |

A widget may offer **Kante or Kante Light as opt-in styles** (a "Style: System / Kante / Kante Light" setting, System stays the default). Then it uses the QML module below: with System it looks exactly like a plain Plasma widget, with Kante it breaks with Breeze on purpose. Plasmai is the reference.

---

## Kante in apps (Qt Quick / Kirigami)

`qml/Kante` is the app side of Kante, taken from Plasmai (Plasma widget and Kirigami app for Android / Plasma Mobile). Copy the folder into the project (a Plasma Store package cannot use import paths) or add it to the app's qrc, then `import Kante` (or `import "Kante"`).

`qml/KantePlasma` holds the Plasma widget variants of the wrappers that sit on PlasmaComponents3 instead of QQC2 (`KantePlasmaButton`, `KantePlasmaToolButton`, `KantePlasmaHeading`). They import `"../Kante"`, so copy both folders side by side.

Import the module one way only in a project (all directory imports, or all `import Kante`): Qt registers a directory import and a module import as different types, and `KanteStyle` would exist twice.

```qml
import Kante

Binding { target: KanteStyle; property: "kind"; value: settings.visualStyle }   // 0 System, 1 Kante
KanteScope { target: root.contentItem }          // Kante colours for every Kirigami/QQC2 control below
KanteButton { text: i18n("Stop"); emphasis: KanteButton.Emphasis.Destructive }
QQC2.CheckBox { KanteCheckSkin { control: parent } }
QQC2.RadioButton { KanteCheckSkin { control: parent; shape: KanteCheckSkin.Shape.Radio } }
```

### An app's own palette

In Kante an app may bring its own colours: brightness, accent and tone. `KanteStyle.makePalette` derives every role from them; the components need no change.

```qml
Binding {
    target: KanteStyle
    property: "ownPalette"
    value: KanteStyle.makePalette(KanteStyle.Brightness.Dark, root.accent, "cool")   // null: Kante's own
}
```

| Input | Values |
|---|---|
| brightness | `KanteStyle.Brightness.Dark`, `.Light`; holds also against `preferDark` and `preferLight` |
| accent | a name of `KanteStyle.accentNames` (yellow, orange, red, violet, blue, turquoise, green), `"#rrggbb"` or any colour, e.g. a record cover's |
| tone | a name of `KanteStyle.toneNames` (warm, neutral, cool, green): the surfaces take its hue and keep Kante's luminance |

- Text, muted text, accent text, the ink on the accent, focus and selection read at 4.5:1 with any accent. Where a colour would not, its lightness moves (hue kept).
- The accent's fill stands at 3:1 on dark grounds. On light ones it follows Kante, whose yellow on Leinen has about 1.3:1 and dark ink on it: a yellow stays yellow, a fainter colour is darkened that far.
- Hover and pressed are seen against the fill, with a very bright accent too; only a few light pure yellows on dark grounds hardly change.
- On the stage, which stays dark, use `stageAccentColor`, `stageFocusColor` and `stagePrimaryColor` (with `…HoverColor`, `…PressedColor`, `…TextColor`): a navy accent is lifted there. Kante's stage components do.
- Signal colours, chart series, revision and strip colours, the stage and the text colours are Kante's. An unknown accent or tone keeps Kante's.
- Only Kante reads `ownPalette`; System and Kante Light take the platform's colours.
- A fade runs one derivation per frame (about 0.1 ms, `qml/perf/tst_owntheme_perf.qml`): animate the colour and bind `ownPalette` to it. Repainting what shows the accent costs more.
- A choice's swatch: `KanteStyle.makePalette(brightness, name, tone).accent`. For a surface that stays dark, take `Brightness.Dark`.

### Words and translations

Kante's built-in texts (labels, placeholders, what screen readers hear) are English, all in `qsTr()`.
German comes with the module: `i18n/kante_de.qm` (source `kante_de.ts`). Load it before the QML:

```cpp
QTranslator words;
if (QLocale().language() == QLocale::German && words.load("kante_de", "qml/Kante/i18n")) { app.installTranslator(&words); }
```

```python
words = QTranslator(app)
if QLocale().language() == QLocale.Language.German and words.load("kante_de", "qml/Kante/i18n"):
    app.installTranslator(words)
```

Ask for the language as above: `load(QLocale(), …)` goes through all languages of the system and
would show German to someone with English first and German second. The folder is the one of the
app's copy, `:/qt/qml/Kante/i18n` in a compiled module (see below; without
`qt_standard_project_setup(REQUIRES 6.5)` it is `:/Kante/i18n`).
An app overrides a text by setting its property (`playText: qsTr("Start")`), or brings another
language by loading its own `.qm` with the same contexts (the file names). A Plasma widget cannot
load a translator: it sets the properties with `i18n()`. `tools/build-words.sh` updates the files,
`tools/check-words.py` fails on a text without German.

**Text from outside:** components show text as it is, never as HTML (`KanteText`, `KanteLabel`; `tools/check-plain-text.py`). `KanteMessage.textFormat` and `KanteSectionLabel.textFormat` allow markup. Tool tips go through `KanteStyle.tipText()`. The label or placeholder that the app's style draws for a control guesses the format; `KantePlatformText { owner: control }` inside the control keeps it from reading markup (a picture in a button's text crashes Qt 6.12). Kante's controls have it, a `QQC2` control of the app's own needs it. In a `QQC2.ComboBox` of the app's own it belongs into the delegate; `KanteComboBox` has it. Checked with the styles Basic, Fusion and Material.

### Compile the module ahead of time

Add Kante to an app's build as a QML module, not as plain resources: `qt_add_resources` leaves every
file to be compiled at run time, on each first start after an install or update (on Android after
every update), until Qt's disk cache holds it. As a module, `qmlcachegen` compiles it at build time.
Measured (offscreen, Qt 6.12, 2026-12): Kante with Kirigami ready in 65 ms instead of 268 ms on a
cold start, each component compiled 2 to 10 times faster (`KanteDateField` 16 → 6 ms,
`KanteBassStaff` 17 → 3 ms). Creating components is as fast either way; a warm disk cache equals the
compiled module.

```cmake
# app/CMakeLists.txt; qml/Kante is the unchanged copy. The singletons come from its qmldir,
# each file keeps its name in the module (QT_RESOURCE_ALIAS).
set(KANTE_DIR qml/Kante)
file(GLOB KANTE_QML RELATIVE ${CMAKE_CURRENT_SOURCE_DIR} CONFIGURE_DEPENDS ${KANTE_DIR}/*.qml)
file(GLOB_RECURSE KANTE_RES RELATIVE ${CMAKE_CURRENT_SOURCE_DIR} CONFIGURE_DEPENDS ${KANTE_DIR}/fonts/* ${KANTE_DIR}/*.png ${KANTE_DIR}/*.qsb ${KANTE_DIR}/i18n/*.qm)
file(STRINGS ${KANTE_DIR}/qmldir KANTE_SINGLETONS REGEX "^singleton ")
foreach(line IN LISTS KANTE_SINGLETONS)
    string(REGEX REPLACE "^singleton [^ ]+ [^ ]+ " "" file "${line}")
    set_source_files_properties(${KANTE_DIR}/${file} PROPERTIES QT_QML_SINGLETON_TYPE TRUE)
endforeach()
foreach(f IN LISTS KANTE_QML KANTE_RES)
    string(REPLACE "${KANTE_DIR}/" "" alias "${f}")
    set_source_files_properties(${f} PROPERTIES QT_RESOURCE_ALIAS ${alias})
endforeach()
qt_add_library(kante STATIC)
qt_add_qml_module(kante URI Kante VERSION 1.0 QML_FILES ${KANTE_QML} RESOURCES ${KANTE_RES}
    OUTPUT_DIRECTORY ${CMAKE_CURRENT_BINARY_DIR}/Kante NO_LINT IMPORTS org.kde.kirigami)
target_link_libraries(app PRIVATE kanteplugin)   # static: Q_IMPORT_QML_PLUGIN(KantePlugin) in main.cpp
```

This replaces the `qt_add_resources` of `qml/Kante`. A Plasma widget has no build step and keeps the copied folder.

### Stepped corners

`KanteStyle.corners: KanteStyle.Corners.Stepped` ends every cut surface as a pixel stair instead of the slant, for an app whose pictures are pixel art; set it once, `Cut` is the default. All four corners go in by two steps of `KanteStyle.cornerStep` (4 px at a grid unit of 18), one step on a surface lower than 32 px; tabs step only their upper corners. The edges are whole pixels without antialiasing. Accent bar, border, focus ring, running light and the frames of a hovered, selected or picked tile follow the stair; the hover lift of a link card stays, the cut does not grow. Sizes and click areas are the same, with three exceptions: a menu or combo list with little padding gets up to two steps more above and below (`KantePopupSkin`), a tile's picture stands one step in from the sides, and a very small speech bubble is a little larger, as its tail starts clear of the corner stair. Controls step too: fields (text, area, combo, spin, date, time, search, tag picker), `KanteSegmented` (the end fills follow), chips, `KanteMessage` and the steps of `KanteSteps` with their frames; a field's bottom edge and a side or top bar end between the stairs. Still square: everything in System; check boxes, the sign of a step, a compact chip, `KanteCommandBox`, an empty state without a bar; the focus brackets of tiles and steps (`KanteBrackets`), which stand on the corners; the left edge bar of a `KantePath` node. A component with its own shape takes it from `KanteOutline.points`; what an app lays along a card's edge stays inside with `KanteOutline.reach`. Apps only: the web keeps the slant.

### Components

One entry per component: what it does today. Version history: [`CHANGELOG.md`](CHANGELOG.md). Catalogue pages with shots: [`proposals/`](proposals/). Gallery: `qml -I qml qml/demo/Gallery.qml`. In the Web column, "–" means no web counterpart; in QML, classes in brackets are not needed.

#### Shared behaviour

- **Three kinds.** Components drawn by Kante follow the `KanteStyle` roles in every kind; in System they have the platform's colours, no cuts and no motion. Wrappers and skins show the platform control in System; in Kante it is square, uppercase Rajdhani, with sunken fields and an accent-filled primary.
- **Fonts** in `fonts/`: Rajdhani 600/700 and JetBrains Mono 400/500 (SIL OFL), loaded by `KanteStyle`, never installed.
- **Sizes and marks.** Controls are 32 / 40 / 48 px high, bars 4 px, keyboard focus is cyan (`focusColor`, web `--focus`). Sizes follow `KanteStyle.unit` and the font.
- **Motion** follows `KanteStyle.motion` (bind it to the app's animation setting) and the platform's speed; `KanteStyle.animate` is false in System. On the web it sits under `prefers-reduced-motion: no-preference`.
- **Colour is never the only sign** of a state: shapes, words or patterns carry it too.
- **Presentational** components take data through properties and report actions as signals; the app stores the state.
- **Words** in quotes below are built-in English defaults or properties an app sets (see [Words and translations](#words-and-translations)).
- **New elements** are done when they look right in dark, Leinen, Kante Light and Gold at 1200 and 390 px (`tools/specimen.html`; `tools/shoot-specimen.py` writes `dist/specimen/`, with `$KANTE_PY` or the shrippen.github.io demo venv).
- **Not built:** pie charts (use stacked or segment bars). Not in QML: the sliding nav brand bar and web-only page parts (nav, footer, showcase, FAQ, code, flow).

#### KanteStyle roles

`KanteStyle` is the singleton with all colour, font and shape roles. `kind` System and KanteLight forward `Kirigami.Theme` colours; Kante reads `KantePalette` (dark, or "Leinen" when the platform theme is light). `preferDark` forces dark (e.g. Android Material Dark), `preferLight` forces Leinen (e.g. an app's style setting); `preferDark` wins. `corners`: `Cut` (default) or `Stepped`, see [Stepped corners](#stepped-corners). The role table for web and app is under [Web ↔ app](#web--app).

| Role | What it is |
|---|---|
| Accent and state | `focusColor` and `infoColor` are cyan; `selectionColor` grounds a selected row or focused field; `accentHoverColor` / `accentPressedColor` step the primary fill; `onStateColor` is text on a state fill. Leinen has the yellow primary fill (ink `#141312`) too. `accentTextColor` is lifted until it reads at 4.5:1 off Kante (`readable(c, bg, ratio)`, `contrastOf()`) |
| Primary | `primaryColor`, `primaryHoverColor`, `primaryPressedColor`, `primaryTextColor`: in Kante the accent; elsewhere the platform highlight moved in lightness until its label reads at 4.5:1 |
| Shape and sizes | `chamfer`, `chamferSmall`, `cutSmall`, `cornerStep`, `heightSmall` / `heightMedium` / `heightLarge`, `unit(px)` |
| Edges | `controlFrameColor` (text at 60 %, 3:1 or more) for unfilled controls and marks; `frameColor`, `ruleColor` for decoration. `scrimColor` behind sheets |
| Lines (`--line-border` … `--line-hatch`) | `borderWidth` 1, `lineWidth` 2 (today, picked day, now line, underline), `edgeWidth` 3 (colour edge of an entry) with `edgeRadius` (0 in Kante, else 1), `hatchStep` 6, `dashPattern` [6, 4] |
| Marks | `markerSize` / `markerRadius` (day dots, legend keys; square in Kante, else round), `meterHeight` / `meterRadius`, `swatchSize` |
| Tints (`--level-wash` 6 %, `-fill` 12 %, `-strong` 22 %, `-edge` 40 %) | `washLevel`, `fillLevel`, `strongFillLevel`, `edgeLevel`, used as `tint(colour, level)` on a data or tone colour; steps `tint1Color`, `tint2Color`, `tintHighlightColor`, `tintHighlight2Color`, `tintWarnColor` (web `--tint-1/-2/-hl/-hl-2/-warn`) for hover, drop targets, selection |
| Opacities | `doneOpacity` 0.6 (`--level-done`: completed), `dimOpacity` 0.5 (`--level-dim`: out of range, minor) |
| Calendar sizes | `minuteHeight` (an hour is 1.5 grid units), `calendarEntryHeight` |
| Data colours | `dataColor(i)` (`--d1…--d6`, chart order); `levelColor(level, count, base)` for levels 0..`count` (0 sunken, then `base` in opacity steps); `paper` / `--paper`, `--on-paper`; `mapMarkerColor`, `mapRouteColor`, `entityFallbackColor` (`--map-marker`, `--map-route`, `--entity-fallback`); `daylightColor`, `sunColor`, `moonColor`, `workBandColor` |
| Labels | `labelColor(name)`, names in `labels` (red, orange, yellow, green, cyan, blue, purple); web `data-label` on `.tile`, `.band`, `.strip button`, `.fact`, `.progress-bar > i`. Palette roles `labelRed` … `labelPurple`, `revisionWhite` … `revisionCherry`, `stripIntDay` … `stripExtNight`. Data, so the colour stays in System and Kante Light. Name the label beside the colour. `stageLabelColor(name)` gives the dark theme's colour on stages (web `.stage` restores them) |
| Revision colours | `revisions` (order of screenplay revision pages), `revisionColor(name)`; web `data-revision="white\|blue\|pink\|yellow\|green\|goldenrod\|buff\|salmon\|cherry"`, `--rev-<name>`. 3:1 or more on app grounds and web backgrounds except `bg2`; `.stage` and `.strip button` use the dark values. Name the revision beside the colour |
| Stripboard colours | `strips`, `stripColor(name)`, `stripInk`, `stripInkDim`; web `data-strip="int-day\|ext-day\|int-night\|ext-night"`, `--strip-<name>`, `--strip-ink`, `--strip-ink-dim`. Write INT/EXT and day/night on every strip and part strips by a line or gap: white has no edge on a light ground |
| String colours | `stringPalettes` ("kante", "mono", "bright"), `stringPalette` (set once), `stringColor(s, preset)` (0 = lowest string, repeats after six), `stringColors(count, preset)`, `kanteStrings`. "kante" comes from the palette (`string0`..`string5`), 4.5:1 on light grounds |
| Stage | `stageColor` (`#282828`) and `stageTextColor`: monitors, previews, image stages; dark and opaque in every kind and scheme, because colour is judged there (web `.stage`). Accent, focus and primary action on it: `stageAccentColor`, `stageFocusColor`, `stagePrimary…` (QML; in Kante lifted where the theme's colour would sink, e.g. Leinen's focus ring) |
| False colour and exposure | `falseColor(level)` 0..4 with `falseColorInk`; `exposureColor(name)` (`purple`, `blue`, `teal`, `green`, `darkGrey`, `lightGrey`, `pink`, `straw`, `yellow`, `orange`, `red`; else `stageTextColor`), `exposureInk(name)`, `pictureInk(ground)`; `scopeColor(name)`; the same in every theme |
| Glass | `glassColor`, `glassDenseColor`, `glassBlur` 48 for `KanteGlassPanel` |
| Opaque surfaces | `opaqueSurfaces: true` gives `dialogColor` alpha 1 (dialogs, toasts, popups, sheets, floating cards), for phones in daylight; set once at start. Glass stays translucent |
| Fonts | `defaultFont`, `smallFont` (never larger than the default; 85 % if the theme reports so), `headingFont(size)`, `titleFont`, `labelFont()`, `monoFont(size, bold)`, `fontPixels(font)` |
| Japanese | `japaneseFamilies`, `japaneseFamily` (first installed), `japaneseFont(base)`, `studyFont(base)` (`studyScale` 1.35, for text being studied). Use it for Japanese in separate `Text` pieces, else fallback may pick Chinese glyph forms |
| Capitals | `caps(text, font)` writes ß as SS in capital fonts (Qt leaves ß, which reads as B). Display only |
| Popups | `popupPlace(anchor, w, h, above)` → {x, y, above, room}: below, above without room, shifted at the right edge |
| Keys | `pressByKey(button, event)`: Return and Enter press an own button like Space |
| Note words | `noteStateColor(state)`, `noteStateName(state)`, `noteStateNames`, `noteStates`, `inkOn(fill)`, `centsText(c)`, `centsUnit`, `techniqueNames` (slide, hammer, pull, slap, pop, ghost, dead), `techniqueResultNames`, `techniqueName(key)`, `techniqueResultName(r)`, `techniqueCountsText(counts)`, `rehearsalText(names)` (["Refrain", "B"] → "Refrain · B"), `partText`; held by `KanteNoteWords`, set once by the app |
| Motion | `motion`, `animate`, `duration`, `durationFast`, `durationSlow` |

#### Controls

| Component | Web | What it does |
|---|---|---|
| `KanteButton` | `.btn`, `.btn-outline`, `.btn-accent`, `.btn.is-busy`, `.btn[aria-pressed]`, `.btn-inline` | `emphasis` Normal / Primary / Destructive / Data / Quiet, `size` Small / Medium / Large, `busy` (loader), `raised` (hard shadow). The cut opens on hover, a press goes 1 px in. Return and Enter press it like Space. Primary is drawn by Kante in Kante Light too (cut at two corners, `primaryColor`). `destructive`: Normal or Quiet with negative text, Kante only, for a removal that should not outweigh the actions beside it |
| `KanteToolButton` | – | `fillChecked: false` keeps a checked button unfilled (`filled` reads it), for a toggle that shows its state itself. With an `icon.name` or `icon.source` that is not found it shows its `text`, also with `IconOnly`; needs `text`. Return and Enter press it |
| `KanteOverlayButton` | – | Button over a live picture: translucent stage ground, `text`, `checkable` / `checked` (primary fill), `minHeight` (max(44, unit(44)); 48 dp apps use 48), `sign` (a Component in place of the words). `KanteToolButton` and `KanteChip` take the theme's ground, so they do not cover this |
| `KanteShutterButton` | – | Round button that takes a picture over a live one: `text` (screen reader), `diameter` (max(64, unit(64))), `tone` |
| `KanteTextField` | `.input`, `label.field`, `.search > input`, `input[type=color]`, `input[type=file]` | Sunken box, 2 px bottom edge, cyan on focus, `invalid`; the placeholder stays inside the box on every platform. Web fields get the `--focus` ring on `:focus-visible` |
| `KanteTextArea` | `textarea.input` | Field look around a `TextArea`; grows to `maxLines` (6), then scrolls. Enter is a new line, Tab leaves. `text`, `placeholderText`, `readOnly`, `wrapMode`, `selectedText`, `cursorPosition`, `area`. Set `Accessible.name` |
| `KanteSpinBox` | `input.input[type=number]` | `QQC2.SpinBox` with `KanteFieldSkin`, same API, `invalid`, 40 px; + and − fade at their limit (`KanteFieldSkin.atLimit(dir)`); the wheel scrolls the page past it (`wheelEnabled`). Kante Light keeps the platform's |
| `KanteComboBox` | `select` | `QQC2.ComboBox` with `KanteFieldSkin` and a Kante list on a cut card (40 px rows), `invalid`; the wheel scrolls the page past it (`wheelEnabled`). Focused, it takes letters, digits, arrows, Home, End, Space (and Return while open), so window shortcuts do not fire; other keys stay with the window. A plain combo box with the skin keeps the style's list |
| `KanteSearchCombo` | `.combo-search` (`.has-colors`) > `input[role=combobox]` + `ul[role=listbox]` > `li[role=option]` (`.is-new`, `--c`) | Filterable combo: `model`, `textRole`, `colorRole`, `sectionRole` (headings), `allowNew`, `exclude`, `popupAnchor`, `popupAbove`; `openList()`, `close()`; signals `activated`, `newEntered`. Focus selects the text |
| `KanteTagPicker` | `.chip` + `.combo-search` | Tags as chips with search: `tags`, `suggestions` (strings or {name, color}), `allowNew`, `popupAbove`, `edited(tags)`; Backspace removes the last |
| `KanteDateField` | `input.input.date-field` (`type=date`) | Typed input and a calendar popup: `date`, `format`, `dateEdited`, `open()`, `close()`, `popupAbove`; `previousMonthText`, `nextMonthText`. Two-digit years mean the century around today, at most `twoDigitYearsAhead` (20) ahead (`fullYear()`). Popup built on first open |
| `KanteTimeField` | `input.input.date-field` (`type=time`) | Typed input and an hour / minute popup: `hour`, `minute`, `minuteStep`, `timeEdited`, `open()`, `close()`; `twelveHour` (default from the locale), `amText`, `pmText`; reads "9:30 pm", "9p" and 24 h times |
| `KanteSwitch` | `.switch` | `QQC2.Switch` with the square snapping switch; a long label wraps. Kante Light keeps the platform's |
| `KanteCheckSkin` | `.check`, `.check-box`, `.check-dia` | Inside a `CheckBox`, `RadioButton` or `Switch`: box with drawn tick, diamond radio, snapping switch (`shape`); label in Kante's text colour |
| `KanteFieldSkin` | – | Inside a combo box, spin box or text area: sunken box, drawn arrow and + / −, `invalid`. A combo box is as wide as its widest entry (at least `comboMinimumWidth`); it sets `implicitWidth`, so give a fixed width as `width` or `Layout.preferredWidth` |
| `KanteSliderSkin` | – | Inside a slider: sunken track, accent fill, square handle; follows `orientation` (vertical fader, `vertical`); `trackColor` |
| `KanteSegmented` | `.seg` > `button[aria-pressed]` or `a[aria-current="true"]`, `.seg-fill` | One of a few: `icons`, `tooltips`, `disabledIndexes` (struck through, skipped by keys, `isDisabled(i)`, tooltip can say why), `select(i)`; too narrow for all, it scrolls with arrows ‹ › like `KanteTabBar` (`edgeColor`; QML); `Layout.fillWidth` for the full row |
| `KanteChip` | `.chip` (`.is-wrap`, `.is-filter`, `[data-tier="critical\|warn"]`), `.chip-x`, `.chips-row`, `label.chip-pick`, `a.chip` | Entity or filter chip: `chipColor`, `checkable` / `checked`, `choice` (a tap only emits `clicked`, the app owns `checked`), `removable` (`removeRequested`, `removeText`), `iconName`, `compact` (colour square with tooltip), `interactive: false` (label), `toolTip`, `hovered`. Narrow it elides, then drops the name; dark colours keep a frame |
| `KanteSwatch` | `.swatch[data-src]`, `.swatch-grid` | Colour square with origin ring: `swatchColor`, `source`, `selected`, `size` Dense 10 / Small 14 / Normal 18, `clicked` |
| `KanteSwatchPicker` | – | Row of swatches: `colors`, `names`, `currentIndex` (-1 none), `noneText`, `size`, `picked(index)`; one tab stop, arrows, Space / Enter; radio buttons to screen readers |
| `KanteOptionTile` | `.option` | One of several kinds as a tile: `icon` or `glyph` (a character, in the Japanese face), `text`, `hint`, `media` (items above the words), `barColor`; checkable and `autoExclusive`; `checkable: false` opens something (read as a button). Return and Enter choose |
| `KanteLevelPicker` | – | Level 1..`count` as equal buttons with `names`; `value`, `picked(level)` (again for the same level). Arrows, Space / Enter; radio buttons "3 sure"; `tight` when narrow |
| `KanteLevelDots` | – | `value` of `count` (4) dots; `names` (`names[0]` none) for screen readers, `dotSize` |
| `KanteCounter` | `.count` | Small count badge: `text`, `kind` |
| `KanteKeycap` | `kbd` | A key or shortcut as a cap: `text` as given |
| `KanteCommandBox` | `.cmd-row.is-plain` | Command line with a copy button: `text`, `copyText`, `copiedText`, `copy()`, `copiedToClipboard` |
| `KanteBulkBar` | `.bulk-bar` (`.is-fixed`, `.is-wrapped`) | Bar over a selection: `count`, `countLabel`, `clearText`, `actions`, `clearRequested`. On a phone the bar scrolls sideways; with `.is-wrapped` (web only) its buttons go into further rows instead; a fixed one then needs a matching `--bar-h`, so toasts stay clear of it |
| `KanteThumbBar` | – | Up to three main actions fixed at the bottom: `startAction`, `mainAction` (yellow), `endAction` (`Action`s; null hides), at least 56 px high; `bottomInset` for a gesture area |
| `KanteDropZone` | `.drop-gap`, `.drop-cell` | Placeholder of a tile dragged inside the app: `kind` (gap, cell) |
| `KanteFileDrop` | `.drop` | Files and folders from the file manager: `hint`, `chooseText`, `dropped(urls)`, `chooseRequested()` (Return, Enter, Space too), `dragOver`; refuses drags without urls |
| `KanteDetentWheel` | – | Wheel to pick one of a few over a live picture: `names`, `spoken`, `currentIndex`, `orientation`, `stepSize`, `grip`; drag, tap, mouse wheel, arrows, Home, End; `activated(index)`, `grain()`, `detent()`, `stopped()` for haptics |
| `KanteZoomWheel` | – | Free wheel from `from` to `to` (a zoom ring): `value`, `marks`, `format`, `orientation`, `octave` (pixels to double); drag, tap, wheel, arrows, Page keys (next mark); `moved(value)`, `grain()`, `detent()`, `stopped()` |
| `KanteWheelGround` | – | Dark ground and focus ring shared by the two wheels |
| `KanteTalkBase` | – | What the two talk buttons share: `talkState`, `mode`, `level`, words, keys, signals |

##### KanteTalkButton

Web: `.talk[data-state]`. Height `heightLarge`.

- `talkState`: Ready, Listening (accent fill, `level` 0..1 as six segments), Thinking (diamond, running light), Speaking (breathing lamp; a click interrupts), Error (triangle, remedy as second line).
- `mode` Hold (press and release, Space) or Toggle.
- Signals `talkStarted`, `talkEnded`, `interruptRequested`, `errorActionRequested`.
- Words in `titles` / `hints`, `hint` overrides, `spaceHint`.

##### KanteTalkRound

Web: –. The talk button as a disc over one line of words (read to screen readers): microphone, stop square with a ring following `level`, diamond, three bars, triangle. States, words and signals as `KanteTalkButton`; `diameter` (unit(84)), `readyText`.

#### Layout and navigation

| Component | Web | What it does |
|---|---|---|
| `KanteTabBar` | `.tabs`, `.tabs-ind`, `nav.tabs.detail-tabs` | Tabs from `model` with counters (`counts`, `countKinds`, `badges`), `icons`, `names`, drawn `signs`; scrolls with arrows ‹ › (`edgeColor`, `arrowWidth`), `tabAt(i)`; the marker slides. `look` Notched / Underline; `activation` Automatic (arrows activate) or Manual (arrows move, Return / Enter / Space / tap activate); `accessibleName` |
| `KanteSteps` | `.steps` (`.is-row`) > `li.is-done`, `li[aria-current="step"]`, `.step-time` | Process steps with a sign per state (check, number, hollow), read as "Step 3 of 4: Level, current" (`stepText`, `stateNames`). `skipped`, `errors`, `reached` (done out of order); `clickable` + `activated(index)`; narrow, only the current step keeps its label (`compact`, `fullWidth`, `count`, `minStepWidth`, `labelRoom`); `orientation: Qt.Vertical` stacks them; `celebrate(index, text, author)` pulses one and shows a card for `cheerTime`, `celebrated(index)` |
| `KanteSideScroll` | – | The sideways scrolling of `KanteTabBar` and `KanteSegmented`: arrows ‹ › at sides with hidden items, `show(item, motion)`, `page(direction)`. Not for apps |
| `KantePageBar` | – | Page switcher at a window's foot: `model`, `currentIndex`, `activated`, `tooltips`, `leading` / `trailing` items; `busy` dots with `busyKinds` (Warning and Error are diamonds, `kindNames`); `density` Normal / Compact / Band (8 px strip: target below 24 px, kinds by colour only, so keep Normal or Compact where errors or hits matter). Arrows, Home, End |
| `KantePageDots` | – | Swipe indicator: `count`, `currentIndex`, `names`, `activated(index)`, `touchSize` |
| `KantePageTitle` | `h1.page-title`, `h2.block-title`, `.page-head` | Skin for a `Kirigami.Page` header title (`page`) |
| `KanteHeading` | `h1`, `h2` | `Kirigami.Heading` in Kante type; `pageTitle` for app titles (also in Kante Light); level 4 up is a section label. With `wrapMode` it wraps, else elides; follows `horizontalAlignment` |
| `KanteSectionLabel` | `.h-label` | Mono section label, `rule` adds the line; `text`, `font`, `color`, `elide`, `wrapMode` and the other `Label` layout properties |
| `KanteStickyHeader` | – | Page title and section tabs over blurred content: `flickable`, `title`, `model`, `targets` (section items), `tabsName`; `currentIndex` follows the scroll (`browsing`, `jumped`); `scrollTo(i)` moves there and focuses the first control; shrinks past `shrinkAt` (`compactHeight`, `expandedHeight`). Keep `expandedHeight` free at the top of the content. Pair with `KanteFocusFollow.topInset` |
| `KanteSettingGroup` | `.settings` > `nav.settings-nav` + `.settings-main` | Card with `title`, `countText` and the rows as children; `count` is the visible setting rows; a Grouping to screen readers |
| `KanteSettingRow` | `.setting` | Title, hint and control: `narrow` (below 360 units), `titleWidth` / `implicitTitleWidth` for one column, `section`, `resetText`, `isSetting` |
| `KanteSplitHandle` | – | Grip between panes: `orientation`, `value` (app stores it), `from`, `to`, `step`, `defaultValue` (double click, Delete), `inverted`, `moved(value)`; `collapsible`, `collapsed`, `collapseToggled` (double click, Enter, Space ask to fold). Arrows, Page keys, Home, End; `accessibleName` |
| `KanteEdgeGrip` | – | Strip for a folded column: `iconSource`, `title` along the `edge`, `expanded`, `toggled()`, `expandText`, `collapseText` |
| `KanteScrollArea` | – | Vertical scrolling of its children, with a bar while content is higher (`scrollable`, `barWidth`); wheel step `wheelLines` x `lineHeight`; Page keys, Home, End; `contentY`, `scrollBy()`, `scrollTo(y, immediate)`, `scrollToTop()`, `scrollToEnd()`. Inner scrollers keep their wheel; a modifier-wheel passes to the parent. No touch flick, no horizontal. Content that shrinks with width takes it from `width - barWidth` |
| `KanteScrollBar` | – | The bar of scroll area and list view: `viewLength`, `contentLength`, `position`, `pageStep`; reports `dragTo`, `page`, `grabbed`, the owner moves. With `sideways: flickable` it lies flat and scrolls that sideways (heat grid, song map) |
| `KanteListView` | – | `ListView` with `KanteScrollBar` at its edge; delegates, sections, headers use `width: ListView.view.rowWidth`; `scrollable`, `barWidth`, `barTop` (room above the bar). Rows that get lower when narrower take `width - barWidth` instead, else the bar comes and goes without end. Drop an attached `ScrollBar.vertical` |
| `KantePullToRefresh` | – | Pull to refresh for a `Kirigami.Page` with a `ScrollView`: `flickable`, `busy`, `refreshRequested` |
| `KanteBento` | – | Start page grid: children with a `key` are tiles (`columnSpan`, `rowSpan`, `shown`), placed in `order`; `columns` (2, 4 when wide), `spacing`, `minCellHeight`, `maxCellHeight`, `fillHeight`, `cellWidth`, `cellHeight`, `rows`, `shownKeys`, `sizeOf(key)`. `arrangeable`: press-hold drag or Ctrl+arrow, `arranged(order)` asks the app to store it; `picking`: tap to pick (`pickedKey`), tap to place; `moveTile(key, steps)`, `cancelArranging()`, `liftedKey` |
| `KanteBentoPanel` | – | Under a picking bento: name, size, Hide, and hidden tiles to show (`hiddenKeys`); `sizeAsked`, `hideAsked`, `showAsked`; `tipText`, `hideText`, `hiddenText`, `sizeTexts` |
| `KanteBentoTile` | – | Tile that opens something: `icon` / `glyph`, `figure`, `unit`, `aside`, body slot (`stretch`), `text`, `hint`, `corner`, `titleOnTop`, `subtitle`, `tier` bar (name the state too), `filled: false` while loading; read as a button |

#### Lists and cards

| Component | Web | What it does |
|---|---|---|
| `KantePolygon` | – | Cut shape: `fillColor`, `strokeColor`, `strokeWidth`, `cutTopRight`, `cutBottomLeft`, `steppedSides` |
| `KanteCard` | `.plain-card`, `.panel`, `.feat`, `.tier-card[data-tier]`, `.ch` | Cut corner and accent bar that runs down the cut: `barColor`, `barHeight`, `chamfer`, `chamferBottom` (double cut), `mirrored`, `borderColor`, `color`, `interactive` (lifts and opens its cut on hover, `hovered`) |
| `KanteBrackets` | – | Four cyan corners that lock onto a target: `active` |
| `KanteTile` | `.tile`, `.tile-badges` | Image tile with tier bar (`tier` Good, Check = warning, Bad, None), `name`, `figure` (both empty: no caption), `source`, `sourceSize`, `placeholder`, `stageAspect` (1.5), `content`, `selected`, `stale`, `staleText`, `fresh()`, `editing`, `editIndex`, `picked`, `clicked` (Enter too), `captioned`; focus brackets; a button to screen readers |
| `KantePictureTile` | – | Framed picture with words below, to pick by picture: `media`, `aspect`, `tone`, `title`, `meta`, `metaColor`, `badge`, `badgeState`, `dimmed` (say why in `meta`), `selected` (app sets it), `reading`, `clicked`, `doubleClicked` |
| `KantePickedFrame` | – | Look of a lifted tile (`KanteTile.picked`, `KanteBento`) |
| `KantePixelSprite` | – | Drawing of square dots: `rows` (a letter per dot, "." empty), `colors`, `dot`, `reading` (empty: decoration) |
| `KanteTableHeader` | `.table th` | Column titles: `columns` [{title, width (0: share), align}], `spacing`, `columnX(i)`, `columnWidth(i)`. `sortable` (per column `sortable: false`): `sortColumn`, `sortOrder`, `sortRequested(column)` (the app sorts and writes back `Qt.AscendingOrder` / `Qt.DescendingOrder`), `ascendingText`, `descendingText` |
| `KanteAgenda` | `.agenda` > `h4`, `.item` | Days with entries: `days`, `emptyText`, `entryClicked(dayIndex, entryIndex)` |
| `KantePath` | `.path` > `.node[data-state]` | Learning path: `model` [{title, meta, text (sentence), state done\|current\|open\|review\|locked, badge, image, actions [{id, text, emphasis, image}], folded}], sign and word per state; `activated(index)` (unlocked), `actionTriggered(index, id)`; `connected` joins the bars; `foldedText` / `foldedOpenText`, `foldedOpen` for folded entries. Words `lockedText`, `doneText`, `reviewText`, `currentText`, `openText` |

##### KanteListRow

Web: `.list-row`.

- `text`, `subtitle`, `meta`, `leadingText` / `leadingWidth`, `trailing` items, `count` (cyan when selected), `countKind: KanteListRow.CountKind.Error` (red).
- `density` Compact 32 / Normal 40 / Comfortable 48 / Dense 24 (long navigation lists only), `rule`, `focusOnClick`, `dropTarget`, `pressed`, `disabledReason` (second line), `activate()`, `clicked`.
- `overflow` Elide or Wrap; `minTextWidth` (e.g. `unit(160)`): narrower, meta and trailing move below the texts (`stacked`). The row is as high as its marker and trailing item; items must not bind their height to the row's.
- Passive tap: a delegate or `MouseArea` below still gets `clicked`; taps meant for a popup above are ignored (`underPopup(scenePoint)`). A focusable trailing control is in the Tab order after its row.

#### Feedback and status

| Component | Web | What it does |
|---|---|---|
| `KantePill` | `.pill[data-state="ok\|warn\|bad\|run\|off\|reviewing"]`, `.pill.is-solid` (over images) | State with a sign (✓ ! ✕ ▶ –) and a word: `status`, `text`, elides; `decorative` hides it from screen readers |
| `KanteSticker` | `.sticker` | Paper label with a dot: `text`, `dot`; dark ink on cream everywhere |
| `KanteLamp` | `.led` | Status lamp; `rhythm` Steady, Pulse or Breathe |
| `KanteHud` | `.hud` | HUD line typed out like a teleprinter: `typing`, `fullText`, `replay()` |
| `KanteStatusLight` | `.status[data-state="ok\|warn\|bad\|run\|off"]`, `button.status[aria-pressed]`, `a.status[aria-current="page"]` (yellow bar: chosen), `.status-row` | Name and detail with a state: `status`, `name`, `detail`, `stateForUptime(percent)` |
| `KanteKpi` | `.kpi`, `.delta[data-good="down\|none"]`, `.kpi-row` | Figure with change: `value`, `label`, `delta`, `trend`, `good` (1 up, -1 down, 0 none). Read as "label: value". Web: size follows the tile; a `.spark` sits beside it from 24rem |
| `KanteOdometer` | `.odo-d` | Mechanical counter: `value`, `digits`, `font`, `color`; `pace: Live` rolls all reels at once |
| `KanteRunningText` | – | One line that runs to and fro where it does not fit: `text`, `font`, `color`, soft edges, a right-to-left name from its beginning. `inSight` and `allowed` hold it, `rested()` passes the turn on (two at once are restless); `pauseMs`, `pace`. Stands under the pointer or a finger and in a hidden window; without motion cut with "…" and a tooltip. Standing, it draws nothing |
| `KanteLiveText` | `[data-live]` | Live value with a change strip and count-up: `text`, `font`, `color` |
| `KanteLiveLine` | `.live-line`, `.is-stale` | Bottom-edge line for fresh and stale data: `fresh()`, `stale`, `staleText` |
| `KanteProgressBar` | `.progress-bar` > `i` (`i.rest`), `.progress-segs`, `.sumbar` | Bar; `indeterminate` marches stripes; `parts` [{value, color, text}] stack, `text` as tooltip and name |
| `KanteGoalMeter` | `.goalbar > i.on` | `value` 0..1 as `segments` (5) stacked upward, `label`, `stackHeight` |
| `KanteLoader` | `.loader`, `.loading` | Three squares switching on like lamps: `running`, `color`, `size` |
| `KanteBusyIndicator` | – | The platform's `BusyIndicator`, built only while `running` (`indicator`). Use it instead of a `BusyIndicator` with `visible: false`: a hidden Material one keeps the window drawing |
| `KanteSkeleton` | `.skel` | Shimmering placeholder lines: `lines`, `running` |
| `KanteHazard` | – | Marching stripes: `color`, `gapColor`, `stripe`, `running` |
| `KanteRunner` | `.runner` | Light running around a working surface: `running`, `color`, `lineWidth` |
| `KanteTick` | – | Check mark drawn as a stroke when `checked` turns on: `color`, `lineWidth`; used by check boxes, steps and tiles |
| `KanteCallout` | `.callout` (`.callout-warn`, `.has-x` + `.callout-x`) | Note: `kind`, `title`, `text`, `actions`, `dismissible`, `dismissed`, `autoHide`, `hasActions` |
| `KanteBanner` | `.banner` | Status banner: `title`, `text`, `danger`; `slim` one line with `linkText` / `linkActivated()`, for a state that is no fault (demo mode) |
| `KanteEmptyState` | `.empty` | Empty, offline or plugin-missing: `title`, `text`, `action`, `barColor` (card) |
| `KanteToast` | `.toast`, `.toast-stack`, `.toast-action` | `kind`, `title`, `text`, `life`, `shown`, `show()`, `hide()`, `closed`; `actionText` / `actionTriggered`, `actionShortcut` (shown; the app handles the key). Stays while hovered or focused |
| `KanteHintCard` | `.hint-card[data-tier]` (`.is-row`) > `header` (`.tier`), `.title`, `.due`, `details`, `.actions` | `tier` None, Red triangle, Yellow diamond, Blue square, Green check, Primary; `tierText`, `meta`, `titleText` or `titleItem`, `text`, actions as children, `compact` |
| `KanteInfoTip` | `details.help` > `summary` + `.help-text` (`.is-right`) | "?" next to a term: `term`, `info`, `accessibleName`; shows on hover, focus and click (click pins until Esc) |
| `KanteHoverTip` | – | Tooltip for any item: inside it or `target:`; `text`, `delay`, `enabled`, `shown`, `popup`. Also on keyboard focus (target needs `activeFocusOnTab`). Not read aloud: set `Accessible.description` too |
| `KanteUpdateCheck` | – (Kimai: `kit.update_hint`) | Non-visual: `project`, `version` (both needed); reads `https://shrippen.github.io/versions.json` (no parameters) once per `interval`; `available`, `latestVersion`, `latestUrl`, `dismiss()`, `memory` (persist it). Pair with `KanteCallout`; only where nothing else updates, off in demo mode. Format: shrippen.github.io `overview/VERSIONS.md` |

#### Dialogs and sheets

| Component | Web | What it does |
|---|---|---|
| `KanteDialogSkin` | – | Skin for an existing `Kirigami` or `QQC2` dialog (`dialog`): card, uppercase title, Kante standard buttons and footer actions; a `QtObject`, so it is no dialog content. A title wider than the dialog is clipped |
| `KanteSheetSkin` | `.sheet` (`.is-drawer` + `.scrim`, `.is-leaving`) | Skin for a sheet; `drawer: true` for a side panel. Keeps the platform background and draws its card behind (`kanteBackground`) |
| `KantePopupSkin` | `.menu`, `details.dropdown` | Skin for a popup or menu: cut card (`kanteCard`) behind the content; platform background comes back off Kante |
| `KanteMessageSkin` | – | Skin for a `Kirigami.InlineMessage`: card behind it (`kanteBackground`) |
| `KantePopover` | – | Card for settings that apply at once: `openAt(item)`, `openAtPoint(x, y, item)` and `openAtRect(item, rect, bounds, side)` (beside a thing, with a pointer: `pointerSide`, `pointerY`; `rectSlot()` previews), `title`, `closeOnOutside`; Esc closes |
| `KanteMenuItem` | – | `MenuItem` with icon, `valueText`, `shortcutText` (keycap), `destructive`, `iconRoom`, `trailing` items (their keys and height are the app's; draw them in `ink`) |
| `KanteMenuSection` | – | Heading in a menu: `text`, `rule` (off for the first) |
| `KanteGlassPanel` | – | Layer over content that blurs it: `blurSource` (sibling below), `edge`, `open`, `panelSize`, `padding`, `barColor`, `accessibleName`; slides in (`shown`, `moving`, `slide`; clip the parent). No blur without a GPU or with `blurAllowed: false` (`blurred`): denser tint. Rectangle only |
| `KanteFloatingCard` | – | Card with a hard shadow over content: `x`, `y`, `padding`, content as children (must not size from the card's width) |
| `KanteFloatingPanel` | – | Floating card with a folding head: `title`, `collapsed`, `toggle()`, `headerHeight`, `collapseText`, `expandText` |

##### KanteDialog

Web: `.dialog`, `dialog.dialog`. Platform dialog in System; in Kante card with uppercase title.

- `size` Fit (content), Small / Medium / Large (24 / 36 / 48 grid units, at most 90 % of the window; scroll long content yourself).
- `acceptText`, `rejectText` name the buttons after what they do ("Discard", "Keep going"); `acceptEnabled` locks accept; `acceptButton()`, `rejectButton()`.
- `destructive`: negative bar and accept button, Cancel first (Kante only; `kanteBarColor`).
- `footerStart`: own buttons at the start of the footer, no accept or reject role.
- Fades and scales in (with motion).

##### KanteCommandPalette

Web: `.palette`, `a.link-tile`. Ctrl+K search over commands. `.palette > .q` holds the query (a line, or an `.input`), `.l` the list, which scrolls where the height is limited, as in a native `<dialog class="dialog">` (elsewhere give the palette a `max-height`); rows `.r` stand in it or directly in the palette, or in groups `.g[role="group"]` under a heading `.h`. A row is its name and a `<kbd>` or `<small>`; a `<small>` without room goes below the name. Put `.palette` directly in a `.dialog`: it brings no frame of its own there. Rows are 48px high under a finger.

- `commands` [{id, text, group, also (hidden search words), keys, enabled}]; every word must match; grouped by `group`.
- `fallback` {id, text} replaces `emptyText` when nothing matches (`query` stays).
- `triggered(id)`, `open()`, `close()`, `entries`, `current`, `placeholderText`, `accessibleName`. Up / Down, Enter, Esc.

##### Web detail dialog

`dialog.dialog.detail`: one dialog frame; columns follow from the children of `.detail-body`.

```
dialog.dialog.detail
  header.detail-head      icon · .detail-name (h3 + .detail-sub) · .launch-state · actions · close
  div.detail-line         facts as one line (optional)
  div.detail-body
    aside.detail-side + section.detail-main            record (facts left)
    nav.detail-list + section.detail-main              list and detail
    section.detail-main + aside.detail-side.is-end     large view
    section.detail-main                                timeline, grid, wall, tabs, tasks
```

One column below 60rem. `.dialog.detail.is-page` puts the frame in the page flow, with `nav.tabs.detail-tabs` under the head.

| Component | Web | What it does |
|---|---|---|
| Head, line and columns | `.detail-head` > `.launch-icon`, `.detail-name` > `h3` + `.detail-sub`; `.detail-line` > `span` > `small` + `b`; `.detail-side` (`.is-end`), `.detail-list`, `.detail-main` | Wide dialog without padding that scrolls inside; list rows that open are `button.list-row` |
| Blocks | `.detail-block` > `.h-label.detail-label` | `.detail-facts` (`.fact`), `.detail-hero` (tall chart, 13rem; else 8rem), `.detail-ticks`, `.detail-pair`, form (`.field` + `.btn`) |
| Rows and chosen day | `.detail-rows`, `.sheet.detail-day` | Name, `svg.uptime` or `.progress-bar`, value; `.detail-day-head` + `.kpi-row` |
| Wall and tasks | `.detail-wall` > `.detail-card[data-tier]` (`--c`), `.detail-progress`, `.detail-tasks` > `.detail-task[.is-done]` | Figures with sparks; task list with progress |
| Reading and media | `.detail-read`, `figure.detail-figure`, `.detail-thumbs`, `.detail-wait` > `.loader` | Large text, picture or `iframe`, thumbnails, loading |

#### Charts

Every chart needs an axis or a legend, and in a popup a value on hover.

| Component | Web | What it does |
|---|---|---|
| `KanteBarChart` | `.chart`, `.chart .c` (`--c`), `.bar.is-prev`, `.goal.is-danger`, `text.bar-value` | `values`, stacks (`stackColors`, `partNames`), `axis`, `axisTitle`, `valueFormat: KanteBarChart.ValueFormat.Hours` or `formatter`, `unit`, `locale` (decimal point), `minValue` (floor), `maxValue`, `minBarHeight`, goal line (`goalColor`, `goalLabel`), `compact` (sparkline), `edgeLabels`, `edgeUnit`, `markers` [{at, label, dashed}], `ranges` [{from, to, label}] (shaded target), `barFill`, `wholeSteps`; `readout`, `hoverIndex`, `hoverPart`; `heightOf()`, `barHeight()`, `yOf()` |
| `KanteLineChart` | `.chart .line`, `.chart-wrap[data-readout]` + `.readout` | `series`, `labels`, `unit`, `axis` (1-2-5 steps), `locale`, `minSpan` (0 fits values below 1), `maxValue`, `thresholds` [{value, color, series, label}], `xStart`, `xEnd`, `xTitle`, `yTitle`, `compact`, `readout`, `hoverIndex`; `tickText(i)`, `valueText(v)`, `yOf()`. A gap (NaN, null, undefined) in a series leaves the line open. Keeps room for captions itself (`padTop`, `padBottom`, `plotHeight`) |
| `KanteReadout` | `.readout` | The read-out box of `KanteLineChart`, `KanteBarChart` and `KanteWeekTimeline`: `KanteReadout.Caption` and `KanteReadout.Line` (`swatch`, `value`, `valueColor`, `valueFont`) |
| `KanteSparkline` | `.spark`, `path.end` | A line chart from `values`, without axes |
| `KanteHeatmap` | `.heat` (`i.met`, `i.under`, `--rows`), `.heat.is-weeks`, `.heat-legend` | Unlabelled grid of days: `levels`, `cellSize`, `levelColor()` |
| `KanteLegend` | `.legend` (`i.prev`, `i.goal`, `i.window`, `i.now`, `i.is-round`, `i.is-plan`, `i.is-late`, `.is-ticks`, `.is-bars`) | Key and word per item (`model` [{color, text, value, marker, frame}]), wraps balanced; `marker` fill, ring, line, hatch, bar or tick for all or per item; `frame: false` blank key; `swatchSize` keys |
| `KanteAxisMath` | – | Round steps, decimals, ends and ticks of axes, for the charts, scale bar, heat grid, curve and band editor; `KanteStyle.niceStep` hands its step on |
| `KanteTimeMath` | – | Time texts of the bar chart, week timeline, transport bar and track timeline: h:mm, m:ss, tenths, ruler marks |
| `KanteHeatPlan` | – | Draws the cells of `KanteHeatGrid` |
| `KanteHeatCells` | – | What a cell of `KanteHeatGrid` holds, says and looks like: value, level, texts, names, legend, colours. Not for apps |
| `KanteHeatPlaces` | – | Sizes and places of the cells of `KanteHeatGrid`, and where the focus goes. Not for apps |

##### KanteScatterChart

Web: –. Points on x / y, one Canvas (20 000 stay cheap).

- `points` [{x, y, series, shape, label, size, angle}]; `shape` dot, triangle (`angle`, degrees counter-clockwise, default up) or cross; `pointSize`.
- Colour: `valueKey` on four levels from `scaleColor` (`minValue`..`maxValue`), else `series` via `dataColor`, else `pointColor`.
- `equalAspect` (maps), `xMin`, `xMax`, `yMin`, `yMax`, `xTitle`, `yTitle`, `xUnit`, `yUnit`, `unit`, `formatter`, `yFormatter`, `yInverted`, `xTickMarks` / `yTickMarks` [{value, label}] (fix the ends to show all). X is not mirrored right to left.
- `legend`, `seriesNames`, `legendModel`, `exactLevelStart`, `openTopLevel` ("≥ n"), `integerLevels`, `levelOf()`, `valueTitle`.
- `interactive`: Tab, arrows to the nearest point, Home / End, `activated(index)`, `currentIndex`; tooltip and description `tipOf(i)`; `xOf()`, `yOf()`, `pointAt()`, `axes`.

##### KanteHeatGrid

Web: – (`.heat` is unlabelled). A labelled grid of values, one Canvas; screen readers hear a row at a time.

- `rowLabels`, `columnLabels`, `rowTitle`, `columnTitle`; `cells`: rows of number, `null` (no data) or {value, label, tip, accessibleName}.
- Value written in the cell (`showValues`, `formatter`, `unit`, `locale` for the decimal point), levels 0..4 between `minValue` and `maxValue`; level 0 and no data are framed (`emptyText`); `showEmpty: false` makes `null` a blank gap the keys skip.
- Legend: `legendLevels`, `legendLabels` (by level), `legendTitle`, `noDataText`, `legendModel`.
- `interactive`: one Tab stop, arrows, Home / End, Ctrl+Home / End, Enter or click → `activated(row, column)`; `currentRow`, `currentColumn`; focus moves to the nearest drawn cell when data change. Tooltip per cell (`rowNames`, `columnNames` where labels are "").
- Narrow: `scrollable` (`scrolling`), `rowLabelWidth`, `rowLabelFont`, `columnLabelsVertical`, `columnLabelMaxLength`, `columnTips`, `cellSize` (minimum), `fillWidth` (`cellSide`).
- `reserveRowLabels`, `reserveColumnLabels`, `reserveColumns` keep cells in place across data sets.
- `cellAt(row, column)` (an item over a cell, for marks), `cellRect()`, `levelAt()`, `lookOf()`, `rowSummary()`, `nearestOf()`; the focus item is `kanteHeatCell`.

```qml
KanteHeatGrid {                              // a technique map: levels 0..4, gaps for no combination
    width: parent.width
    minValue: 0; maxValue: 4                 // whole values are the levels
    showEmpty: false
    columnLabelsVertical: true
    rowLabelWidth: width * 0.4
    cells: grid.rows.map(r => r.cells.map(c => c ? level(c) : null))
    legendLabels: ["0 not rated", "1 seen", "2 practised", "3 sure", "4 ready"]
}
```

##### Web chart parts

| Component | Web | What it does |
|---|---|---|
| Stretched chart | `preserveAspectRatio="none"`, `.chart-frame` > `.chart-axis` (`span.unit`, `.is-rows`) | Lines keep their width; labels in HTML (SVG text distorts); `--chart-text` sizes labels |
| Read-out | `data-tip` in `.chart-wrap[data-readout]`; `path.line` and `polyline.line`; `data-labels` / `data-values` split on `\|` when present, else `,` | Delegated, so charts loaded later read out |
| Marks in a chart | `svg.chart` with `.ev[data-state]` (`.is-plan`, `.is-late`, `.is-bar`), `a[data-tip]`, `text.lane-name`, `.grid`, `.now`, `.window`, `.chart .axis` | Lane chart of runs over a day; shapes, not colour, tell states |
| Result strip | `svg.ticks` > `rect[data-state="ok\|warn\|bad\|run\|off\|miss"]` | A run per column, shape per state |
| Uptime strip | `svg.uptime` (one `path[data-state]` per state), `viewBox` 0 0 days 100 for stacked columns, `.day-pick` > `button[aria-pressed]` | Days as columns; `.table td[data-state]` colours cells |
| Contrast read-out | `.contrast[data-level=aaa\|aa\|fail]` > `.sample`, `.ratio`, `.badge` | Colour contrast |
| Map | `.map-frame[data-map][data-map-source]` + `js/kante-map.js`, `.map-pin[data-state]` | Protomaps basemap in MapLibre with Kante colours; source a `.pmtiles`, TileJSON or style URL; `Kante.map.mount(root)` |
| Curve and bands | see `KanteCurveEditor`, `KanteBandEditor` | |

| Component | Web | What it does |
|---|---|---|
| `KanteHandle` | – | Small square that shows where to grab a corner or a point over a picture or chart: `size`, `selected`, `ground` (fill, opaque); takes no input, not drawn below 6 px |
| `KanteCurveEditor` | `svg.curve[data-editable]` with `.frame .line .pt` (fires `change`) | Draggable square points (fan curve): `points`, `xMin`, `xMax`, `yMin`, `yMax`, `step`, `monotonic`, `markers` {x, label, color}, `locale` (decimal point), `valueAt(x)`; double tap adds, Delete removes, `[` `]` pick |
| `KanteBandEditor` | `.band-editor` (`.row`, `.strip`) | Thresholds with a colour each: `bands`, `colors`, `min`, `max`, `locale` (decimal point), `pick` (swatch row) |

#### Calendar and time

| Component | Web | What it does |
|---|---|---|
| `KanteCalendarGrid` | `.cal` | Month grid: `dots` (day → tones muted, accent, negative, warning, positive, focus, up to three), `rangeFrom` / `rangeTo`, `dayClicked`; `sweepable` drags a stretch, `daysSwept(from, to)` |
| `KanteCalendarHeatmap` | – | Days in week columns: `weeks`, `endDate`, `firstDayOfWeek`, `levels` {"YYYY-MM-DD": 0..4}, `tips`; labelled axes, tooltip on hover or tap, screen readers hear a week at a time; mirrors. `cellAt()`, `hoveredIndex`, `cells`, `cellLevels`. Pair with `KanteLegend` |
| `KanteWeekView` | `.week` (`.col`, `.ev`, `.hr`) | Week with hours: `events`, `firstHour`, `lastHour`, `today`, `dayNames`, `hourHeight`, `eventClicked` |
| `KanteWeekTimeline` | `.week-line` > `.scale`, `b.today`, `.track > i` (`--from`, `--to`, `--c`) + `.now` (`--at`), `small` | Days as rows over 0–24 h: `entries` {day, start, end, color, title}, `totals`, `today`, `now`, `entryClicked`, `readout`, `hoverIndex` |
| `KanteDayStrip` | `.day-strip > i` (`--c`), `.day-allday`, `.has-sky` (`.day`, `.sun`, `.moon`), `.has-work` (`.work`) | One day: `segments` (`color`), `allDay` {title, color}, `sunrise`, `sunset`, `workFrom`, `workTo` |
| `KanteClock` | `.clock`, `.clock-zones` > `.clock-zone` | Analog clock: `time`, `running`, `seconds` |
| `KanteTrackTimeline` | – | Tracks over time: `duration`, `position`, `tracks` [{name, label, shown, locked, segments [{from, to, text, selected}], markers [{at, text, selected}]}], `trackHeight`, `labelWidth`; ruler, eye button per row (`hideText`, `showText`, `toggleShown`; `rowToggle: false` leaves it out), `seek` (click, arrows, Home, End), `segmentClicked`. `draggable`: `markDragged`, `edgeDragged` (the app snaps, may set `dragSeconds`), `formatTime` (default m:ss with tenths, decimal point of `locale`), `locked`. A selected marker is picked: `markerPicked(track, marker)`, `pickedMarker()`, arrows send `markerStepped`. `timeAt`, `xAt`, `segmentAt`, `markerAt`, `grabAt` |

#### Music notation

Practice components (Kontra); QML only. Bravura (SIL OFL 1.1, `fonts/OFL-Bravura.txt`, reserved name "Bravura") is loaded only by these.

| Component | Web | What it does |
|---|---|---|
| `KanteNoteMark` | – | Sign of a note state: `hit` check, `wrong` cross, `missed` dashed square, `early` / `late` arrows, `offpitch` wave with cents (`cents`, `showCents`, `centsWidth`); `badge`, `noteState`; also a legend key. A live mark pulses or shakes on change (`play()`, `moving`) |
| `KanteTechniqueMark` | – | `technique` slide (sl), hammer (h), pull (p), slap (S), pop (P), ghost (( )), dead (x); `result` "", played, other, unheard by frame and stroke; `color`, `resultColor`, `drawn`, `signVisible: false` (frame only); the box of "unheard" stands beside the sign (`signWidth`) or above it (`boxPlace`) |
| `KanteRehearsalMark` | – | Framed part name: `text`, `pixelSize`, `maximumWidth` (`truncated`, `fits`), `groundColor`; read as "Part Refrain · B" |
| `KanteTunerGauge` | – | Needle ±50 cents: `noteName`, `octave`, `cents`, `active`, `inTuneCents` (3), `hint`, `inTuneText`; the name grows up to `maxNameGrow`; in tune by band, check and brackets; `centsEnd` (read only) is the right end of the cents text, for a "?" beside it |
| `KanteFretboard` | – | `strings`, `frets`, `firstFret`, `stringNames`, `stringColors`, `lowStringOnTop`, `leftHanded`, `evenFrets`, `inlays`; `markers` [{string, fret, role, label}]: current filled square, next hollow, root diamond, scale dot |
| `KanteKeyLayout` | – | Key geometry for keyboard and lane: `low`, `high` (MIDI), `width`, `noteNames` (German H for B), `middleCOctave`; `x()`, `keyWidth()`, `isBlack()`, `nameOf()`, `keyAt(px, blackLevel)`, `whiteWidth`, `count` |
| `KanteKeyboard` | – | Piano keys `low`..`high`: `noteNames`, `middleCOctave`, `keyNames` CKeys / WhiteKeys / None, `markers` [{midi, role, label, cents}] (roles as fretboard, or note states); `interactive`: arrows, Home / End, Enter or click → `activated(midi)` (`focusKey`); `roleNames`, `markerText` |
| `KanteNoteState` | – | State, cents and technique result per note, shared by the four views: `setNoteState()`, `setTechniqueResult()`, `resetStates()`, `revision`, `stateCounts`, `techniqueCounts`, `shownState(i, revision)`, `shownTechniqueResult()`, `techniqueSummary()`, `centsSuffix()`, for the lanes `firstAtOrAfter()`, `summary()`, `drawnNotes`; an app uses the views' functions |
| `KanteLaneNote` | – | A note of the two lanes: its changed state, and whether its mark still moves |
| `KanteTextFieldWithPopup` | – | A `KanteTextField` with a popup, for the date, time and search field: button inside it, Escape; the popup's place for date and time. Not for apps |
| `KanteNoteWords` | – | Words of the views; set through `KanteStyle` |
| `KanteNotation` | – | Spelling, note value, rhythm, bow and the note before on the string, for the note views. Not for apps |
| `KanteBarTimes` | – | Bar start, number, part in effect, for lanes and staffs |
| `KanteStaffFrame` | – | Room, line layouts, transitions, loop split, rehearsal mark places and time lookups shared by the staffs |
| `KanteStaffLines` | – | The list of lines of the staffs, without notation: a `KanteStaffLines.Line` grows and shrinks with the room |
| `KanteLoopBracket` | – | The loop range of the staffs and lanes: tint and bracket edges, `flow` Across or Up, `atStart`, `atEnd` |

##### Notes in the four views

`KanteTabStaff`, `KanteBassStaff`, `KanteTabLane`, `KanteKeyLane`:

- `marks` Full (default), Quiet (no state fills, small mark), Off.
- `setNoteState(index, state[, cents])`, `resetStates()`, `stateOf()`, `centsOf()`, `stateRevision`, `showCents`: change one note without a new `notes` list (a new list resets all).
- Not `KanteKeyLane`: `setTechniqueResult(index, result)`, `techniqueResultOf()`; notes take `technique`, `techniqueResult`. A ghost note shows its fret as "(5)", a dead note x.
- `bars[i].number` labels a bar (else index + 1); `bars[i].section` puts a rehearsal mark (cut before the next; lanes show it only whole). Screen readers hear bar, part and state counts.
- `stringColors` on tab views and fretboard (0 = lowest), else `KanteStyle.stringPalette`; strings keep names and rows.
- A wrong note's head (lanes, Full) is framed.
- Not `KanteKeyLane`: `notes[i].finger` ("1".."4", "T") shows as a small digit; "h" and "p" link a note to the one before on its string (between them in tab, a slur in the notation).

##### KanteTabStaff

Web: –. Tab lines with fret numbers, rhythm below (stems, flags, beams, dots, the 3 of triplets; `beats`), chords.

- `notes` (tab notes), `strings`, `stringNames`, `lowStringOnTop`, `bars` {time, repeatStart, repeatEnd, endings, number, section}, `position` (`cursor`), `barsPerSystem`, `systems`, `lineSpacing`, `minBarWidth`.
- `endings` draw volta brackets ("1.", "1., 2."; `endingRow`, `endingText`).
- `loopStart`, `loopEnd` (s, -1 none): tint and brackets, split over lines.
- `fill`: as many lines as fit, grown to fill the height (`maxGrow`, `shownSystems`); the height comes from outside.
- `settleMs` delays layout while resizing (`layoutSize`, `layoutSpacing`, `layoutMinBarWidth`, `lineRevision`); lines animate with `animate`.
- `alignTo`: the other staff, same bar lines and x. `labelScale` (read-only): labels grow with `lineSpacing`.

##### KanteBassStaff

Web: –. Bass clef, one voice; `staffSpace` sizes it.

- `notes` [{time, beats, midi, state, tied, letter, alter, finger, string}] (`letter` 0..6 and `alter` -2..2: the written name, else the key decides; dead notes have a cross head, ghost notes parentheses), `rests`, `bars` [{time, numerator, denominator, keyFifths, chord, number, section}], `keyFifths`; spelling and accidentals follow the key, changes show double bar and naturals; ledger lines, beams, ties, triplets.
- `chords` [{time, text}]: symbols above (# → ♯, b → ♭), read as "Chord Am7" (`chordText`).
- `loopStart` / `loopEnd`, `alignTo`, `settleMs` as `KanteTabStaff`.

##### KanteTabLane

Web: –. A lane per string, notes running onto the play line.

- `notes` [{time, duration, string, fret, state, label}], `strings`, `stringNames`, `lowStringOnTop`, `position`, `pixelsPerSecond`, `playLine`, `bars`, `loopStart` / `loopEnd`, `nextIndex`. One moving strip: 3000 notes stay cheap.

##### KanteKeyLane

Web: –. Falling notes over the keys of a `KanteKeyboard` (same width, `low`, `high`).

- `notes` [{time, duration, midi, state, label, cents}], `position`, `pixelsPerSecond`, `playLine` (from the bottom, 0.2), `bars`, `loopStart` / `loopEnd`, `names`, `nextIndex`.

#### Audio and playback

| Component | Web | What it does |
|---|---|---|
| `KanteTransportBar` | – | Rewind, play / pause, loop, speed, metronome, count-in, position. State in (`playing`, `looping`, `speed`, `metronome`, `countIn`, `position`, `duration`), signals out (`playToggled`, `loopToggled`, `speedChangeRequested`, `metronomeToggled`, `countInToggled`, `rewind`); toggles show lamps, read as check boxes. `metronomeVisible`, `countInVisible`, `speedSteps` + `speedLabel()`, `frameStep` → `frameStepRequested(±1)` (`frameBackText`, `frameOnText`), `markersVisible` → `markerStepRequested(±1)` (`markerBackText`, `markerOnText`), `timeFormat` "m:ss" or "mm:ss,d" with the decimal point of `locale` (`time(s)`, `positionText`). Keys K, L, M, C, Home, + −, `,` `.`, `[` `]`. Wraps; order is never mirrored |
| `KanteSongMap` | – | A column per bar from `values`, height and colour the hit rate, no data dashed; `tips`; drag or Shift+arrows choose a range → `rangeChosen(from, to)` (`selectionFrom`, `selectionTo`); long pieces scroll (`minBarWidth`, `viewFromStart`) |
| `KanteLevelMeter` | – | Input check in words: `peakDb` (tick, sets the zone), `rmsDb` (bar, the average), `clipped`, `rangeDb`, zones `quietDb` / `loudDb`; narrow, overlapping zone labels go (the peak's zone stays) and name and tooltip list the zones; tooltip; `showLegend` puts a key for bar and tick below (`averageText`, `peakMarkText`, `hintText`) |
| `KanteAudioMeter` | – | Console meter: `level` (dBFS; undefined: no signal), `warnAt` (−18), `dangerAt` (−6), `floor`, peak hold `holdMs`, `showScale`, `scaleUnit`, `vertical`, `locale` (number format); value in tooltip and name. Do not set `scale:` (Item's size factor) |
| `KanteTimingHistogram` | – | Notes early / late: `counts`, `firstBinMs`, `binMs`, `meanMs`, `bandMinMs`, `bandMaxMs`, `bandText` (target band, `rangeList()`), `axisTitle`; each bar read aloud (`binText`, `countText`) |
| `KantePitchCurve` | `svg.pitch` (`.grid`, `.target`, `.actual`, `.kernel`, `.miss`) | Japanese pitch accent: `morae`, `target`, `kernel` (−1 flat), `actual` (0..1), `missAt`, `summary` (in words) |

#### Photo and film

Over live camera pictures (Klappe Companion). The shader layers need the GPU scene graph (the software renderer draws none); copy their `.frag.qsb` with the `.qml` files (see [Compile the module ahead of time](#compile-the-module-ahead-of-time)).

| Component | Web | What it does |
|---|---|---|
| `KanteFalseColor` | – | Coarse grid of distance from a reference in stops: `values`, `columns`, `tolerance`, `limit`, `strength`, `current`, `shown`, `formatter`, `locale` (number format), `accessibleName`; never without a scale |
| `KanteFalseColorScale` | – | Its legend: `labels` (set with `tolerance` / `limit`), `title`, or own `entries` [{color, text}], `orientation` |
| `KanteFalseColorLayer` | – | Shader colouring a `source` by luma `bands` [{from, to, color}] (first wins, ten at most), `strength`, `colorAt()`; give a legend |
| `KanteMonoLayer` | – | Shader black and white: `source`, `weights` (Rec. 709; [1,0,0] red only), `colorAt()` |
| `KanteLutLayer` | – | Shader colour chain: `source`, `decode` ("srgb", "linear"), `matrix`, `encode` ("acescct", "logc3", "srgb", "linear"), `lutSource` (absolute url; strip of `lutSize` tiles, 33), `strength`; `decodeAt()`, `encodeAt()` |
| `KanteWaveform` | – | Low / mid / high per column against a band: `model`, `minValue`, `maxValue`, `bandFrom`, `bandTo`, `ticks`, `formatter`, `xTitle`, `yTitle`, `traceSource`, `panes` (RGB parade, `paneColor()`), `groundOpacity` |
| `KanteVectorscope` | – | Hue circle with Rec. 709 75 % targets: `traceSource` (fills side 2 × `radius100`), `skinLine`, `barsShown`, `targets`, `gain` (1, 2), `title`, `accessibleName`, `accessibleDescription`, `pointOf()` |
| `KanteFrameGuide` | – | Frame lines for `ratio` over a picture of `sourceRatio`; dims outside; `label`, `picture`, `frame` |
| `KanteScaleBar` | – | Longest round length of `lengths` within `targetWidth` for `pixelsPerUnit`: `length`, `unit`, `locale`, `formatter` |
| `KanteGear` | – | Drawn settings gear (no icon theme): `color` |

#### Language learning

Conversation parts (Kaiwa); they work in Plasma widgets too.

| Component | Web | What it does |
|---|---|---|
| `KanteRubyText` | `.ruby[data-ruby="all\|new\|none"]`, `ruby.is-new` | Furigana: `segments` [{text, reading, isNew, word}] or `markup` "{駅\|えき}まで", `density` All / New / None (lines never move), `lineWidth()` (for `Layout.preferredWidth`), `text`. `interactive`: words underline, `wordActivated(word)`; arrows, Enter; `words`, `focusWord`, `wordText()`, `wordRect()` (anchor a popup), `wordAt()`, `wordHint` |
| `KanteHeardLine` | `.heard[data-state="unsure"]` | What the recogniser heard: `text`, `unsure`, `misheard()` |
| `KanteSpeechBubble` | – | Card with a tail: `side`, `color`, any content (wrapping content takes `Layout.fillWidth`; ruby also `preferredWidth: lineWidth()`); no screen reader role |
| `KanteMessage` | `.thread` > `.msg[data-from="ai"\|"me"]` > `header` | `from` Other / Own / System, `author`, `time`, `text`, `textFormat`, `head` items, children under the text, `ownIndent`; links open only `https`, `http`, `mailto` |
| `KanteDiffText` | `.diff del`, `.diff ins` | `parts` [{text, kind same\|removed\|added}]: struck or underlined, read as "struck out …, new …" |
| `KanteChoiceText` | – | Words that cycle when tapped: `model` [{text} or {choices, index}], `chosen(part, index)`, `text`, `indexOf()`, `textOf()`, `cycle()`, `font`, `color`, `choiceColor`; the app may write `index` back |

#### Drawing and canvas

| Component | Web | What it does |
|---|---|---|
| `KanteCanvas` | – | `Canvas` that repaints when the kind, scheme or a role colour changes; `repaintOn: [model]`; draw with `KanteStyle` colours in `onPaint` |
| `KanteHatch` | `i.rest` (`.sumbar`, `.legend`) | Diagonal lines for a remainder or unknown share: `color`, `background`, `step`, `framed`; name the share beside it |
| `KanteShapePlan` | – | Draws the shapes of `KanteShapeCanvas` in the scene graph |

##### KanteShapeCanvas

Web: –. Pannable, zoomable plan from data (needs Qt 6.11).

- `contentWidth`, `contentHeight`, `gridStep` (model units), `zoom`, `fitOnLoad`, `fit()`, `mapToModel()`, `mapFromModel()`, `keyAt()`.
- `shapes` [{kind line\|polyline\|polygon\|circle\|image, points, radius, width, label (label colour or text, muted, accent, focus, warning, ground), stroke solid\|dashed\|dotted, fill none\|solid\|tint, text (`\n` for lines), key, selected, opacity, textAnchor center\|topLeft, captionSize (model units; left out below 4 px), textRotation}]; `width` 0 is a hairline; images take `source` (absolute), `width`, `height`, `rotation`. Clicks never hit an image. **A changed shape must be a new object.**
- Wheel / pinch zoom; middle button, space or empty ground pan; +, −, 0, arrows. `shapeClicked`, `shapeHovered`, `shapeDoubleClicked` (key, x, y).
- `editing`: left drag sends `shapeDragged(key, fromX, fromY, x, y, done)`; the app changes the shapes.
- `captionHalo` outlines captions over lines. Captions are `Text` items, unread by screen readers.

#### Motion

| Component | Web | What it does |
|---|---|---|
| `KanteReveal` | `.hero-shot`, `.showcase figure`, `.shots figure` | Scan in: `content`, `autoPlay`, `progress`, `play()` |
| `KanteAppear` | – | Lamp-style entrance in a cascade by `index`: `content`, `replay()` |
| `KanteTube` | `.tube` | Tube glow as it warms: `content`, `glowColor`, `replay()` |
| `KanteScrollMeter` | `.nav-meter` | Scroll position meter for a `flickable` |
| `KanteSettle` | `.is-picked`, `Kante.settle(el, fromRect)` | Settle after a drop: `target`, `settle(fromX, fromY)` |

Web transitions and effects (`js/shrippen-motion.js`, part of `shrippen.js`; list under [Shape, sizes and motion](#shape-sizes-and-motion-kante-14); `tools/check-transitions.py`). Endless animations move only `transform` or `opacity` (`tools/check-motion.py`); the running light needs `hypot()` and container units.

#### Helpers and scopes

| Component | Web | What it does |
|---|---|---|
| `KantePalette` | – | Generated from `tokens/palette.json` (`tools/build-qml.py`); never edit, read through `KanteStyle` |
| `KanteOutline` | – | Outline of every cut surface, Cut or Stepped: `points`, `reach` (see [Stepped corners](#stepped-corners)), for own shapes |
| `KanteIcon` | – | Symbol in one colour on every platform (`Kirigami.Icon` only colours under Plasma): `iconSource`, `color`; a theme name needs width and height |
| `KanteFocusFollow` | – | Keeps keyboard focus in view in a `flickable`: `margin`, `topInset` (under a sticky header); a press never moves it |
| `KanteFocusTrap` | – | Tab stays inside an in-page sheet: `area`, `first`, `returnTo`, `behind`, `behindMode` Disable / Hide, `active`, `trapped` |
| `KanteBarScope` | – | Scope of one Kirigami toolbar, made by `KanteWindowScope` |

##### KanteScope

Hands Kante colours to an item's `Kirigami.Theme`, so plain controls below follow, disabled ones included: `KanteScope { target: root.contentItem }`.

- Popups need their own; `popup` themes a popup's or drawer's ground with its content.
- A disabled item with colours of its own keeps them.
- `shallow`: does not watch enabled targets' items; `disabledDelay` (400 ms) before sweeping a disabled target; `resweep()`.
- `backgroundRole` (default `dialogColor`), `restorePlatform`.
- Off under `KanteStyle.materialStyle`.

##### KanteWindowScope

`KanteWindowScope { window: root }` in a `Kirigami.ApplicationWindow`: scopes `contentItem` and every global toolbar (all styles, pages on the stack and layers), bars on the page ground. `shallow: true` (set once) for apps whose pages have scopes of their own: disabled items in enabled pages then need a scope in the page. Bar separators keep the platform's colour.

#### Plasma widgets

`qml/KantePlasma`, over PlasmaComponents3; import beside `qml/Kante`.

| Component | Web | What it does |
|---|---|---|
| `KantePlasmaButton` | – | `KanteButton`, generated by `tools/build-qml.py` |
| `KantePlasmaToolButton` | – | Tool button; checked: sunken tint and accent bar |
| `KantePlasmaHeading` | – | Heading |

#### Web only

Every web element is on `tools/specimen.html`. Components above list their classes.

| Component | Web | What it does |
|---|---|---|
| Fixes and offline | `[hidden]`, `data-own-lang`, `data-entrance`, `fonts.css` + `fonts/` | `hidden` beats every display rule; `data-own-lang` on `<html>` turns language handling off; entrances only hide elements marked at load; WOFF2 first, TTF fallback (`tools/build-web-fonts.sh`); vendoring apps copy the `.woff2` |
| Built CSS | `docs/v1/shrippen.css` | No comments (`tools/build-css.py`); read `css/` and `tokens/` |
| Text helpers | `.sr-only`, `dl.kv`, `.facts`, `.field-label` > `.field-origin` | Screen reader only; term and value; where a value came from |
| Bar around the corner | `--edge`, `--edge-w` | Colour bar runs down the cut on cards, callouts, toasts, dialogs, …; recolour `border-top` with `--edge`; `clip-path:none` also needs `background-image:none` |
| Seam | `.seam` (`.is-short`, `.nav > .seam`) | Gold line mending a break |
| Hero | `.hero::after`, `.section h2::after`, `.hero:has(>.hero-wm)` | 45° hatching and heading bar (pseudo-elements taken); the watermark never widens the page |
| Ground yellow | `.ground-yellow` | Install box buttons with focus ring |
| Cover art | `.cover-art` (`--c`), `.is-row`, `.cover-title` | Square base of the cover parts; small in a table row; the title on the area where there is no picture |
| Long titles | `.cover-wall.has-two-lines` | Titles below the covers take up to two lines |
| Shelf | `.shelf` > `.shelf-tools`, `.shelf-board`, `.spines` > `a` (`--c`, `--w`, `--h`, `aria-label`, `.is-lean`), `.num`, `.legend`, `.shelf-tip`; `.shelf.is-wrapping` (`--n` on `.spines`, `--h` as a share of 1) | Shelf of spines; the app places the tooltip. `.is-wrapping` goes on to further boards when one is full, no spine below 5px |
| Cover wall | `.cover-wall` > `a.cover` > `.cover-art`, `b`, `small`, `em`; `.is-missing` (a picture fades, a `.cover-title` gets a dashed area; `em` wraps and stands clear of title and check box, beside a title in up to two lines), `.cover-cell` > `label.check`, or `button.cover[aria-pressed]` > `.check-box`: a click on the cover picks it, `.strip-covers` (4 in a row; `.is-wide`: 8 above 640px) | Album grid, selectable |
| Album hero | `.hero-album` > `.hero-glow`, `.hero-body` | Dark in every theme, 4.5:1 even on a white cover; put it outside the page column |
| Lyrics | `.lyrics` > `button` or `p` (`span.num`, `span`), `aria-current` | Timed lines |
| Finds and comparison | `.finds` > `.find`, `.versus` | Findings with a figure; two pictures with an arrow |
| Path and tree | `.path-blocks` > `span` (`--c`) or `button` (`aria-expanded`, `aria-pressed`), `i`; in a block `b`, `i`, `small`, `code`; `ul.dirtree` > `li` > `span.dir` | Breadcrumb blocks, as buttons to edit them (44px under a finger); folder tree |
| Changelog | `ol.changelog` > `li.release` > `.release-head` (`b.release-version`, `time`), `.release-body` (`p.release-lead`, `.release-group[data-kind="new\|improved\|fixed\|note\|breaking"]`, `.release-shots`, `a.release-notes`), `details.changelog-more` | Releases on a landing page (`#changes`); note squares are purple; colour is only on the squares |
| Table | `.table` (`.num`, `.is-tight` for a column as narrow as its content, `.group-row`, `tfoot`, `td[data-state]`), `.table-wrap`, `.table.diff` (`td.was`, `td.now`, `td.same`), `.table.compare` (`td.compare-to`, `.compare-state[data-state="ok\|missing\|auto"]`, `td[data-differs]`) | Numbers, totals, before / after, source comparison; `th` never wraps |
| Table as cards | `table.cards-sm` with `td[data-label]`, `td[data-card="title\|key"]` | Rows become cards below 640px |
| Filters on phones | `.filter-layout` > `aside.filter-side` + `.filter-main` (`.filter-head`, `ul.filter-list`), `.filter-toggle[aria-expanded]` (in the `.filter-head` or the `.page-head`) | Side folds behind a button below 640px (Esc closes) |
| Nav drawer | `button.nav-burger`, `dialog.nav-drawer`, `.nav-wide`, `.nav-narrow`, `.nav-links a[aria-current]`, `.nav-drawer-head`, `nav.nav-drawer-list` | Phone navigation from the left (`shrippen.js`) |
| App bar | `.bottom-nav` > `a` / `button`, `details.dropdown` > `.menu` | Below 640px; lifts toasts and fixed bars. `aria-current="page"` marks the page; for a page in the menu its link carries it and the `summary` `aria-current="true"` |
| Edit bar | `.editbar` (`.mode`, `.grow`, `.has-menu`), `.is-sticky`, `.is-fixed` | Save, discard, history; `--bar-h`; `[data-covers-bar]` keeps toasts down while present |
| Buttons in rows | `.btn-row`, `.btn-status` (`data-kind="error"`), `.btn-icon` | Centred row; reserved line for "takes longer" or an error; below 640px `.btn` wraps |
| Page load | `.page-load.is-on`, `.is-pending`, `[aria-busy="true"]` | Stripes on top, running light on a clicked link, dimmed region; shown after 150 ms (`.loading`, `.btn-status`, `.step-time` at once) |
| Fold | `details.fold` > `summary` (`.count`) + `.body`, `details.fold[data-key][data-open]` | Collapsible section; `shrippen.js` stores state, fires `kante:fold`, `Kante.folds(root)` |
| Menus in rows | `.menu .select`, `.menu .input`, `details.dropdown` in `.table-wrap` | Full-width fields; the menu escapes the frame |
| Feed and timeline | `ul.feed` (`.src`, `time`, `.is-compact`; hint rows: `.hint-card.is-row` > `.row-main` > `.title`, `.meta`; item rows: see below), `ol.timeline` > `li[data-tier]` > `.date-tile`, `.what`, `.state`; `time.date-tile` | Items with age; deadlines |
| Item row | `ul.feed` > `li.hint-card.is-row` > `label.check` (optional; its `.check-box` holds the tick `<svg viewBox="0 0 16 16"><path d="M2.5 8.5l3.5 3.5 7-8"/></svg>`, without it a checked box cannot be told in forced colours), `.cover-art.is-row` (a picture, or empty), `.row-main` > `.title`, `.meta`, `.pill`, `.actions` (one button); a checked box marks the row, no stripe without `data-tier`. Catalogue: `proposals/2026-12-kontor/bauteile.html` | A list of things to deal with one by one; in a narrow row (phone or column, under 36rem) the state stands below the line. It is for a list or a column with a width of its own, 220px or more: not for a table cell or a share of `1fr 1fr`. A button of text breaks between words; a button with an icon does not break one long word |
| Mode bar | `.modebar` > `button` / `a` (+ `small`), `.pager` | Tags with counts, scrolls sideways |
| Share rows | `.share` > `.row` (`.subject[data-kind]`), `.add` | Share dialog |
| Login | `.login-wrap` > `.login` (`.brand`, `form`, `.links`, `.is-wide`), `.login-secret`, `input.login-code`, `--login-min-h` | Login, setup, second factor |
| Link tile | `a.link-tile` > `svg` / `img` or `b.figure`, `.name`, `.pill`, `.hint` or `.text`; `--c` | A way on with an icon, or with a number and a sentence; beside a figure a long name wraps, a narrow tile puts the words below it |
| Launch tile | `.launch` > `.launch-icon` (`img.is-glyph`, `.emoji`, `.monogram`), `.launch-body` > `.launch-title`, `.launch-desc`, `.launch-tags`, `.launch-live` > `.launch-state`, `.launch-info`, `.launch-hints[data-tier]`, `.launch-trend`, `.launch-wide`, `.launch-detail`; `.launch-key`, `.is-first`, `--c`, `.launch-grid` (`--cols`, `--tile`), `data-size`, `ul.launch-items`, `a.link-tile` | Link tile with status, history, detail button (opens a detail dialog), sub-links |
| Start page | `label.search` (`span.engine`, `kbd`, `.search-empty`), `.weather`, `ol.weather-days`, `.rain-cols` | Search, weather |
| Drop tray | `.dropzone` (`.hint` while empty, `.is-armed`, `.is-over`) | Items wrap inside while dragging |
| Board | `.board-grid` > `.board-card` (`.is-start`, `.is-off`) > `.grip`, `.plan`, `.board-body` (`.board-name`, `.board-meta`, `.board-foot`), `.board-add` | Board overview |
| Tile editing | `.has-tools` > `.tile-tools` (`.grip`, `small`, `.gap`, buttons, `.is-danger`), `.tile-add`, `.tile-strip`, `.is-floating` | Tool band in edit mode (40 px on touch) |
| Settings topics | `span.topic-icon[data-topic]` (`overview`, `work`, `analysis`, `homelab`, `network`, `security`, `media`, `home`, `world`, `dev`, `links`) | Line icon before a group name |
| Player bar | `.player-bar` > `.player-title` or `.player-now` (`.cover-art.is-row`, `span` > `b`, `small`), `.btn-row`, `.range`, `.player-volume` (`.btn`, `.range`), `.player-close`, `[role=status]`; the app sets `--player-h` | What plays, at the lower edge, above the `.bottom-nav` (two rows on phones); page, sticky bulk bars, fixed bars and toasts stay clear of it. `.player-now` shows a small cover and two lines; up to 900px the volume keeps only its button, on a phone nothing: the device has its own. With a `[role=status]` text a phone shows three rows: the app measures `--player-h` again whenever the bar's height changes (e.g. `ResizeObserver`) |
| Current row | `.table tr[aria-current="true"]` | The running entry, drawn as a selected row |
| Narrow screen-reader only | `.sr-only-sm` | As `.sr-only`, below 640px only |
| Media signs | `span.media-icon[data-icon]` (`play`, `pause`, `back`, `next`, `volume`, `muted`, `gear`) | Signs in the buttons of a player, and the cogwheel of the settings, in the text colour |
| Wall display | `.wall-stage` (`.is-screen`, `.is-preview`) > `.wall-set` (`.is-fit`), `.wall-progress`, `.wall-pager` (`.is-on`), `.wall-blade`, `.wall-scan`, `.wall-tiles` > `.wall-tile`, `[data-wall-off]`; `js/kante-wall.js` | Screen-sized tile sets; `Kante.wall.run(name, from, to, {easing, tiles, force})` with fade, cut, stagger, flap, shutter, scan; `Kante.wall.pick()`; easing `standard`, `linear`, `quad`, `cubic`, `expo`, `soft`, `snap` or CSS; without `force`, reduced motion switches at once |
| Upright slider | `.range.is-vertical` > `input[type=range]`, `.range-out`; `--range-h` (8rem) | One channel strip, low end at the bottom; set several side by side. Wrap the slider alone: `.range` styles every `input` inside |
| Status line | `.status-line[data-state]` (`ok`, `warn`, `off`) | One line on what a setting does right now, `ok` and `warn` with a mark before the text; keeps its height while empty. A field's explanation is `.field-hint` |
| Help link | `a.help` with `aria-label` | The "?" of `details.help`, leading to a manual instead of unfolding |
| Plain card | `.plain-card` > `h2` / `h3` | Titled surface with the cut corner, no bar: a group of settings. A card with a state is `.tier-card` |
| Ring picker | `.ring-pick` (`--n`, `--r`) > `button[role=radio]` (`--i`), `.ring-pick-n` | Choice around a circle |
| Field suggestion | `.field-suggest[data-suggest-for]` > `button.field-suggest-pick[data-value]`, `.field-hint` | Suggested values under a field; a click fills it (`input`, `change`), `aria-pressed` marks the taken one; use `div.field` with `label for`, not `label.field` |
| Workbench | `.bench` (`.is-wide`) > `.bench-list` (`.bench-entry`, `aria-current`) + `.bench-desk` > `.bench-top`, `.bench-cols` > `.bench-col`, `.bench-pair` | List beside a sticky desk, stacked below 60rem |
| Desk with a document | `.bench-doc` > `.bench-main` + `.bench-side`, `.doc-view` | Fields left, document right |
| Document page | `.doc-reader` > `.doc-reader-bar` + `.doc-pages` > `.doc-page` (`.doc-mark`) | Pages with marks set by script |
| Picks and sum | `.picks` > `label.check.pick` (`.pick-thumb`, `.pick-text`, `.is-other`), `.sumbar` (`.sumbar-line`) | Pick a candidate; parts of a sum |
| State classes | `.is-active`, `.is-changed`, `.is-warn`, `.is-zero`, `.is-in`, `.hint` | Active tile; changed cell; warning note; empty sum; bar value inside the bar (also a progress bar); hint in a drop tray |
| Flow and facts | `.flow-node.done`, `.fact[data-tier]`, `.faq details`, `.stage`, `.band` | Done nodes, tiers |

Knust: `v1/knust-palette.css` holds Kante's colours, roles, tints, data palette, map roles and greys as `--shr-*` (+ `-rgb`), dark and Leinen; generated by `tools/build-knust.py` and copied into `kimai/knust/`.

### Kante Gold

The noble variant, opt-in via `<html data-kante="gold">`, **only for Kintsugi** (see [`AGENT-RULE.md`](AGENT-RULE.md)). Kante is the workshop; Kante Gold is the lacquer and the gold leaf on it: the same components, classes, sizes and roles, finer executed. Kintsugi mends breaks with gold, Kante is named after its break, the cut corner: in Gold **the cut is gilded**. Dark only.

| | Kante | Kante Gold |
|---|---|---|
| Ground, cards, text | Gruvbox `#141312`, `#2a2826`, `#ebdbb2` | urushi `#14110f`, lacquer `#1c1815`, paper `#efe8d8` |
| Primary | yellow `#fabd2f` | gold `#d4a640` (8.4:1); pale gold `#e8d4a6` as `--accent` |
| Focus, links, info | cyan `#5ccfc4` | patina `#8fb8aa` (verdigris, gold's counterpart on metal) |
| Success, warning, error, tags | aqua, orange, red, purple | jade `#97ad7a`, copper `#d08a55`, cinnabar `#d0705a`, ume `#c497a8` |
| Titles and figures | Rajdhani 700, uppercase | Spectral 500, uppercase, +0.06 em; figures lining and tabular |
| Controls | Rajdhani | Rajdhani 600 (`--font-control`) |
| Cut edges | cut | cut with a 1.6 px gold line (`--gild`) on `.ch`, `.feat`, `.callout`, `.codeblock`, `.table-wrap`, cards, dialogs, `.login` |
| Bars, frames | 4 px, `--bg2` | 2 px (`--bar`), gold hairlines (`--gold-line`, gold at 32 %) |
| Tabs | yellow fill | gold text with a 2 px gold underline |
| Busy | marching hazard stripes | slow gold shimmer (2.6 s) |
| Motion | 120 / 200 / 450 ms, snap with overshoot | 160 / 280 / 700 ms, glide without overshoot |
| Ground | plain | crackle ground behind the page (gold at 5 %, drifting 160 s; still without motion) |

All text colours reach 4.5:1 on ground, cards and fields (ash `#a39885` 5.7:1 on `--bg1`, cinnabar as text `--red-text` 6.3:1). Gold is precious: up to 10 % of a view and one gold fill per view (the primary action); gold is line and type, not surface. Spectral (SIL OFL) comes with `fonts.css` as woff2 (Latin subset). Tokens in `tokens/variables.css` (`:root[data-kante="gold"]`) and `palette.json` (`gold`), the details in `css/kante-gold.css`. No QML yet: Kintsugi is web only; `KanteStyle.Kind.Gold` comes with the first app that needs it.

### Kante Light

The quieter variant for apps that should sit next to Breeze / Kirigami apps and still read as Kante. **Every color comes from the platform:** in Qt `KanteStyle` forwards `Kirigami.Theme` live (any color scheme, light or dark, switched at runtime); on the web the Breeze palette follows `prefers-color-scheme`. Kante contributes shape and type only:

| From the platform | From Kante |
|---|---|
| All colors (text, surfaces, highlight, positive/neutral/negative) | Top-right cut corner and accent bar (in the highlight color) on cards and tiles |
| Buttons (but the primary one: Kante fills it in the highlight at 4.5:1 to its label, 1.27), fields, check boxes, switches, menus, dialogs | Page and app titles in uppercase Rajdhani (`titleFont`, `KantePageTitle`, `KanteHeading { pageTitle: true }`) |
| Body text and card headings (system font) | Figures (times, durations, counts) and section labels in JetBrains Mono, sections with a thin rule |
| Other headings (`KanteHeading` without `pageTitle`) | The Kante layouts an app offers (tiles, time lines) |

- Qt: `KanteStyle.kind = KanteStyle.Kind.KanteLight`. `KanteStyle.active` is true for Kante and Kante Light (shapes, type, layouts); `KanteStyle.themed` only for Kante (palette, control skins). Views branch on `active` for layout and read colors from the roles, which stay the theme's in Kante Light. Control wrappers and skins only draw in `themed`.
- Web: `<html data-kante="light">` with the regular stylesheet. Colours in `tokens/palette.json` (`kanteLight`), written into `tokens/variables.css` (Breeze light, and dark under `prefers-color-scheme: dark`), shape and type rules in `css/kante-light.css`. App CSS uses the roles (`--primary`, `--on-primary`, `--hl`, `--bg-panel`, …), never `--yellow` for "active".
- Kante Light's colors stand in `palette.json` (`kanteLight`, light and dark), like the other themes; the platform owns them, they follow Breeze.

### Web ↔ app

Both sides use the same palette values: `tools/build-variables.py` writes the web's colours from `palette.json`, so they cannot drift apart. Apps add alpha to surfaces, because a translucent or blurred platform ground sits behind them.

| Role | Web (CSS) | App (`KanteStyle`) | Dark | Light (Leinen) |
|---|---|---|---|---|
| Page ground | `--bg-void` / `--bg0` | `backgroundColor` | `#1d2021` | `#f0e9d6` |
| Card | `--bg-panel` | `cardColor` | `--bg1` at 60 % | `--bg1` at 70 % |
| Sunken (fields, tracks) | `--field` / `--bg-hard` | `sunkenColor` | `--bg-void` at 50 % | `--bg-hard` at 60 % |
| Border | `--bg2` | `frameColor` | `--fg1` at 16 % | `--fg1` at 18 % |
| Body text | `--fg1` | `textColor` | `#ebdbb2` | `#3c3836` |
| Headings | `--fg0` | `strongTextColor` | `#fbf1c7` | `#282828` |
| Secondary text | `--fg2` / `--fg3` | `mutedTextColor` | `#bdae93` (on glass) | `--fg2` |
| Accent (primary, active) | `--yellow` | `accentColor` / `accentTextColor` | `#fabd2f` | fill `#d79921`, text `#8a5a00` |
| Success / warning / error | `--aqua` / `--orange` / `--red` | `positive…` / `neutral…` / `negativeTextColor` | bright | darkened |
| Links, info | `--cyan` (`--link`, `--info`) | `infoColor` | `#5ccfc4` | `#0f6b66` |
| Picture areas (monitors, previews) | `.stage` | `stageColor` / `stageTextColor` (every kind), labels on them `stageLabelColor(name)` | `#282828` / `#ebdbb2` | the same: stays dark |
| Cut corner | `--chamfer` (16px) | `chamfer`, `chamferSmall` | 16 / 10 px at a grid unit of 18 | same |
| Headings font | `--font-heading`, uppercase | `headingFont(size)` | Rajdhani 700, +0.08em | same |
| Labels | small uppercase mono | `labelFont()` | JetBrains Mono, +0.14em | same |
| Figures | `--font-mono` | `monoFont(size, bold)` | JetBrains Mono | same |

### Rules for apps

- **System is the default and stays pixel-identical.** Every Kante change is a `Binding { when: KanteStyle.active }` (shapes, type, layouts) or `when: KanteStyle.themed` (palette, controls) or a part that is only visible in Kante; nothing is assigned once. Switching back restores the platform look.
- **Draw over, do not mutate.** Wrappers and skins hide the platform part (opacity) and draw their own frame, text or indicator. Rebinding a control's `font` or `color` does not restore reliably when the app starts in Kante.
- **Tint, do not paint.** Kante never paints the window or popup ground of a translucent host (Plasma blur); surfaces are tints (card 60 %, sunken 50 %, dialog 97 %). Colour only in small opaque areas: project bars, chart segments, the accent timer, primary buttons.
- **Muted text one step lighter on glass** (`#bdae93`), 4.5:1 against the darkest tint.
- **Shape:** square controls, cut top-right corner on cards and dialogs only, accent bar on top of active cards and dialogs.
- **Type:** titles and buttons uppercase Rajdhani, figures and small labels JetBrains Mono, body text stays the platform font.
- **Brightness follows the platform theme** (dark Gruvbox / light Leinen); an app that forces a dark platform style sets `preferDark`, one that offers Leinen as a choice sets `preferLight`.
- **Material style (Android):** set `KanteStyle.materialStyle`. Kirigami then takes its colors from the Material attached properties, so hand Kante's colors to those on the window; `KanteScope` stays off, because Kirigami's Material bridge would pin `Material.theme` Light and fixed colors on every item whose Kirigami colors change.
- **Restore, do not freeze:** a `Binding` restores a color as a fixed value. For theme colors that must follow the platform again (`Kirigami.Theme` in `KanteScope`), assign `undefined` to reset them.
- **Test both kinds:** `tools/check-qml.sh` loads every component in System and Kante and checks that switching back restores the heading.

---

## Badge format

For shields.io badges in READMEs and landing pages:

```
https://img.shields.io/badge/<label>-<value>-<valueColor>?labelColor=1c1c20
```

| Badge | Value color | Example |
|---|---|---|
| Version | `e8dcc4` | `version-0.2.0-e8dcc4?labelColor=1c1c20` |
| Tech/platform | `5ccfc4` | `Plasma-6-5ccfc4?labelColor=1c1c20` |
| License | `a89984` | `license-GPL--3.0-a89984?labelColor=1c1c20` |

---

## Social preview / OG image

`docs/social-preview.png` in every project, referenced by `og:image` (plus `og:image:width/height` and `twitter:card=summary_large_image`). Generated, not hand-made: `python3 overview/tools/make-social.py [id ...]` (from the root of shrippen.github.io) renders it from the project's `docs/icon.svg` (needs chromium). Run it again after a logo change. Also upload it under Settings → Social preview of the GitHub repo.

- **Size**: 1280×640 px
- **Background**: `--bg-hard` (`#1d2021`)
- **Logo**: colour version (`icon.svg`), centered, 144 px
- **Title**: project name in Rajdhani 700, uppercase, spaced, `--fg0`, up to 76 px (shrinks for long names)
- **Tagline**: `--fg2`, 26 px, system sans
- **Bottom strip**: `--bg2` line at 580 px, then `--fg3` mono line `github.com/shrippen/<repo>`

---

## Using in another project

**Landing page**: link the central stylesheet — no copy, changes propagate to every page:

```html
<link href="https://fonts.googleapis.com/css2?family=Rajdhani:wght@500;600;700&family=JetBrains+Mono:wght@400;500&display=swap" rel="stylesheet">
<link rel="stylesheet" href="https://shrippen.github.io/v1/shrippen.css">
<script src="https://shrippen.github.io/v1/shrippen.js"></script>  <!-- in <head>, not deferred -->
```

`shrippen.js` handles the language switch, the nav brand reveal and the copy button. Pages are **English by default** with a DE switch: every visible text exists twice (`lang="en"` / `lang="de"`), the choice is stored in `localStorage`. The project name in the nav fades in once the hero has left the viewport. The hero carries a **watermark**: `<img class="hero-wm" src="icon-mono.svg" alt="" aria-hidden="true">` as the first child of `header.hero` (huge, 7 % opacity, bleeding off the right edge and, on a short hero, below it; scrolls with the page, never fixed). The page ends with a **signature footer** (`footer.foot`): the colour logo (`icon.svg`), project name and tagline, two link columns (Project / Source) and, under a short yellow line, license · author · version. A project that is not ready yet puts a full-width **banner** (`.banner` with `.banner-inner`, `.banner-title`, `.banner-text`; `.banner-danger` for red) as the very first element of `<body>`, above the nav. Hazard stripes on its top and bottom edge come from the component itself. A vibe-coded, experimental or unofficial project shows one notice as `<div class="section"><div class="callout callout-warn">` that is always the **first element in `<main>`**, before the facts strip and the features. A project built on or forked from another one adds “based on” or “fork of” to the footer's license line, and the name is always a link to the upstream repository (in both languages, for example `<span lang="en">based on <a href="…">name</a></span><span lang="de">basiert auf <a href="…">name</a></span>`). On tablet and phone (≤900px) the hero is one column: `<br class="split">` line breaks in the name are dropped, so the name is written out in full, and its size follows the width (`--title-size-narrow`, about `154/longest-word-length` vw).

**Every landing page carries the Umami tracker** in its `<head>`, the same tag with the same website ID on all pages (`<script defer src="https://um.arianw.de/script.js" data-website-id="056d39ee-6a9d-4b14-9902-5a1ac399df08"></script>`); it is already in the template, so do not remove or change it. The local preview strips the script, so visits there are not counted. The `Content-Security-Policy` line above it lets only scripts of this site and of the counter run: own scripts go into a file, not into the page. Start from `templates/landing.html`. Components: nav (with `.lang` switch), facts strip (`.facts`), showcase rows (`.showcase`, screenshot beside text), architecture flow (`.flow`), input-syntax tokens (`.tokens`), FAQ (`.faq`), `<kbd>`, hero (big name left, yellow install box and screenshot right, both the same width), buttons, feature boxes with a colour bar on top (`data-tier="red|yellow|blue"`), prose section, steps, table, codeblock, callout, footer with a short yellow line. Boxes have the top-right corner cut (`--chamfer`), the install box also the bottom-left. Page ground is `--bg-void`, cards are `--bg-panel`. Breaking changes ship as `/v2/`; `/v1/` stays stable.

**Kimai (Knust)**: [`kimai/knust`](kimai/knust/README.md) takes its colours from `knust-palette.css` (also at `https://shrippen.github.io/v1/knust-palette.css`); only its Tabler mapping is written by hand. A colour changes in `tokens/palette.json`, then `./build.sh`, which copies the file into `kimai/knust` (never edited there).

**Plasma widget / Kirigami app**: follow the platform theme by default and use the shared accent (`#E8DCC4`) only for brand elements; for the opt-in Kante style use `qml/Kante` (see [Kante in apps](#kante-in-apps-qt-quick--kirigami)). Do not import CSS.

**README badges**: use the badge format above.

**Icons**: follow the icon language (24×24 viewbox, cream mark, themed variant).

---

*Palette derived from [Gruvbox](https://github.com/morhetz/gruvbox) by morhetz (MIT). Adapted with a warm-cream brand accent for the shrippen project family.*

## License

MIT, see [LICENSE](LICENSE). Exceptions: `kimai/knust` and `kimai/kit` are GPL-3.0-or-later, the fonts are under the SIL Open Font License 1.1, the map libraries in `js/map` keep their own licenses (`js/map/LICENSE-*.txt`).
