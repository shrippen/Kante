# Kante

*Paths in this document are relative to the repo root; `./build.sh` builds everything. This repo also holds Knust, Kante's spinoff for Kimai ([`kimai/knust/`](kimai/knust/README.md)), and the Kimai plugin UI kit ([`kimai/kit/`](kimai/kit/README.md)); [`agent.md`](agent.md) has the map. The overview page and the demo data live in [shrippen.github.io](https://github.com/shrippen/shrippen.github.io) (`overview/`, `demo/`), which also serves this repo's `docs/v1/` at `https://shrippen.github.io/v1/`.*

Shared design language for [shrippen](https://github.com/shrippen) projects, **one style for the web and for apps**: the same palette, type, shapes and roles on landing pages (CSS) and in Qt Quick / Kirigami apps and Plasma widgets (QML). The name is the signature shape: every box has its top-right corner cut (*Kante*, edge).

This document defines the **palette, typographic rules, icon style, landing-page layout and app foundation** that make the family feel cohesive. `tokens/palette.json` is the single source for both sides; see [Kante in apps](#kante-in-apps-qt-quick--kirigami).

Gruvbox-inspired, warm, dark-first.

> **Rule for every project.** The GUIs of all shrippen projects are generated from Kante, not inspired by it; a missing element is added to Kante first. Only the Kimai plugins are different: they use Knust, Kante's spinoff for Kimai. The rule text for the projects' `agent.md` is in [`AGENT-RULE.md`](AGENT-RULE.md).

---

## Quick reference

| Token | Hex | Role |
|---|---|---|
| `bg-hard` | `#1d2021` | Deepest background (hero, code blocks) |
| `bg0` | `#282828` | Page / widget background |
| `bg1` | `#3c3836` | Cards, elevated surfaces |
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

Landing pages do not need them; apps do (used by the Kader companion UI). They follow the theme roles (`--field`, `--score`, `--hl`, `--scrim`; in QML also `KanteStyle.tagColor` for topics and tags and `KanteStyle.warningColor` for mild warnings), so they work in the dark default and in the light theme. Image stages stay dark in both themes on purpose (judging colour on a beige ground is misleading); in QML `KanteStyle.stageColor`. On the web such a surface takes the dark values from `--dark-<token>` (`--dark-bg0`, `--dark-fg1`, `--dark-scrim` …), which no theme re-sets. Tiers (`data-tier`): green `--aqua`, yellow `--warn` (orange, since 1.13), red `--red`. Colour labels (`data-label="green|yellow|red|blue|purple"` on `.tile`, `.band`, `.strip button`, `.fact`, `.progress-bar > i`) show a named colour that is the data itself, e.g. Kader's groups, which become darktable / Lightroom colour labels: yellow stays yellow. Status is never colour alone. Reference cards live in `ds-bundle/components/App/`. Behaviour (dragging, handles, locking) is the app's job.

### Local theme override rule

> Plasmoids **never hardcode** these hex values for interactive UI. Body text, highlight, selection, buttons, and scrollbars come from `Kirigami.Theme.*`. The shared palette is for **accent elements that survive a theme switch** — icon color fills, priority bands, project/label hashes, and the brand mark in the About/config header.

Landing pages, README badges, social-preview images, and documentation use the full shared palette directly.

> **Exception: the opt-in Kante style in apps.** When a widget or app offers Kante as a style and the user picks it, colours come from `KanteStyle` (`qml/Kante`), generated from the same tokens — never hardcoded in the app. The platform theme stays the default.

---

## Typography

| Context | Stack | Weight | Size guidance |
|---|---|---|---|
| Landing hero heading | `'Rajdhani', var(--font-sans)` | 700 | `clamp(2.2rem, 5vw, 3.4rem)` |
| Section headings (h2, h3) | `'Rajdhani', var(--font-sans)` | 600 | `1.3rem` / `1rem` |
| Feature card headings | `'Rajdhani', var(--font-sans)` | 600 | `1rem` |
| Body | System sans (`-apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Oxygen, Ubuntu, Cantarell, sans-serif`) | 400 | `1rem` / `16px`, line-height `1.6` |
| Code / commands | `'JetBrains Mono', 'Fira Code', 'Cascadia Code', Consolas, monospace` | 400 | `0.85rem` |
| Plasma widget | `Kirigami.Theme.defaultFont` | — | Let Plasma decide |

[Rajdhani](https://fonts.google.com/specimen/Rajdhani) is the shared heading typeface — squared, condensed, slightly futuristic. It loads via Google Fonts (`wght@600;700`) on landing pages. Body text stays on the system sans stack for readability and zero FOUT. Plasma widgets ignore Rajdhani entirely and use `Kirigami.Theme.defaultFont`.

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
│         Icon (88px)          │
│        Project Name          │
│     One-line tagline         │
│   [version] [tech] [license] │
│                              │
│  ┌────────────────────────┐  │
│  │  Install one-liner     │  │
│  │  [copy] [download]     │  │
│  └────────────────────────┘  │
│   [Primary CTA] [GitHub]     │
├──────────────────────────────┤
│       Screenshot / demo      │
├──────────────────────────────┤
│   Feature grid (2–3 cols)    │
├──────────────────────────────┤
│   Prerequisites / How it     │
│   works (prose list)         │
├──────────────────────────────┤
│   Changelog (#changes, 1.17) │
├──────────────────────────────┤
│         Footer               │
│  license · author · issues   │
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

Every landing page imports these variables (or copies them):

```css
:root {
  /* Backgrounds */
  --bg-hard:  #1d2021;
  --bg0:      #282828;
  --bg1:      #3c3836;
  --bg2:      #504945;

  /* Foregrounds */
  --fg0:      #fbf1c7;
  --fg1:      #ebdbb2;
  --fg2:      #d5c4a1;
  --fg3:      #a89984;

  /* Accent */
  --accent:   #e8dcc4;

  /* Semantic */
  --blue:     #83a598;
  --aqua:     #8ec07c;
  --green:    #b8bb26;
  --yellow:   #fabd2f;
  --orange:   #fe8019;
  --red:      #fb4934;
  --purple:   #d3869b;

  /* Layout */
  --max-w:    860px;

  /* Type */
  --font-sans: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Oxygen,
               Ubuntu, Cantarell, sans-serif;
  --font-mono: 'JetBrains Mono', 'Fira Code', 'Cascadia Code', Consolas, monospace;
}
```

### Rules

- **Background**: `--bg0` for the page, `--bg1` for cards/elevated, `--bg-hard` for hero gradient or code blocks.
- **Text**: `--fg1` body, `--fg0` hero heading only, `--fg2` secondary, `--fg3` footer/placeholders.
- **Links**: `--link` (cyan). **Primary buttons**: `--primary` (yellow) with ink; hover one step lighter (`--yellow-hi`), pressed `--yellow-lo`.
- **Install card**: `--bg1` surface, `--bg2` border, `--bg-hard` inner code box, command text in `--blue`.
- **Copy button**: `--bg2` bg, on success flash `--aqua` border + text for 1.5 s.
- **Icons in feature cards**: inline SVG (`.feat-icon`, 24×24, stroke `currentColor`) — no emojis.
- **Feature grid**: `--bg1` cards, `--bg2` border, `1.2rem` gap, `auto-fit minmax(240px, 1fr)`.
- **Screenshot**: cut corner, `1px --bg1` border, no shadow (`clip-path` would cut it off).
- **Badges**: shields.io with `labelColor=1c1c20` and value color `fabd2f` (version), `5ccfc4` (tech tag), `a89984` (license); on pages prefer `.sticker`.
- **OG image**: dark card on `--bg-hard`, project icon centered, name below in `--fg0`, tagline in `--fg2`.
- **Max content width**: `--max-w` (`860px`). Centered with `margin: 0 auto`.
- **No light mode** for landing pages (matches the dark-first palette). Apps may opt in to the Light theme below; Plasma widgets use whatever the user's Plasma theme provides.
- **Changelog**: every release adds an entry at the top of `#changes` (`.changelog`, 1.17), in every language of the page: a lead, the changes grouped as new, improved, fixed and note (and breaking), and a screenshot or diagram per visible change. Older entries go into `details.changelog-more`.
- **Mobile**: Install command box font shrinks to `0.75rem`, hero padding reduces. Feature grid collapses to 1 col.

---

## Shape, sizes and motion (Kante 1.4)

| Rule | Detail |
|---|---|
| Heights | `--h-s` 32, `--h-m` 40, `--h-l` 48 px for every control (buttons, fields, tabs, segments); below that only `--h-xs` 24 (chips, pills, stickers, inline buttons, toast actions; `--h-s` on touch) and `--h-mark` 20 (counters, hint counts, the help "?") |
| Cut | `--chamfer` 16 px on surfaces, `--cut-m` 10 px on buttons, tiles, tabs, menus, `--cut-s` 6 px on small parts. A second cut bottom-left only on primary and danger buttons, the dialog and the install box. The shape is written once, as `--cut-shape` (and `--cut-shape-2` for two cuts) in `css/components.css`: a surface sets `--cut` to its depth and takes `clip-path:var(--cut-shape)`; `tools/check-clip.py` tests every surface |
| Holes | Fields are sunk into the surface and stay rectangular, with a 2 px bottom edge; on focus the edge turns cyan and the field gets `--cyan-tint` |
| Bars | 4 px for state and tier on every surface and bar (edit bar, bulk bar), 2 px for lines, underlines and popups (menu, combo list, help), 1 px for borders |
| Focus | Cyan, 2 px. Outside with a small gap, or inside on cut shapes (`clip-path` cuts an outer ring). Tiles and linked cards show four cyan brackets |
| Markers | Square: pill dots are squares, the radio is a diamond. Round are only icons |
| Titles | `--title-s` (cards, rows, tiles, bars), `--title-m` (blocks, sheets, dialogs, login), `--title-l` (app page); Rajdhani 700 uppercase, `--title-track` |
| Tiers | `green` aqua, `yellow` = warning = `--warn` (orange), `red` danger, `blue`/`cyan` info. The same on every app element: tile, band, strip, progress, tier and hint card, timeline, launch counts, status, callout, toast. In an app yellow is never a warning: it is the primary action; a card or hint that is only emphasised (the main thing on a page, the main kind of hint) is `data-tier="primary"` on `.tier-card` / `.hint-card`. A colour that is the data itself (a colour label) is `data-label`, not a tier. Landing pages: `.feat` and `.fact` tiers are the priority-band rotation (red, yellow, blue), decoration without a state, so their yellow stays yellow |
| Chosen vs marked | **Yellow (`--primary`) is the chosen value of a control**: one of a few (tab, segment, page, radio, ring mark). **Cyan marks entries**: filters, multi-select, list rows, edit mode (mode bar, filter chips, chip pick, option cards, selected rows). Fills that mean "active" use `--primary` with `--on-primary`, never `--yellow` (`tools/check-tokens.py` fails on it) |
| One primary per view | At most one filled primary button per view or dialog. Actions repeated per list item (hint cards, rows) are outline or quiet buttons |
| Buttons | `.btn-accent` (primary), `.btn-outline`, `.btn-danger`, `.btn-data` (cyan, mono), `.btn-quiet`; `.btn-primary` / `.btn-ghost` inside the yellow box; sizes `.btn-sm` / `.btn-lg`, `.btn-icon`, `.btn-group`, `.is-busy` |

**Motion** is warm and mechanical, modelled on devices (keys, tubes, counters, tabs, lamps), never glitch. It lives in one block at the end of `css/components.css` under `prefers-reduced-motion: no-preference`; entrances also need `html.motion`, which `shrippen.js` sets, so without the script nothing is hidden. Durations `--dur-fast` 120, `--dur` 200, `--dur-slow` 450 ms; easings `--ease-out`, `--ease-snap`. Motion that loops forever changes only `transform` or `opacity`, which the compositor runs; a moving pattern is a wider copy on a pseudo-element, shifted (`tools/check-motion.py`). In QML it moves one item, not a binding per child.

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

### What the module has

| Part | Purpose |
|---|---|
| `KanteStyle` | Singleton: all colour, font and shape roles. `kind` System and KanteLight forward `Kirigami.Theme` colours; Kante reads `KantePalette` (dark, or "Leinen" when the platform theme is light; `preferDark` forces dark, e.g. Android Material Dark; `preferLight` forces Leinen, e.g. an app's style setting). `corners`: `Cut` (default) or `Stepped`, see below |
| `KanteOutline` | Singleton: the outline of every cut surface, `Cut` or `Stepped`, for a component that draws its own shape |
| `KantePalette` | Generated from `tokens/palette.json` (`tools/build-qml.py`), never edited by hand |
| `KanteFocusFollow` | Keeps the keyboard focus in view in a Flickable (1.49) |
| `KanteFocusTrap` | Keeps Tab and Shift+Tab inside a sheet or overlay in the page while it is shown; the page behind is disabled or hidden, the focus goes back to `returnTo` (1.51) |
| `KanteScope` | Hands the Kante colours to an item's `Kirigami.Theme`, so plain controls below follow, disabled ones included (1.51). Popups need their own; `popup` themes a popup's or drawer's ground with its content |
| `KanteWindowScope` | A `Kirigami.ApplicationWindow`'s whole colours: a `KanteScope` on its `contentItem` (`shallow` for apps whose pages have scopes of their own) plus a scope on each global toolbar (1.78) |
| `KanteCard` | Card with the cut corner and an optional accent bar (`chamfer`, `barColor`) |
| `KanteButton`, `KanteToolButton`, `KanteTextField`, `KanteTextArea`, `KanteHeading`, `KanteDialog` | Wrappers: the platform control in System; in Kante square, uppercase Rajdhani, sunken fields, accent-filled primary (`emphasis`) |
| `KanteCheckSkin`, `KanteFieldSkin`, `KanteSliderSkin`, `KantePopupSkin`, `KanteMessageSkin`, `KanteDialogSkin`, `KantePageTitle` | Skins placed *inside* an existing control (check box, radio button, switch, combo/spin box, text area, slider, menu, `Kirigami.InlineMessage`, Kirigami dialog, page header). `KanteSliderSkin` follows the slider's `orientation`: with `Qt.Vertical` (a fader) the track runs along the height, filled from the bottom |
| `KantePullToRefresh` | Pull to refresh for a `Kirigami.Page` with a `QQC2.ScrollView` |
| `../KantePlasma` | `KantePlasmaButton`, `KantePlasmaToolButton`, `KantePlasmaHeading`: the same wrappers on PlasmaComponents3 / PlasmaExtras for Plasma widgets |
| `fonts/` | Rajdhani 600/700, JetBrains Mono 400/500 (SIL OFL), loaded by `KanteStyle`, never installed; Bravura (SIL OFL, `OFL-Bravura.txt`), loaded only by the notation components (1.23) |

### Stepped corners

`KanteStyle.corners: KanteStyle.Corners.Stepped` ends every cut surface as a pixel stair instead of the slant, for an app whose pictures are pixel art; set it once, `Cut` is the default. All four corners go in by two steps of `KanteStyle.cornerStep` (4 px at a grid unit of 18), one step on a surface lower than 32 px; tabs step only their upper corners. The edges are whole pixels without antialiasing. Accent bar, border, focus ring, running light and the frames of a hovered, selected or picked tile follow the stair; the hover lift of a link card stays, the cut does not grow. Sizes and click areas are the same, with three exceptions: a menu or combo list with little padding gets up to two steps more above and below (`KantePopupSkin`), a tile's picture stands one step in from the sides, and a very small speech bubble is a little larger, as its tail starts clear of the corner stair. Controls step too: fields (text, area, combo, spin, date, time, search, tag picker), `KanteSegmented` (the end fills follow), chips, `KanteMessage` and the steps of `KanteSteps` with their frames; a field's bottom edge and a side or top bar end between the stairs. Still square: everything in System; check boxes, the sign of a step, a compact chip, `KanteCommandBox`, an empty state without a bar; the focus brackets of tiles and steps (`KanteBrackets`), which stand on the corners; the left edge bar of a `KantePath` node. A component with its own shape takes it from `KanteOutline.points`; what an app lays along a card's edge stays inside with `KanteOutline.reach`. Apps only: the web keeps the slant.

### Components added in Kante 1.4

Everything from the web catalogue that makes sense in an app, with the same shapes, sizes (32 / 40 / 48 px), 4 px bars, cyan focus and the chosen motion. Pure-drawn components (pill, counter, tab bar, …) draw in every kind with the `KanteStyle` roles, so in System they follow the platform colours and have no cuts and no motion; wrappers and skins still show the platform control in System. `demo/Gallery.qml` shows all of them (`qml -I qml qml/demo/Gallery.qml`); `KantePlasmaButton` is generated from `KanteButton` by `tools/build-qml.py`.

| Component | Purpose | Motion (web idea) |
|---|---|---|
| `KanteButton` | `emphasis` Normal / Primary / Destructive / Data / Quiet, `size` Small / Medium / Large, `busy`, `raised` | cut opens on hover (A01), press 1 px in, `raised` presses into a hard shadow (A02) |
| `KantePolygon`, `KanteCard` | cut shapes; card with `chamferBottom` (double cut) and `interactive` (link card) | card lifts and opens its cut on hover (A19) |
| `KanteBrackets` | four cyan corners that lock onto a target | focus of `KanteTile` (A03) |
| `KanteTextField`, `KanteTextArea`, `KanteFieldSkin` | 2 px bottom edge, cyan on focus, `invalid` | colour change |
| `KanteCheckSkin` | box with a drawn tick, diamond with snapping core, snapping switch | A15, A18 |
| `KanteTabBar`, `KanteSegmented`, `KanteSteps` | notched tabs with counters, segmented control, process steps | yellow tab slides (A11) |
| `KantePill` (narrower than its text it ends with "…"; `decorative`: skipped by screen readers), `KanteCounter`, `KanteSticker`, `KanteLamp`, `KanteHud` | status, counts, paper labels, status lamp, HUD line | breathing / ticking lamp (A16), teleprinter (A07) |
| `KanteOdometer` | mechanical counter | reels roll (A06); `pace: Live` for a value that changes often: all reels at once, `KanteStyle.duration` |
| `KanteProgressBar`, `KanteLoader`, `KanteSkeleton`, `KanteHazard` | bar, segment display, indeterminate stripes, three squares, placeholder | marching stripes (A08), segments switch on like lamps (A10) |
| `KanteCallout`, `KanteToast`, `KanteBanner`, `KanteEmptyState` | notes, toasts, status banner, empty / offline / plugin-missing state | toast slides in with a life line (A14) |
| `KanteTile`, `KanteRunner` | image tile with tier bar, selection, focus brackets; running light around a working surface | A21 |
| `KanteReveal`, `KanteAppear`, `KanteTube`, `KanteScrollMeter` | scan reveal, lamp-style entrance (cascade), tube glow, scroll meter | A04, A17, A09, A20 |
| `KanteLiveText`, `KanteLiveLine`, `KanteDropZone`, `KanteSettle` | live value with change strip and count-up, the bottom-edge line for fresh and stale data, drag placeholders (gap, cell), drop settle; `KanteTile` gets `fresh()`, `stale`, `editing`, `picked` | L1 to L5 |

Not in QML: the sliding nav brand bar (A22) and the web-only catalogue parts (nav, footer, showcase, faq, code, flow). All motion follows `KanteStyle.motion` (bind it to the app's animation setting) and the platform's animation speed; `KanteStyle.animate` is false in System.

Colours: cyan is `focusColor` and `infoColor`; `selectionColor` is the ground of a selected row or focused field; `accentHoverColor` / `accentPressedColor` step the primary fill; `onStateColor` is the text on a state fill. Leinen now has the same yellow primary fill (ink `#141312`) as the dark theme.

### Added in Kante 1.5 (from the project integrations)

Everything Andon, Kader, Plasmai, Kurrent and FrameWidge had kept locally because Kante lacked it, plus the bugs the integrations found. The evaluation with every decision (built, stays local, deferred) is [`proposals/2026-09-stil/ergaenzungen.html`](proposals/2026-09-stil/ergaenzungen.html).

**Fixes.** Entrances hide only elements that `shrippen.js` marked at load (`data-entrance`), never later inserts; `data-own-lang` on `<html>` switches Kante's language handling off; native `<dialog class="dialog">` is hidden while closed; `.ground-yellow` gives buttons the focus ring of the install box; the nav ground follows the theme; `fonts.css` + `fonts/` for offline apps; QML: `KanteDialogSkin` is a QtObject (no dialog content), non-editable combo boxes are read-only, spin box arrows are drawn, `KanteStyle.scrimColor`.

**Tokens.** `--tint-1/-2/-hl/-hl-2/-warn` (translucent steps for hover, drop targets, selection), `--d1…--d6` (data palette in chart order), `--paper` / `--on-paper`; QML `tint1Color … tintWarnColor`, `dataColor(i)`.

| Element | Web | QML |
|---|---|---|
| Chip (entity, filter) | `.chip`, `.chip-x`, `.chips-row` | `KanteChip` |
| Swatch with origin ring | `.swatch[data-src]`, `.swatch-grid` | `KanteSwatch` |
| Table: numbers, group row, total | `.table .num`, `.group-row`, `tfoot` | – |
| Charts | `.chart`, `.spark`, `.uptime`, `.legend`, `.heat` | `KanteBarChart`, `KanteLineChart`, `KanteScatterChart`, `KanteSparkline`, `KanteHeatmap`, `KanteHeatGrid` |
| Month grid | `.cal` | `KanteCalendarGrid` |
| KPI with change | `.kpi`, `.delta` | `KanteKpi` |
| Wide KPI with spark line | `.kpi` > `.spark` from 24rem content width on (container query on the `.kpi`): figures left, the line right; the value stays on one line | – |
| Bulk bar | `.bulk-bar` | `KanteBulkBar` |
| Sheet | `.sheet` | `KanteSheetSkin` |
| Drawer over a dialog | `.sheet.is-drawer` in a positioned parent, a `.scrim` right before it; inset on the right, one surface step raised (`--bg1`), cut top left; slides in, `.is-leaving` slides it out | `KanteSheetSkin` with `drawer: true` |
| Setting row | `.setting` | `KanteSettingRow` |
| Day strip | `.day-strip` | `KanteDayStrip` |
| Status light | `.status[data-state]`; `button.status` opens its entry (`aria-pressed="true"` the open one); `a.status` chooses one (`aria-current`, 1.46), `.status-row` lines them up | `KanteStatusLight` |
| Board editor parts | `.tile-add`, `.grip`, `.tile-strip` | – |
| Clock | `.clock` (SVG classes) | `KanteClock` |
| Command palette, link tile | `.palette`, `a.link-tile` | – |
| List row | `.list-row` | `KanteListRow` |
| Map frame and pin | `.map-frame`, `.map-pin` (`[data-state]` ok, warn, bad); a vector map with `js/kante-map.js`: `.map-frame[data-map][data-map-source]` (see below) | – |
| Command line with copy | `.cmd-row.is-plain` | `KanteCommandBox` |
| Toggle button, inline button | `.btn[aria-pressed]`, `.btn-inline` | – |
| Option card, dropdown, toast stack | `.option`, `details.dropdown`, `.toast-stack` | – |
| File input, wrapping label, section label | `.input[type=file]`, `label.field`, `.h-label` | – |
| Dismissible callout with actions | `.callout.has-x` + `.callout-x` | `KanteCallout.dismissible`, `actions` |
| Flow node done, fact tier | `.flow-node.done`, `.fact[data-tier]` | – |
| Pill over an image | `.pill.is-solid` | – |
| Tabs: icons, names, drawn signs, scrolling, counter kinds | – | `KanteTabBar` (`icons`, `names`, `signs`, `countKinds`, `badges`; arrows ‹ › at a side with hidden tabs, `edgeColor`, `arrowWidth`, `tabAt(i)`) |
| Segments: icons, tooltips | – | `KanteSegmented` (`icons`, `tooltips`) |
| Segments in one row over the full width (narrow panels) | `.seg.seg-fill` | `KanteSegmented` (`Layout.fillWidth`) |
| Empty state as a card | – | `KanteEmptyState.barColor` |

Not built: pie charts (use stacked or segment bars), an editing bar on yellow (editing is selection, so cyan). Sun and moon in the day strip came in 1.8.

### Added in Kante 1.6

| Element | Web | QML |
|---|---|---|
| Curve editor (draggable square points, e.g. a fan curve) | `svg.curve[data-editable]` with `.frame .line .pt` (drag or arrow keys, fires `change`) | `KanteCurveEditor` (`points`, `xMin…yMax`, `step`, `monotonic`; double tap adds, Delete removes, `[` `]` pick) |
| Band editor (thresholds with a colour each) | `.band-editor` (`.row`, `.strip`) | `KanteBandEditor` (`bands`, `colors`, `min`, `max`) |
| Hover read-out in the line chart | `.chart-wrap[data-readout]` + `.readout` | `KanteLineChart` (`readout`, `labels`, `unit`, `hoverIndex`) |
| Week view | `.week` (`.col .ev .hr`) | `KanteWeekView` |
| Agenda | `.agenda` (`h4`, `.item`) | `KanteAgenda` |

Not built: a compact segmented menu variant.

### Added in Kante 1.7

Web only, the Andon elements that were missing. Tokens only; the cut corner on boxes; motion in the `prefers-reduced-motion: no-preference` block. Tier names are the ones of `.feat` and `.tile`: `green`, `yellow`, `red`, `blue`/`cyan`.

| Element | Web | QML |
|---|---|---|
| Checkbox chip (multi-select filter) | `label.chip-pick` > `input[type=checkbox]` + `span` (+ `small` count); hollow square off, cyan on | – |
| Collapsible section with title and count | `details.fold` > `summary` (+ `.count`) + `.body`; no script | – |
| Feed (title, source, relative age) | `ul.feed` > `li` > `a`, `.src`, `time`; `.is-compact` for one line | – |
| Tag / mode bar with counts | `.modebar` > `button` or `a` (+ `small`), `aria-pressed` or `aria-current`; scrolls sideways | – |
| Hint with tier, source, "why", actions | `.hint-card[data-tier]` > `header` (`.tier`, source), `.title`, `.due`, `details`, `.actions`; tier = icon shape + text + colour | – |
| Card with tier bar, no click behaviour | `.tier-card[data-tier]` (`h3`, `small`) | – |
| Date block, multi-line dates | `time.date-tile` > `b` (day) + month, weekday | – |
| Deadlines | `ol.timeline` > `li[data-tier]` > `.date-tile`, `.what`, `.state` (state also as text) | – |
| Edit mode bar (save, discard, history) | `.editbar` (`.mode`, `.grow`, buttons); `.is-sticky` top, `.is-fixed` bottom; cyan | – |
| Share dialog rows | `.share` > `.row` (`.subject[data-kind]`, `select`, remove), `.callout-warn`, `.add` | – |
| Login, setup, second factor | `.login-wrap` > `.login` (`.brand`, `h1`, `form`, `.links`, `.is-wide`), `.login-secret`, `input.login-code` (one input drawn as six digit boxes) | – |
| Contrast read-out | `.contrast[data-level=aaa\|aa\|fail]` > `.sample`, `.ratio`, `.badge` | – |
| KPI grid | `.kpi-row` (auto-fit); `.kpi` value size follows the tile width | – |

The KPI value now scales with the tile (`container-type: inline-size`, 1.6 to 2.8 rem), so long amounts fit small tiles. `.table th` stays on one line and the table scrolls inside `.table-wrap`. Fixed edit bars lift the toast stack like `.bulk-bar.is-fixed` (`--bar-h`).

**QML additions (1.7).** `KanteDialogSkin` also replaces the dialog's title strip (uppercase title) and its standard buttons, as `KanteDialog` does; before, the platform's light title strip stayed on the dark card. `KanteCurveEditor`: axis labels at 0, 25, 50, 75 and 100 %, `markers` (`{x, label, color}`, live readings drawn as a rule and a mark on the curve, `valueAt(x)`), and handles in text colour (no data colour, so they never read as a chart series beside the editor). `KanteLineChart`: `axis` labels the scale on the left. `KanteBandEditor`: `pick` opens the `colors` as a row of swatches under the band instead of cycling. `KanteTabBar`: tabs scrolled out of view draw no shape (the software renderer ignores the clip for a `Shape` outside a clipped `Flickable`).

Small additions (1.7): `.chip.is-filter` (cyan instead of purple, for filters), `--login-min-h` (height of `.login-wrap` under an app header), `.editbar.has-menu` (no clip so popovers show).

### Added in Kante 1.8

What Andon, Kurrent, Plasmai and the Kimai plugins still solved locally: a day against daylight and work hours, hours as charts, date / time / search / tag inputs, the tile tool band, stored fold state, and denser rows. Pie charts stay out (use stacked bars).

| Element | Web | QML |
|---|---|---|
| Day strip: segment colour | `.day-strip > i` with `--c` | `KanteDayStrip` `segments[].color` |
| Day strip: all-day events | `.day-allday` right before the `.day-strip`, one `span` per event (name; `--c` replaces cyan) | `KanteDayStrip` `allDay` ({title, color}) |
| Day strip: daylight, sun and moon, work hours | `.day-strip.has-sky` > `.day` (first child), `.sun`, `.moon`; `.has-work` > `.work` | `sunrise`, `sunset`, `workFrom`, `workTo`; roles `daylightColor`, `sunColor`, `moonColor`, `workBandColor` |
| Stacked bars with own colours, hours axis | `.chart .c` (`--c`), `.chart .axis` (labels as h:mm) | `KanteBarChart` `stackColors`, `axis`, `valueFormat: KanteBarChart.ValueFormat.Hours`, `formatter`, `unit` |
| Week of hours (days as rows over 0–24 h) | `.week-line` > `.scale`, `b` (`.today`), `.track` > `i` (`--from`, `--to`, `--c`) + `.now` (`--at`), `small` (sum, `.is-zero`) | `KanteWeekTimeline` (`entries` {day, start, end, color, title}, `totals`, `today`, `now`, `entryClicked`, `readout`, `hoverIndex`: hover read-out with title, span and duration) |
| Date and time input | `input.input.date-field` (`type=date` / `time`, native picker) | `KanteDateField` (`date`, `format`, `dateEdited`), `KanteTimeField` (`hour`, `minute`, `minuteStep`, `timeEdited`): typed input and a popup picker (`KanteCalendarGrid`, hour and minute cells) |
| Filterable combo | `.combo-search` (`.has-colors`) > `input.input[role=combobox][aria-expanded]` + `ul[role=listbox]` > `li[role=option]` (`aria-selected`, `--c`, `.is-new`) | `KanteSearchCombo` (`model`, `textRole`, `colorRole`, `allowNew`, `exclude`, `activated`, `newEntered`) |
| Tags as chips with search | – (chips + `.combo-search`) | `KanteTagPicker` (`tags`, `suggestions` as strings or {name, color}, `allowNew`, `edited(tags)`; Backspace removes the last) |
| Tile tool strip in edit mode | `.has-tools` (the slot, reserves the band) > `.tile-tools` (`.grip`, `small`, `.gap`, buttons, `[aria-pressed]`, `.is-danger`); shows on hover / focus / `.is-active` / `.is-floating`, always on touch (40 px); only its buttons and links take the pointer, the rest lets it through so the tile can be dragged by its band | – |
| Stored fold state | `details.fold[data-key]` + `data-open`: `shrippen.js` sets the fold from `data-open` (load, htmx swaps) and fires `kante:fold` {key, open} on every change; `Kante.folds(root)` re-applies | – |
| Toasts under a covered bar | `[data-covers-bar]` on an overlay or sheet: while present and not `[hidden]` (a `<dialog>` only while open) the fixed bars no longer lift the toast stack | – |
| Map and entity roles | `--map-marker`, `--map-route`, `--entity-fallback` | `mapMarkerColor`, `mapRouteColor`, `entityFallbackColor` |
| Chip: dark colours, icon, compact, narrow, touch | – | `KanteChip` `nearGround` (a #202020 chip keeps a visible frame and ink), `iconName`, `compact` (colour square + tooltip), a narrow chip elides and then drops the name, the × has a 32-unit target and an accessible name (`removeText`) |
| Swatch sizes | – | `KanteSwatch` `size`: `Dense` 10, `Small` 14, `Normal` 18 |
| List row: two lines, time, badge, states | – | `KanteListRow` `subtitle`, `leadingText` / `leadingWidth`, `count` (cyan when selected), `density` (Compact / Normal / Comfortable = 32 / 40 / 48), `rule`, `focusOnClick`, `dropTarget`, `pressed`, `disabledReason` (a second line: a disabled item gets no hover, so no tooltip), `activate()` |
| Setting row: narrow, shared column, section | – | `KanteSettingRow` `narrow` (default below 360 units), `titleWidth` + `implicitTitleWidth` (one column line, like `Kirigami.FormLayout`), `section` |

Fixes (1.8): `KanteCallout` gives no room to an action row whose actions are all hidden (`hasActions`). `KanteSearchCombo` selects the text on focus, so typing replaces the entry.

In System the new inputs stay platform text fields and tool buttons; popups keep the platform ground, the cells and rows draw in the `KanteStyle` roles. Not built: a separate `KanteListRowSkin` for existing delegates (the row covers the cases), a web tag picker (chips plus `.combo-search`), hover tooltips on disabled rows.

### Added in Kante 1.9

What the apps reported after 1.8: popups that left the window, a 12-hour clock, grouped project lists, read-outs on bar charts, list rows inside delegates, filter chips as links, stretched charts, daily goals in the heat map, Andon's start page parts (launch tiles, search, clock, weather, drop tray, legend marks) and a few phone fixes.

| Element | Web | QML |
|---|---|---|
| Popups stay inside the window | – | `KanteStyle.popupPlace(anchor, w, h, above)` → {x, y, above, room}: below the field, above when there is no room below, shifted left at the right edge. Used by `KanteDateField`, `KanteTimeField`, `KanteSearchCombo`, `KanteTagPicker`; `popupAbove` (undefined = choose, true / false force) |
| Open and close from code | – | `KanteDateField` / `KanteTimeField` `open()`, `close()`; `KanteSearchCombo` `openList()`, `close()` (ends the filter) |
| 12-hour clock | – | `KanteTimeField` `twelveHour` (default: the locale's short time format has AM/PM), `amText`, `pmText`; shows "9:30 PM", 12 hour cells with an AM / PM switch; reads "9:30 pm", "9p", "12 am", and 24 h times in either mode |
| Grouped combo list | – | `KanteSearchCombo` `sectionRole` (a heading over the first row of each section, kept while filtering), `popupAnchor` (the item the list opens above or below; a tag picker hands its whole box), the list height capped to the free room |
| Tag suggestions in colour | – | `KanteTagPicker` suggestions show their colour square; the field fills the rest of the chips' line |
| Bar chart read-out | – | `KanteBarChart` `readout` (default on), `hoverIndex`, `hoverPart`, `partNames`: a band behind the bar, the part framed cyan, a box with the label, every part and the total (Σ); the lines in the text colour, each with a square in its part's colour (also in the `KanteLineChart` read-out) |
| List row: error count, trailing items, inside a delegate | – | `KanteListRow` `countKind: KanteListRow.CountKind.Error` (red badge), `trailing` (e.g. a chevron `Kirigami.Icon`); the tap is seen passively, so an `ItemDelegate` or `MouseArea` below still gets `clicked` |
| Chips as links, filter tiers | `a.chip` (never underlined), `.chip.is-filter[data-tier="critical"]` red, `[data-tier="warn"]` orange | – |
| Stretched charts | `preserveAspectRatio="none"`: `.chart .line`, `.grid`, `.goal`, `.spark path` keep their width (`vector-effect`); spark end mark as `<path class="end" d="M x y h0">` stays square; `--chart-text` sets the label size in viewBox units | – |
| Last period, limit line | `.chart .bar.is-prev` (dashed outline, no fill; the series colour if it has one), `.chart .goal.is-danger` (red) | – |
| Heat map goals, legend, columns | `.heat i.met` (aqua bar: goal reached), `i.under` (orange: missed); `.heat[style="--rows:7"]` fills column by column; `.heat-legend` > `span`, `i[data-l]`, `i.met`, `i.under` | – |
| Colour input | `input[type=color]`: a square swatch in the field frame | – |
| Page head | `.page-head` (title with its actions, space before the first card); `main > h1 + .card`/`.panel`/… also get the space | – |
| Launch tile | `.launch` > `.launch-icon` (`img`, `img.is-glyph`, `.emoji`, `.monogram`), `.launch-body` > `.launch-title` (`small` host), `.launch-desc`, `.launch-tags`, `.launch-live` > `.launch-state[data-state=ok\|warn\|bad\|off]`, `.launch-info` (`.is-error`), `.launch-hints[data-tier=yellow\|red]`; `.launch-key` (kbd); `.is-first` (Enter opens it); `--c` tints bar and monogram. `data-size="small"` (one line) or `"large"` (icon tile) on the tile or its `.launch-grid` (`--cols`, else fills by `--tile`). Shares its surface with `a.link-tile`, the short form | – |
| Search field | `label.search` > `input`, `span.engine` (shown while typing: where Enter goes), `kbd` hotkey (hidden while focused and on phones); `.search-empty` | – |
| Clock and weather | `.clock-zones` > `.clock-zone` (`small` place, `strong` time, `span` date; a `.clock` face goes left), `.weather` (`b` temperature, `span` condition, `small` place, optional icon), `ol.weather-days`, `.rain-cols > i[style="--h:40%"]`; Rajdhani with tabular digits | – |
| Legend marks, chart labels | `.legend i.prev` (dashed outline), `i.goal` (`.is-danger`), `i.window` (a highlighted span, `--c`), `i.now`; in the chart `.window`, `.now`, `text.bar-value` above a bar (`.is-in` inside it) | – |
| Drop tray | `.dropzone` (items wrap inside; `.hint` only while empty), `.is-armed` while a drag runs, `.is-over` under the pointer; `.drop` stays the file drop, `.drop-gap`/`.drop-cell` the placeholders (QML `KanteDropZone`) | – |
| Change with a direction of good | `.delta[data-good="down"]` (costs, errors: rising red, falling aqua), `[data-good="none"]` (arrow only, no colour); default stays up = good | `KanteKpi.good` (1 up, -1 down, 0 none) |
| Knust palette (Kimai theme) | `v1/knust-palette.css`: Kante's colours, roles, tints, data palette, map roles and the grey scale as Knust's `--shr-*` (+ `-rgb`), dark on `[data-bs-theme=dark]`, Leinen on `[data-bs-theme=light]`; generated by `tools/build-knust.py`, `build.sh` copies it into `kimai/knust/` | – |

Fixes (1.9): check box, radio and switch labels take the Kante text colour through `KanteCheckSkin` (Kante dark on a Breeze Light desktop drew near-black labels on the dark ground). `KanteHeading { pageTitle: true }` sizes itself for the Rajdhani title (it was elided to "KA…" under the Plasma style). `KanteSticker` keeps dark ink on the cream paper off Kante on a dark scheme. Web: `.toast-stack` adds `env(safe-area-inset-bottom)`; `.share > .add` wraps its field onto its own line when narrow; pills in `.tile` and `.tile-badges` end with an ellipsis; `.date-tile` never breaks (the year stays on the line). The `hidden` attribute wins over every Kante display rule (`[hidden]{display:none!important}` in `base.css`); `.feed`, `.timeline`, `.agenda`, `.legend`, `.menu` and `.steps` reset their own list margin and padding; a floating `.tile-tools` outside `.has-tools` gets a band height (32 px, 40 px on touch).

Tested with the real Plasma style (`org.kde.desktop`, Breeze Light and Breeze Dark) as well as plain Kirigami. The Gallery sits in a `KanteScope`, as an app does.

### Kante 1.9.1 (readability review)

| Change | Web | QML |
|---|---|---|
| Red as small text reads at 4.5:1 on every ground | `--danger-text` (`--red-text`: `#ff7d6b` dark, red on Leinen); critical `.hint-card .tier` and critical filter chips use it | – |
| Launch tile counters by shape | `.launch-hints` with a marker: square info, diamond warning, triangle critical | – |
| Fold state by shape, not only colour | `.fold` closed: outlined marker; open: filled cyan | – |
| Hero watermark never widens the page | `.hero:has(>.hero-wm){overflow-x:clip}` | – |
| Accent text on the platform colours | – | `KanteStyle.accentTextColor` in System / Kante Light lifts the system accent's lightness until it reads at 4.5:1 (`readable()`, `contrastOf()`) |
| Edge of an unfilled control or mark | – | `KanteStyle.controlFrameColor`: the text colour at 60 %, 3:1 or more (WCAG 1.4.11) on the ground and a card; drawn by `KanteLevelPicker`, `KanteLevelDots` and `KanteProgressBar` (was `frameColor`, 1.4:1, or no edge). In System `focusColor` is moved until it reads at 3:1 there too (Breeze Light's 2.2:1). `readable(c, bg, ratio)` takes the ratio. Test `tst_kante_controlcontrast.qml` |
| Empty check box, radio and switch edge | – | `KanteCheckSkin` draws it in `mutedTextColor` (was `frameColor`, 1.5:1) |
| Line chart axis | – | `KanteLineChart` with `axis` rounds the scale to 1-2-5 steps and formats with `Qt.locale()` |
| Dense list rows | – | `KanteListRow.Density.Dense` (24 px): opt-in for long navigation lists only, below the control heights |
| Checked segment in a Plasma widget | – | `KantePlasmaToolButton` checked: sunken tint plus a 3 px accent bar (the accent fill needed dark text that Plasma's runtime did not pass to the label) |

Fixes: no binding loop in `KanteFieldSkin` (spin box text colour).

### Added in Kante 1.10

What Kintsugi and Hansei needed for their conversations, setup and app pages, plus Kante Gold. Catalogue: [`proposals/2026-10-gold/`](proposals/2026-10-gold/).

| Element | Web | QML |
|---|---|---|
| Conversation | `.thread` > `.msg[data-from="ai"\|"me"]` > `header` (who, time) + text; the other side left with an info bar, the reader right with the primary bar | `KanteMessage` (`from` Other / Own / System, `author`, `time`, `text`, `head` items, children under the text, `ownIndent`) |
| App page titles | `h1.page-title`, `h2.block-title` (Rajdhani, in Gold Spectral) | `KantePageTitle` |
| Steps with state | `.steps > li.is-done` (ticked), `li[aria-current="step"]`; `.steps.is-row` in one line (setup wizards) | – |
| Current page in the nav | `.nav-links a[aria-current="page"]` (primary underline) | – |
| Long chips | `.chip` never wider than its row; `.chip.is-wrap` breaks onto more lines | – |
| Seam | `.seam` (a drawn gold line that mends a break), `.seam.is-short` under titles, `.nav > .seam` under the nav | – |
| Control font | `--font-control` (buttons, file button); equals `--font-heading` except in Gold | – |
| Section label | `.h-label` | `KanteSectionLabel` (`rule` adds the line) |
| Bar sparkline | – | `KanteBarChart.compact` (no grid or labels, read-out above) |
| Stacked progress | several `.progress-bar > i` | `KanteProgressBar.parts` ([{value, color}]) |
| Chip as a label, own tooltip | – | `KanteChip.interactive: false`, `toolTip`, `hovered` |

Fixes (1.10): `KanteDialogSkin` no longer elides the title (with Kirigami 6.24 an elided title made a binding loop on the dialog size; a title wider than the dialog is clipped); in Gold the sliding tab indicator is the 2 px underline; `dialog.dialog` keeps its top bar (`border:0` removed it); `.kpi-row` tiles go down to 150 px, so four figures sit two by two on a phone.

### Added in Kante 1.11

What the Leuchtfeuer web interface needed to become friendlier (fewer free-text fields, one save bar, phone use). Catalogue: [`proposals/2026-10-leuchtfeuer/`](proposals/2026-10-leuchtfeuer/).

| Element | Web | QML |
|---|---|---|
| App bar for phones | `.bottom-nav` > `a`/`button` (icon + label), `[aria-current="page"]`; only below 640 px, a last `details.dropdown` > `.menu` opens more pages; moves `.toast-stack` and `.editbar.is-fixed` above itself | – |
| Help | `details.help` > `summary` ("?", with `aria-label`) + `.help-text`; `.is-right` opens to the left | – |
| Toast with an action | `.toast` > `.toast-action` (e.g. Undo) | – |
| Screen-reader only | `.sr-only` | – |
| Ring picker | `.ring-pick` (`--n` marks, default 12, `--r` radius) > `button[role="radio"][aria-checked][style="--i:k"]`, mark 0 on top, clockwise; `.ring-pick-n` in the middle | – |

The save bar of an app with many settings is the existing `.editbar` (`.mode` text, `.grow`, Discard, Save) with `.is-fixed`; advanced settings fold away in the existing `details.fold`.

Fixes (1.11): `.seg button` and `.switch` show the cyan focus ring on keyboard focus (they had none); on touch screens (`pointer: coarse`) `.chip` takes the small control height `--h-s`.

### Added in Kante 1.12

What Andon's boards needed: a fast uptime strip, and a detail dialog per link tile with its history. Catalogue: [`proposals/2026-10-andon/`](proposals/2026-10-andon/).

| Element | Web | QML |
|---|---|---|
| Uptime strip | `svg.uptime` (`viewBox="0 0 <days> 1"`, `preserveAspectRatio="none"`) > one `path[data-state="ok"\|"warn"\|"bad"\|"off"]` per state with a column `M<i> 0h.7v1h-.7z` per day; states as `.status`; summary in `aria-label`/`title` | – |
| Stacked check columns | `svg.uptime` with `viewBox="0 0 <days> 100"`: per day a `path[data-state="ok"]` column with `path[data-state="bad"]` on top | – |
| Day picker | `.chart-wrap` > chart + `.day-pick` > one `button[aria-pressed]` per day column (focus frame on the chosen day) | – |
| Detail button on a link tile | `.launch-live` > `.launch-trend` > `svg.uptime` + `.launch-detail` (icon, `role="button"`, `tabindex="0"`; a span, as the tile is a link) | – |
| Wide link tile | `.launch-live` > `.launch-wide` (`svg.spark`, `.launch-info`): the right half of a `.launch` from 24rem content width on (container query), hidden below; the text keeps the left half | – |

### Added in Kante 1.13 (coherence review)

The review after 1.5 to 1.12 found the shapes coherent and the meaning of colours drifting. Record: [`proposals/2026-10-kohaerenz/`](proposals/2026-10-kohaerenz/) (frozen with the 1.12 stylesheet). Every web element is on `tools/specimen.html`; `build.sh` renders it in dark, Leinen, Kante Light and Gold at 1200 and 390 px (`tools/shoot-specimen.py` → `dist/specimen/`, with `$KANTE_PY` or the shrippen.github.io demo venv). **A new element is done when it looks right in all four.**

| Change | Web | QML |
|---|---|---|
| Colour labels | `data-label` on `.tile`, `.band`, `.strip button`, `.fact`, `.progress-bar > i`: the named colour as data (Kader's green / yellow / red groups) | – |
| Warning is orange in every app element | `data-tier="yellow"` on `.tile`, `.band`, `.strip`, `.progress-bar > i`, `.tier-card`, `.hint-card`, `.timeline` → `--warn` (landing `.feat` / `.fact` bands stay yellow); `data-tier="primary"` on `.tier-card` / `.hint-card` for emphasis; `.pill[data-state="reviewing"]` → `--info` (a state, not a warning) | `KanteTile.Tier.Check` → `warningColor` |
| Active fills by role | `.tabs`, `.tabs-ind`, `.pager`, `.count`, `.loader`, `.runner`, typing cursor, `.lang` → `--primary` / `--on-primary` (in Leinen they were brown, in Kante Light orange) | – |
| One filter chip | `.chip.is-filter` reads like `.chip-pick`: hollow square when off (`aria-pressed="false"`, or a filter link), filled square on a tint when pressed (no full fill); chips without a state (actions, suggestions) keep the filled square | – |
| Sizes | tokens `--h-xs`, `--h-mark`; `.chip`, `.chip-pick`, `.pill`, `.sticker`, `.btn-inline`, `.toast-action` at 24, `.count`, `.launch-hints`, `.launch-detail`, `details.help` at 20; bulk and edit bar 4 px, menu, combo list and help 2 px; toast cut `--cut-m` | – |
| Title scale | tokens `--title-s/-m/-l`, `--title-track` for card, block, dialog, sheet, login and page titles | – |
| Option card frame | border plus drawn diagonal (as `.btn-outline`), follows the cut | – |
| Kante Light | the 1.5–1.12 parts too: card titles in the system font, tabs, mode bar, pager, chips, chip pick, toast action in the system font with a small radius, round help | – |
| Kante Gold | gilded cut and 2 px bars also on `.launch`, `a.link-tile`, `.option`, `.editbar`, `.bulk-bar`, `.toast`; 2 px timeline bar | – |

### Added in Kante 1.14

What Andon's detail views needed: one dialog frame for every tile, with layouts that come from what the body holds, so a new layout is a new combination and not a new component. Catalogue: [`proposals/2026-10-andon/detail.html`](proposals/2026-10-andon/detail.html).

```
dialog.dialog.detail
  header.detail-head      icon · .detail-name (h3 + .detail-sub) · .launch-state · actions · close
  div.detail-line         facts as one line (optional)
  div.detail-body         columns follow from the children:
    aside.detail-side + section.detail-main            record (facts left)
    nav.detail-list + section.detail-main              list and detail
    section.detail-main + aside.detail-side.is-end     large view
    section.detail-main                                timeline, grid, wall, tabs, tasks
```

| Element | Web | QML |
|---|---|---|
| Detail dialog | `dialog.dialog.detail` (wide, no padding, scrolls inside); `.detail-head` with `.launch-icon`, `.detail-name` > `h3` + `.detail-sub`, `.launch-state`, buttons, `.btn-icon` close | – |
| Facts line | `.detail-line` > `span` > `small` (label) + `b` (value) | – |
| Body and columns | `.detail-body` > `.detail-side` (start) / `.detail-list` (start, `.list-row`s; `button.list-row` when a row opens its entry) / `.detail-main` / `.detail-side.is-end`; one column below 60rem | – |
| Blocks | `.detail-block` > `.h-label.detail-label` (text left, meta right) + content; `.detail-facts` (row of `.fact`); `.detail-hero` (taller chart; a block's chart or `.chart-wrap` is 8rem, a hero's 13rem); `.detail-ticks`; `.detail-pair` (two columns) | – |
| Chosen day | `.sheet.detail-day` > `.detail-day-head` (`h3` + `.launch-state`) + `.kpi-row` | – |
| Rows | `.detail-rows`: name, `svg.uptime` or `.progress-bar`, value, three cells per row | – |
| Block label | `.detail-label` > `span` (label), `span` (meta) or `a` (a download, e.g. CSV) | – |
| Form in a block | `.detail-block` > `form` > `.field` (label + `.input` / `.select` / `textarea.input`) …, `.btn` | – |
| Wall of figures | `.detail-wall` > `.detail-card[data-tier]` > `span` (label), `b` (value), `svg.spark`, `small`; `--c` gives a card its own colour (a customer's) | – |
| Tasks | `.detail-progress` (`.progress-bar` + count), `.detail-tasks` > `.detail-task[.is-done]` > `.led`, `span` (text + `small`), action button | – |
| Heatmap of a year | `.heat.is-weeks`: one column per week, days in order, Monday on top | – |
| Reading text, picture, waiting | `.detail-read` (large view text: `h3`, paragraphs); `figure.detail-figure` > `img` or `iframe` (an embedded page, 70 % of the screen high) + `figcaption`; `.detail-thumbs` lays figures out as small thumbnails; `.detail-wait` > `.loader` while the content loads | – |
| Map | `.map-frame[data-map]` with `js/kante-map.js`: a Protomaps basemap drawn by MapLibre GL in Kante's colours (read from the tokens, so it follows the theme), route in `--map-route`, `.map-pin`s; `data-map-source` is a `.pmtiles` file, a TileJSON URL or a MapLibre style URL (Protomaps API; of a style only its vector source is used). The script loads `map/` (MapLibre, pmtiles, basemaps; BSD-3) on first use; glyphs and sprites come from protomaps.github.io. `Kante.map.mount(root)` for frames added later | – |
| Columns in a frame, cells in a state colour | `.chart-wrap > svg.uptime` fills the frame (stacked check columns); `.table td[data-state="ok"\|"warn"\|"bad"]` colours the text | – |
| Opening it | `.launch-detail` (1.12) opens the dialog from any tile: a span inside a link tile, a `button.launch-detail` in a card title | – |
| Settings with levels | `.settings` > `nav.settings-nav` (`.h-label` per group, `a` per page, `aria-current="page"`, a `.count` right) + `.settings-main`; nav sticky; below 48rem one column, the page above the nav | – |
| Before and after | `.table.diff`: one row per field, `td.was` (struck through), `td.now` (marked like `.is-changed`), `td.same` (`colspan="2"`, unchanged) | – |
| Record on a page | `.dialog.detail.is-page`: the detail frame in the page flow, full width, no own scroll (a settings record instead of a popup); `nav.tabs.detail-tabs` under the head, one `a` per tab with `aria-current="page"` | – |
| Row of buttons | `.btn-row`: buttons (and forms with one button each) on one line, centred; in a table cell the whole row centres vertically | – |
| Board card | `.board-grid` > `.board-card` (`.is-start` primary bar, `.is-off` dimmed) > `.grip`, `.plan` (one `div` per section, `--cols`; one `i` per tile, `--w`/`--h` its span, `data-tier` its state), `.board-body` > `.board-name` (`a` + `.pill`), `.board-meta` (`.is-warn`), `.board-foot` (switch, button, menu); `.board-add` is the dashed card that adds one | – |
| Topic icon | `span.topic-icon[data-topic]` before a group name: `overview`, `work`, `analysis`, `homelab`, `network`, `security`, `media`, `home`, `world`, `dev`, `links`; line icon in the text colour, sized by `font-size` | – |
| Field in a menu | `.menu .select` / `.menu .input`: full width with the menu's inset, e.g. a target picker above its button | – |
| Menu in a table row | `details.dropdown` in a `.table-wrap` cell: while it is open the frame drops its cut and scroll box, so the menu shows in full | – |


### Added in Kante 1.15

Readable charts: every chart has an axis or a legend, and in a popup a value on hover. Catalogue: [`proposals/2026-10-andon/charts.html`](proposals/2026-10-andon/charts.html).

| Element | Web | QML |
|---|---|---|
| Value axis beside a stretched chart | `.chart-frame` > `.chart-axis` (labels top to bottom, e.g. max, half, 0; a first `span.unit` names the unit) + `svg.chart` or `.chart-wrap`. HTML, because SVG text distorts under `preserveAspectRatio="none"`; in a `.detail-block` the frame takes the chart's height | `KanteLineChart.axis` (1.7) |
| Row labels | `.chart-axis.is-rows`: one label centred per row, e.g. the weekdays beside a `.heat` in a `.chart-frame` | – |
| Read-out of single elements | `data-tip="Label · value"` on any bar, cell or strip inside `.chart-wrap[data-readout]`; the `.readout` shows the label above the value | – |
| Read-out of path lines | `.chart-wrap[data-readout]` also reads `path.line` (`M`/`L` points), not only `polyline.line` | – |
| Values with decimal commas | `data-labels` / `data-values` split on `\|` when they contain one (`"1,5\|2,25"`), else on `,` | – |

The read-out is delegated: charts added after load (a dialog fetched by htmx) read out without a mount call.

### Added in Kante 1.16

| Element | Web | QML |
|---|---|---|
| Sub-links of a launch tile | `ul.launch-items` right after the `.launch` (not inside the link), `li` > `a` (optional `img` icon, then the title); indented to the tile title, mono, wraps | – |

### Added in Kante 1.17

A changelog on the landing page: every release with what it brought and pictures of it. Catalogue: [`proposals/2026-10-andon/changelog.html`](proposals/2026-10-andon/changelog.html).

| Element | Web | QML |
|---|---|---|
| Changelog | `ol.changelog` (in `section.section#changes`) > `li.release` (`id` = the version): a rail with one square per release, the newest yellow | – |
| Release head | `.release-head` > `b.release-version` + `time[datetime]`; left of the body, above it below 40rem | – |
| Release body | `.release-body` > `p.release-lead` (one or two sentences: what the release is about), `.release-group[data-kind]` (`new` aqua, `improved` cyan, `fixed` orange, `note` purple (1.26), `breaking` red) > `h3` + `ul`, `.release-shots` > `figure` (`img` or an inline `svg` diagram, `figcaption`), `a.release-notes` (the full notes on the forge) | – |
| Older releases | `details.changelog-more` > `summary` + `ol.changelog`: collapsed below the newest entries | – |
### Added in Kante 1.18

Fields show keyboard focus like every other control.

| Element | Web | QML |
|---|---|---|
| Field focus | `.input` and `.select` get the `--focus` ring (2px, offset 2px) on `:focus-visible`, on top of the cyan tint of `:focus`. The board search (`.search > .input`) had no visible focus on a light ground | – |

### Added in Kante 1.19

Phone layouts: below 640px a page starts with its content. Filters and navigation fold behind a button, table rows become cards. Catalogue: [`proposals/2026-10-andon/mobile.html`](proposals/2026-10-andon/mobile.html).

| Element | Web | QML |
|---|---|---|
| Filter side | `.filter-layout` > `aside.filter-side#id` (an optional `.search`, `.h-label` per axis, `ul.filter-list`) + `.filter-main` (`.filter-head`, then the list). Entries `a` or `button` with the count in `small`; the chosen one `aria-current="true"` (or `aria-pressed`): cyan tint, cyan text, inset bar. More values in `li > details > summary` ("show all 12") + a nested `ul.filter-list`; the summary hides once open | – |
| Filter button | `.filter-toggle[aria-controls][aria-expanded]` in the `.filter-head`, e.g. `btn btn-outline btn-sm` with "Filter (n)". Hidden above 640px; below, the side is hidden until the button is expanded and then opens as a panel under the head. shrippen.js flips `aria-expanded`, moves focus into the panel, Esc closes it | – |
| Segmented toggle | the existing `.seg` with `button[aria-pressed]`: the active segment is the primary fill (e.g. "Grouped / Single" above a list). A `form` around it keeps the choice on the server | – |
| Compact hint row | `.hint-card.is-row`: `.tier` with the word in `.sr-only` (the shape stays), `.row-main` > `.title` + `.meta` (source · age), `.actions` with one primary action. A `details` in `.actions` takes the full row while open | – |
| Nav drawer | `button.nav-burger[aria-controls][aria-expanded]` (three-line `svg`) + `dialog.nav-drawer#id` > `.nav-drawer-head` (brand, `[data-drawer-close]` button) and `nav.nav-drawer-list` (`.h-label` per section, `a` or `form > button` entries, `.count` right, `aria-current="page"` cyan tint and inset bar). A modal from the left with the scrim behind; shrippen.js opens it, closes it on Esc, scrim click or `[data-drawer-close]` and returns focus to the button. `.nav-wide` marks what it replaces: hidden below 640px, where the burger shows; `.nav-narrow` is the counterpart, shown only below 640px (e.g. a hint counter beside the brand) | – |
| Table as cards | `table.table.cards-sm` with `td[data-label]` (the column header). Below 640px each row is a card: the first cell (or `td[data-card="title"]`) the title, `td[data-card="key"]` (an amount) top right in mono, the other cells a label/value list; cells without `data-label` (actions) span the card, empty cells drop out. The header row stays for screen readers; `tr` with `th` in a `tbody` works too | – |
| Long buttons on phones | below 640px a `.btn` wraps its label and never gets wider than its column, so a long label ("Create draft for <client>") does not scroll the page sideways | – |

### Added in Kante 1.20

A wall display that shows a board one screen at a time: the tiles are packed into sets that fill the screen, and a transition switches from one set to the next. Catalogue: [`proposals/2026-10-andon/wall.html`](proposals/2026-10-andon/wall.html).

| Element | Web | QML |
|---|---|---|
| Stage | `.wall-stage` (`.is-screen`: fixed to the whole screen, no scrolling; `.is-preview`: a framed 16:9 preview) > `.wall-set` (one set, the next one after the shown one); `.wall-set.is-fit` scales its children by `--wall-scale` (a set taller than the stage); `[data-wall-off]` hides a tile or section outside the shown set | – |
| Time and place | `.wall-progress > i` runs over `--wall-time` (only with motion); `.wall-pager > i` one square per set, `.is-on` the shown one | – |
| Transitions | `js/kante-wall.js`: `Kante.wall.run(name, from, to, {easing, tiles, force})` → promise; `fade`, `cut` (yellow blade `.wall-blade` at the cut's angle, diagonal wipe), `stagger` (tile by tile), `flap` (split-flap, row by row), `shutter` (slides up), `scan` (`.wall-scan` line, wipe from the top); `Kante.wall.pick("rotate", n)` takes them in turn | – |
| Easing | `easing`: `standard` (each transition's own), `linear`, `quad`, `cubic`, `expo`, `soft`, `snap` (`--ease-snap`) or any CSS easing | – |
| Reduced motion | without `force` the sets switch at once; a preview the user starts passes `force` | – |
| Preview tiles | `.wall-tiles` > `.wall-tile` (`b` name, `small` kind, `--tier` bar) | – |

### Added in Kante 1.21

| Element | Web | QML |
|---|---|---|
| Card key label | In `table.cards-sm`, the `td[data-card="key"]` shows its `data-label` small above the value (mono, `--fg3`), so the figure top right of a card says what it is | – |

### Added in Kante 1.22

| Element | Web | QML |
|---|---|---|
| Update check | – (Kimai: `kit.update_hint`, kit 0.8) | `KanteUpdateCheck` (non-visual): asks `https://shrippen.github.io/versions.json` (no parameters) at most once per `interval` (a day), offers `available`, `latestVersion`, `latestUrl`, `dismiss()`; `memory` (JSON) to persist, so a restart does not ask again. Shows nothing itself: pair it with `KanteCallout`. Only in builds nothing else updates, off in demo mode. Format: `shrippen.github.io/overview/VERSIONS.md` |

### Added in Kante 1.23

The practice components for Kontra, the bass trainer: purely presentational, the data comes in through properties, every action goes out as a signal. Colour is never the only sign of a state (Kontra's persona Sam reads them with deuteranopia, at 200 %, by keyboard and screen reader): every note state has a shape, every toggle a lamp, every zone a word. All sizes come from `KanteStyle.unit` and the font, so they scale; all of them work in System, Kante and Kante Light. Catalogue with screenshots: [`proposals/2026-10-kontra/bauteile.html`](proposals/2026-10-kontra/bauteile.html).

| Element | Web | QML |
|---|---|---|
| Note states | – | `KanteStyle.noteStateColor(state)`, `noteStateName(state)` (words in `noteStateNames`, an app sets its translations once), `inkOn(fill)`; `KanteNoteMark` draws the sign: `hit` check, `wrong` cross, `missed` hollow dashed square, `early` arrow left, `late` arrow right, `offpitch` wave with its cents (1.27) (`badge` on a framed square). Also the key of a legend |
| Tab lane | – | `KanteTabLane`: one lane per string (`strings`, `stringNames`, `lowStringOnTop`, `stringColors`), `notes` [{time, duration, string, fret, state, label}] run from the right onto the play line (`position`, `pixelsPerSecond`, `playLine`), `bars`, loop range (`loopStart`, `loopEnd`) with bracket edges; `nextIndex`. The notes sit on one strip that moves with `position` (one binding per frame); their visuals are made asynchronously near the view. 3000 notes, about 300 in view: under 2 ms binding work per frame |
| Tablature | – | `KanteTabStaff`: tab lines with fret numbers, bar lines, repeat signs (`bars` as {time, repeatStart, repeatEnd}), rhythm below (stems, flags, beams within a beat, dots; `beats` per note), chords; pages line by line (`barsPerSystem`, `systems`), the current note on a selection band, `cursor` at `position` |
| Labels with the lines | – | `KanteTabStaff.labelScale` (read-only): string names and bar numbers grow with a `lineSpacing` above the default (`unit(14)`), e.g. 1.5 times in a presentation; at or below it they keep the label size |
| Bass staff | – | `KanteBassStaff`: bass clef, one voice: `notes` [{time, beats, midi, state, tied}], `rests`, `bars` [{time, numerator, denominator}], `keyFifths`. Spelling in the key, accidentals that hold to the bar line, ledger lines, stems by staff position, beams within a beat (dotted quarter in compound time), flags, dots, ties, triplet 3. Glyphs from Bravura (below); `staffSpace` sizes it |
| Fretboard | – | `KanteFretboard`: `strings`, `frets`, `firstFret`, `stringNames`, `lowStringOnTop`, `leftHanded`, `evenFrets` (else the real 2^(−n/12) spacing), `inlays`; `markers` [{string, fret, role, label}] with a shape per role: `current` filled square, `next` hollow square, `root` diamond, `scale` round dot |
| Tuner | – | `KanteTunerGauge`: needle on −50..+50 cents, `noteName`, `octave`, `cents` ("−12 ct"), `active`, `inTuneCents` (3), `hint`; in tune shows as band, check mark, brackets and `inTuneText`, off-tune fills the triangle on its side |
| Level meter | – | `KanteLevelMeter`: `peakDb` (tick), `rmsDb` (bar), `clipped` (box with word and cross), `rangeDb` (60), zones `quietDb` / `loudDb` named below the track, the zone of the peak bold and underlined |
| Timing histogram | – | `KanteTimingHistogram` (`counts`, `firstBinMs`, `binMs`, `meanMs`): a configured `KanteBarChart` with the ms edges, a zero line, a dashed mean line and the key "◂ early / late ▸". `KanteBarChart` gained `edgeLabels`, `edgeUnit`, `markers` [{at, label, dashed}], `barFill` and `wholeSteps` for it |
| Transport | – | `KanteTransportBar`: rewind, play/pause, loop, speed (25..150 % in 5 % steps), metronome, count-in, position. State in (`playing`, `looping`, `speed`, `metronome`, `countIn`, `position`, `duration`), signals out (`playToggled`, `loopToggled`, `speedChangeRequested(real)`, `metronomeToggled`, `countInToggled`, `rewind`); a toggle shows only what the app sets. Keys K, L, M, C, Home, + / −; wraps when narrow |

**Bravura.** `fonts/Bravura.otf` (Steinberg, SMuFL, SIL OFL 1.1 with the reserved name "Bravura", licence in `fonts/OFL-Bravura.txt`) is vendored unchanged, so it keeps its name; `tools/build-qml.py` copies it with its licence into `qml/Kante/fonts/`. The music components load it themselves (an app that does not use them never loads it); it is not part of `fonts.css` and the web build.

### Added in Kante 1.24

Follow-up for Kontra: note states change one at a time, a quiet way to show them for a play mode without judgement (Kontra LH-MOD-01), and a font fix.

| Element | Web | QML |
|---|---|---|
| One note's state | – | `setNoteState(index, state)`, `resetStates()`, `stateOf(index)`, `stateRevision` on `KanteTabLane`, `KanteTabStaff` and `KanteBassStaff`: changes one note without reassigning `notes` (a new list resets them). Lane: about 0.03 ms per call for the bookkeeping and below 1 ms with the sign drawn in a running view, against 40–400 ms for a new list of 3000 notes. Staff: about 0.3 ms per call (it re-colours its page, the layout stays) |
| Quiet marks | – | `marks`: `Full` (default), `Quiet`, `Off` (`KanteTabLane.Marks`, `KanteTabStaff.Marks`, `KanteBassStaff.Marks`). Quiet: notes keep their string or text colour, no state fills, a small muted KanteNoteMark tells the state by shape (check, cross, dashed square, arrows). Off: no states |
| Small font | – | `KanteStyle.smallFont` is never larger than `defaultFont`: Kirigami's basic theme (no platform theme, e.g. Fusion) reports a small font larger than the default font, so `KanteSettingRow` hints and every label came out bigger than their titles. Then 85 % of the default font is used; `fontPixels(font)` compares sizes. `KanteSectionLabel` in System reads it too |

### Added in Kante 1.25

The conversation components for Kaiwa, the Japanese conversation trainer: you talk with a character, read along with furigana, see what the recogniser heard and get corrections. Presentational like the Kontra parts: data in through properties, actions out as signals. Every state has a word and a shape besides its colour; all of them work in System, Kante and Kante Light and in a Plasma widget (they draw themselves, no platform control). Decisions D-1 to D-7 and the shots: [`proposals/2026-10-kaiwa/`](proposals/2026-10-kaiwa/).

| Element | Web | QML |
|---|---|---|
| Ruby text | `.ruby[data-ruby="all\|new\|none"]` with `<ruby>`/`<rt>`, `ruby.is-new` | `KanteRubyText`: `segments` [{text, reading, isNew, word (1.33)}] or `markup` "{駅\|えき}までは{歩\|ある\|new}いて"; `lineWidth()` is its width on one line (for `Layout.preferredWidth`); `density` All, New, None keeps the room for the readings, so lines never move; plain runs split per character, so Japanese wraps anywhere; a long reading reaches half a character over free neighbours instead of opening a gap; readings muted, new words too (D-1); `text` is the plain base |
| Heard as | `.heard`, `[data-state="unsure"]` | `KanteHeardLine` (D-2): `text`, `unsure` ("! unsicher" in the warning colour), the action "falsch erkannt" fires `misheard()` (keyboard and screen reader too); a child of your own `KanteMessage` |
| Talk button | `.talk[data-state]` | `KanteTalkButton`: `talkState` Ready (square), Listening (accent fill, `level` 0..1 as six segments), Thinking (diamond, running light), Speaking (breathing lamp, a click interrupts), Error (triangle, negative bar, the remedy as second line); `mode` Hold (press and release, Space held) or Toggle; signals `talkStarted`, `talkEnded`, `interruptRequested`, `errorActionRequested`; words in `titles` / `hints`, `hint` overrides; height `heightLarge` (D-3) |
| Round talk button | – | `KanteTalkRound`: the talk button as a disc over one line of words (which a screen reader hears), with the states, words (`titles`, `hints`, `hint`) and logic of `KanteTalkButton`, drawn as microphone (Ready), stop square with a ring that follows `level` (Listening), diamond (Thinking), three bars (Speaking), triangle (Error), each ring in its state colour; `diameter` (default unit(84)); `readyText` replaces the line while ready. Signals as `KanteTalkButton`. Test as above. |
| Speech bubble | – | `KanteSpeechBubble`: a card with a tail towards who speaks, for any content, stacked. `side` Left (default), Right, Top, Bottom: the tail sits near the start of that edge, inside the item. `color` (default `cardColor`). The card hugs its content's width and is never wider than the item; with `side` Right a wider item keeps it at its right edge. Content that wraps takes `Layout.fillWidth`, a `KanteRubyText` also `Layout.preferredWidth: lineWidth()` (its width on one line). Cut: the cut corner and a smooth triangle; Stepped (`KanteStyle.corners`): stairs on the corners and the tail; System: square corners. No role for screen readers, the content speaks. Test `qml/tests/tst_kante_bubble.qml` |
| Diff | `.diff del`, `.diff ins` | `KanteDiffText`: `parts` [{text, kind: same\|removed\|added}]; removed struck through with a 2 px negative line, added on the focus tint with a 2 px underline; read out as "struck out を, new が" |
| Hint card | `.hint-card` (1.13) | `KanteHintCard`, its QML twin: `tier` (None, Red triangle, Yellow diamond, Blue square, Green check, Primary), `tierText`, `meta`, `titleText` or `titleItem` (a KanteDiffText), `text`, actions as children; `compact` is the one-line row. Kaiwa's severities (D-4): blocks understanding Red, wrong Yellow, unnatural Blue, style None |
| Pitch curve | `svg.pitch` (`.grid`, `.target`, `.actual`, `.kernel`, `.miss`) | `KantePitchCurve`: `morae`, `target` (1 high, 0 low per mora), `kernel` (−1 flat), `actual` (the learner's pitch 0..1, any sample count; info colour, D-5), `missAt`; square markers; `summary` names the fall in words ("Abfall nach は, abweichend bei し") for the legend and screen readers |
| Learning path | `.path > .node[data-state]` | `KantePath` (D-6): `model` [{title, meta, text (1.78, a sentence under them), state: done\|current\|open\|review\|locked}]: bar and sign per state (check, filled square, hollow square and "open" for unlocked but not chosen, diamond indented as a side branch, none and "locked"); unlocked nodes fire `activated(index)` by click, Enter or Space. `KanteSteps` stays for wizards. A way (1.86): an entry may carry `badge`, `image` and `actions` (buttons, `actionTriggered(index, id)`), `folded: true` hides it behind one toggle row `foldedText` / `foldedOpenText` (`foldedOpen`, expandable and expanded for a screen reader), `connected` joins the bars (see 1.86) |
| Goal meter | `.goalbar > i.on` | `KanteGoalMeter` (D-7): `value` 0..1 as `segments` (5) stacked bottom to top, `label` beside (the streak), sized for a panel (`stackHeight`) |

### Added in Kante 1.26

The fourth regular group of a release log: every shrippen release log groups its changes as New, Improved, Fixed and Note. Catalogue: [`proposals/2026-10-andon/changelog.html`](proposals/2026-10-andon/changelog.html), shots in Kante, Leinen, Kante Light and Gold: `proposals/2026-10-andon/changelog-note-*.png`.

| Element | Web | QML |
|---|---|---|
| Note group | `.release-group[data-kind="note"]` > `h3` + `ul`: what users should know without it being a change of its own (a changed default, a step after updating, a dropped platform). Its squares are `--purple`: Kante `#d3869b`, Leinen `#8f3f71`, Kante Light `#8e44ad` (dark `#b56fd0`), Kante Gold `#c497a8` (ume). Not `--info`: info is cyan in every theme, the colour of `improved`; not orange or red, which stay with `fixed` and `breaking`. The colour is only on the squares (at least 4.5:1 on ground and cards, 4.1:1 on Kante Light dark cards, as `breaking`), the text stays `--fg2`; the heading word carries the meaning | – |

### Added in Kante 1.27

Wishes from a QA round of Kontra, the bass trainer: platform controls that stayed light on a dark Kante page, a primary action that did not stand out in Kante Light, wizard steps told apart by colour only, and three things the notation lacked. All of it works in System, Kante and Kante Light; the API only grows, nothing changes for existing callers. Catalogue with shots in Kante and Kante Light: [`proposals/2026-10-kontra/bauteile.html`](proposals/2026-10-kontra/bauteile.html) (`wishes-controls-*`, `offpitch-*`, `chords-keys-*`).

| Element | Web | QML |
|---|---|---|
| Switch | `.switch` | `KanteSwitch`: a `QQC2.Switch` with `KanteCheckSkin`'s switch shape (square track, square knob that snaps to its end; on and off differ by the knob's side). Same API as the Switch. Kante Light keeps the platform's switch, as every control there |
| Combo box | `select` | `KanteComboBox`: a `QQC2.ComboBox` with `KanteFieldSkin` and a Kante list: the popup on a cut card with a cyan bar (`KantePopupSkin`), rows drawn over the style's `ItemDelegate` (the row under pointer or keyboard on the cyan tint with a 3 px cyan edge, the chosen one in the strong text colour, medium weight), 40 px high; `invalid` for a red bottom edge. A plain `QQC2.ComboBox` with `KanteFieldSkin` keeps the style's list (a combo box deletes a delegate it replaces, so a skin cannot swap it back). `KanteFieldSkin` draws its arrow now (no icon theme needed) and keeps the value 8 px off the frame |
| Primary in Kante Light | – | `KanteButton` with `Emphasis.Primary` is drawn by Kante in Kante Light too (other emphases stay the platform's): filled in `KanteStyle.primaryColor`, cut at two corners, bold label. `primaryColor` / `primaryHoverColor` / `primaryPressedColor` / `primaryTextColor`: in Kante the accent as before; elsewhere the platform highlight moved in lightness (hue kept) until its label reads at 4.5:1 (Breeze `#3daee9` with white was 2.4:1; it becomes `#1478ac`, 4.7:1), hover and pressed one and two steps further from the label |
| Steps | `.steps` (already: tick, inset frame) | `KanteSteps`: a sign per state besides the colour (WCAG 1.4.1): done a check on a filled square and a 4 px bar, current its number on a filled primary square, a 2 px outline round the step and a 6 px bar, upcoming its number in a hollow square and a 2 px bar. Screen readers hear "Step 3 of 4: Level, current" (`stepText`, `stateNames`). It grows with the label for large fonts |
| Note state "offpitch" | – | The right note, its pitch off by more than the app's cents limit. `KanteNoteMark` draws a wave (round, where check and cross are straight; level, where the arrows point), in the warning colour it shares with early / late (right note, not quite right). `cents` (NaN = none) shows "+32 ct" / "−18 ct" beside the sign (`showCents`; `centsWidth` for a legend's layout) and is read out ("Unsauber, +32 ct"). `KanteStyle`: `noteStateColor("offpitch")`, `noteStateNames.offpitch` ("Unsauber"), `noteStates` (every state with a sign, legend order), `centsText(c)`, `centsUnit` ("ct"). `KanteTabLane`, `KanteTabStaff`, `KanteBassStaff`: a note's `cents`, `setNoteState(index, state, cents)` (cents optional), `centsOf(index)`, `showCents` (Full marks only); the lane's summary counts it ("Unsauber 2"). `KanteFretboard` has roles, not states, and is unchanged |
| Chord symbols | – | `KanteBassStaff`: `chords` [{time, text}] and a `chord` per bar (at its start), above the staff, left-aligned over the note at their time; one that would run into the previous moves right. "#" shows as ♯, a "b" after a note letter or before a digit as ♭ ("Bb7" B♭7, "C7b9" C7♭9). The staff moves down by their row only when there are chord symbols. Screen readers hear "Akkord Am7" (`chordText`) |
| Key per bar | – | `KanteBassStaff`: `bars[i].keyFifths` (also read as `key_fifths`), the key from that bar on. Where it changes: a thin double bar line, then the new key; naturals stand only alone, for all of the old key when the change goes to C, never mixed with new signs; at the start of a line both show in the line's header. Notes are spelled and get accidentals in their bar's key. `keyFifths` stays the key of the first bar; without per-bar keys the layout is the old one |

### Added in Kante 1.28

Wishes from Kontra, the bass trainer (2): input choices that are not available yet, help next to a term, a number field and alternate endings in the tablature. All of it works in System, Kante and Kante Light; the API only grows, nothing changes for existing callers. Catalogue with shots in Kante and Kante Light: [`proposals/2026-10-kontra/bauteile.html`](proposals/2026-10-kontra/bauteile.html) (`wishes2-controls-*`, `volta-*`).

| Element | Web | QML |
|---|---|---|
| Disabled segment | `.seg button:disabled` or `[aria-disabled="true"]`: muted, faded and struck through, `cursor: not-allowed`; a `title` can say why | `KanteSegmented.disabledIndexes` (list of indexes, e.g. `[1, 2]`): label and icon in the disabled colour, faded and struck through (not colour alone); no click, `select(i)` ignores them, Left / Right skip them; screen readers get the disabled state (the radio button part is `enabled: false`). The tooltip (`tooltips`) still shows on hover, so it can say why. `isDisabled(i)`. The whole control with `enabled: false` is dimmed to half opacity like the other controls and takes no click or key |
| Info tip | `details.help` (1.11) | `KanteInfoTip`: a "?" `KanteToolButton` next to a term. `term`, `info` (tooltip and accessible description), `accessibleName` (plain text, default "Help for " + `term`; an app with its own translations sets it). The text shows on hover, on keyboard focus and on click or tap; a click keeps it open until a second click, Esc or leaving focus. A question mark, no icon: it shows with every icon theme |
| Spin box | `input.input` with `type="number"` (the text field) | `KanteSpinBox`: a `QQC2.SpinBox` with `KanteFieldSkin`, same API (`from`, `to`, `stepSize`, `value`, `editable`, `textFromValue`, `valueFromText`, `validator`, `valueModified()`, keys Up / Down), `invalid` for a red bottom edge, 40 px high in Kante. `KanteFieldSkin` (every spin box with it): + or − fades at its limit and when disabled (`atLimit(dir)`). Kante Light keeps the platform's spin box |
| Volta brackets | – | `KanteTabStaff`: `bars[i].endings`, the alternate endings a bar belongs to as written, e.g. `[1]`, `[2]` or `[1, 2]` (a number n reads as `[n]`; left out or `[]` for none). Bars in a row with the same endings share one bracket above the bar numbers, numbered "1." or "1., 2." at its start; closed on the right when its last bar has `repeatEnd`, else open (the last ending). A bracket that runs on to the next line goes on there without number and hook. With endings the staff moves down by the bracket row (`endingRow`), without them the layout is the old one. Screen readers hear "Volta 1" for the current bar (`endingText`, "Volta %1") |
| Written bar numbers | – | `KanteTabStaff`, `KanteBassStaff`, `KanteTabLane`: `bars[i].number`, the bar's label as the app sends it (a number or a string, e.g. the written bar number), so unrolled repeats read "5, 6, 5, 6" as in the score; left out, empty or `null`: index + 1 as before. The staffs' screen-reader text says it too ("Bar 5 of 32": %1 the label, %2 still the count of bars played). Bars the bass staff adds after the last given one count on from its number |
| String colours | – | The string palette moves from `KanteTabLane` into `KanteStyle` (owner's decision, Kontra round 8): `stringPalettes` ["kante", "mono", "bright"], `stringPalette` (the app's preset, default "kante", set once), `stringColor(s, preset)` (string 0 = lowest, repeats after six; `preset` defaults to `stringPalette`), `stringColors(count, preset)` (a list, count default 6). "kante": purple, cyan, yellow, strong text, muted, info (the lane's old palette); "mono": every string in the strong text colour; "bright": orange, info, yellow, purple, cyan, strong text. Roles only, no new tokens. `KanteTabLane`, `KanteTabStaff` and `KanteFretboard` share `stringColors` (list, 0 = lowest; a string it leaves out takes `KanteStyle.stringColor`), so an app passes one list, or sets `KanteStyle.stringPalette` and passes nothing. Tab staff: string lines and the fret numbers of pending notes (all notes in Quiet marks; in Full the state colour wins, the current note stays strong); fretboard: string lines (markers keep their role colours and shapes). Colour is never the only sign: strings keep their names and rows. Note: tab staff and fretboard drew their strings muted before; they now follow the palette |

### Added in Kante 1.29

Colour labels in apps, and an audio meter for mixers (lmix). `KanteLevelMeter` (1.23) stays the input check with zones in words; `KanteAudioMeter` is the console meter: one level, peak hold, scale, also vertical. Seven labels, the same on the web and in QML: red, orange, yellow, green (aqua), cyan, blue, purple.

| Element | Web | QML |
|---|---|---|
| Colour label | `data-label` also takes `orange` and `cyan` | `KanteStyle.labelColor(name)`, names in `KanteStyle.labels`; palette roles `labelRed` … `labelPurple`. A label is data, so it keeps its colour in System and Kante Light too (light or dark by the theme). Name the label beside the colour |
| Audio meter | – | `KanteAudioMeter`: `level` in dBFS (undefined: no signal), zones positive up to `warnAt` (−18), warning up to `dangerAt` (−6), negative above, from `floor` (−60); peak-hold mark (`holdMs`, 1500), `showScale` (1.45; before: `scale`) labels the floor, both limits and 0 (crowded labels drop out, floor and 0 stay; 1.82: `scaleUnit`, e.g. "dB", follows each label and counts in the room they need), `vertical` fills bottom up; tooltip and accessible name give the value |

### Added in Kante 1.30

The keyboard view for Kontra's bass over MIDI (persona P5 Aylin, a keyboarder who plays bass lines with her left hand; journey J-E1): an instrument profile can be a key range instead of strings. Presentational like the other practice components; colour is never the only sign, every marker has a shape; nothing moves on its own (the lane follows `position`), so reduced motion has nothing to stop. No web twin: the practice components are QML only. Catalogue with shots in Kante and Kante Light: [`proposals/2026-10-kontra/bauteile.html`](proposals/2026-10-kontra/bauteile.html) (`keyboard-*`).

| Element | Web | QML |
|---|---|---|
| Key geometry | – | `KanteKeyLayout` (non-visual, shared by keyboard and lane): `low`, `high` (MIDI, 60 = middle C), `width`; `noteNames` (12 names from C, default C, C♯, D, E♭, E, F, F♯, G, A♭, A, B♭, B; the app sets its language, e.g. German H for B), `middleCOctave` (4: MIDI 60 is C4). Piano proportions: white keys equally wide (`whiteWidth`), black keys 0.58 wide and 0.63 long, set off the boundary as on a real keyboard. `x(m)`, `keyWidth(m)`, `isBlack(m)`, `nameOf(m)` ("E1"), `keyAt(px, blackLevel)`, `count`. A range that starts or ends on a black key starts or ends at its edge |
| Keyboard | – | `KanteKeyboard`: keys `low`..`high`; `noteNames`, `middleCOctave`; `keyNames` CKeys (default: "C2" on every C), WhiteKeys, None; `markers` [{midi, role, label, cents}] with a shape per role as on `KanteFretboard` (`current` filled square and the key tinted, `next` hollow square, `root` diamond, `scale` round dot; `label` inside) and the note states `hit`, `wrong`, `missed`, `early`, `late`, `offpitch` as `KanteNoteMark` signs (offpitch with its cents); markers outside the range are left out. White keys in the lighter of ground and text colour, black keys in the darker, so it reads as a piano in dark and light. `interactive` (default false, a display like the other instrument components): Tab focus, Left / Right, Home / End move a cyan focus ring (`focusKey`), Enter / Space or a click fire `activated(midi)`. Screen readers hear the markers ("Current: D2; Next: E2"; `roleNames`, `markerText`) |
| Key lane | – | `KanteKeyLane`: falling notes over the keys, `KanteTabLane`'s twin for keys: `notes` [{time, duration, midi, state, label, cents}] (the tab lane's notes with `midi` instead of string and fret), `position`, `pixelsPerSecond`, `playLine` (0..1 from the bottom, default 0.2 as the lane), `bars` (with `number`), `loopStart` / `loopEnd`, `marks` Full / Quiet / Off, `showCents`, `setNoteState(index, state[, cents])`, `resetStates()`, `stateOf(i)`, `centsOf(i)`, `stateRevision`, `nextIndex`. Same width, `low` and `high` as a `KanteKeyboard` below it: its columns stand over the keys. A note is a block in its key's column with a square head at its onset (key name or `label` on it, `names`), pending in `noteColor` (info), states by sign as on the lane. Black key columns tinted, a line at every C. Same speed design as the lane: one moving strip, note visuals made asynchronously near the view; signs only while their head is in view (the software renderer does not clip a Shape) |

### Added in Kante 1.87

From klang (an experimental music player): a card that stays inside a scroll area, a hatched fill, a hover tip for any item, a canvas that follows the style, labels on dark stages, an inline choice in running text and more legend keys. Catalogue: [`proposals/2026-11-klang/bauteile.html`](proposals/2026-11-klang/bauteile.html).

| Element | Web | QML |
|---|---|---|
| Fix: card in a scroll area | – | `KanteCard` is a `Shape`, and on some renderers (the software renderer, the one of the offscreen tests) a Shape draws outside the clip of its ancestors: a card of the third row, completely out of view in a `KanteScrollArea`, showed over the legend below it. `KanteCard` now draws its Shape as a layer on the software renderer, where the clip of the scroll area applies to it (a layer around the whole scroll content turned transparent parts black when the content held underlined text, so only the Shape is one). Tests `qml/tests/tst_kante_cardclip.qml` |
| Hatched fill | `i.rest` in `.sumbar` and `.legend` (1.48; since 1.87 on `--line-hatch`) | `KanteHatch` (from klang): diagonal lines on a plain ground for a share that is not data but a remainder: the open rest of a sum, "unknown", "not available", the part of a layer nothing fills. `color` (default `KanteStyle.frameColor`, the web's `--bg2`), `background` (default transparent), `step` (width of a line and of a gap, default `KanteStyle.hatchStep` 6, the new token `shape.lines.hatch` / `--line-hatch`; half of it for a small key), `framed` (a one pixel frame in `color`, default false). The lines rise to the right, as the web's `-45deg` gradient; drawn in a `KanteCanvas`, so they follow the style. Kante, Kante Light and System draw the same. A pattern is never the only sign: name the share beside it. `KanteLegend` takes it as a key (`marker: "hatch"`). Test `qml/tests/tst_kante_klang.qml`; gallery section "1.87 · klang" |
| Hover tip for any item | – | `KanteHoverTip` (from klang): a tooltip for an area, a point, a band, a word; `KanteInfoTip` is a "?" button. Inside the item (`Rectangle { KanteHoverTip { text: "Bass, 60 bis 250 Hz" } }`) or `target: item`. Shows while the pointer is over the target (after `delay`, default 300 ms; beside the pointer) and while the target has keyboard focus (at once, under the target; the target needs `activeFocusOnTab: true`), hides when either ends. `text` (empty: nothing), `enabled`, read only `shown`, `popup` (its `ToolTip`). Kante: the dialog card with the cut corner and the focus bar (`KantePopupSkin`) as menus and popovers; Kante Light and System: the platform's `ToolTip`. Not read to screen readers: give the target `Accessible.description` the same text. Test `qml/tests/tst_kante_klang.qml` |
| Canvas that follows the style | – | `KanteCanvas` (from klang): a `Canvas` that repaints itself when the kind (System, Kante, Kante Light), light or dark or any role colour a drawing reads (text, accent, focus, card, sunken, frame, rule, ground, stage, `markerRadius`, `borderWidth`) changes, so a drawing with `KanteStyle` colours needs no `requestPaint()` wired to `KanteStyle.kind` or `light`. `repaintOn: [model, hovered]` adds the app's own values. Draw in `onPaint` as with a `Canvas`; a drawing that reads `Kirigami.Theme` directly is not followed, read `KanteStyle`. Test `qml/tests/tst_kante_klang.qml` |
| Labels on a stage | `.stage` restores the dark colours | `KanteStyle.stageLabelColor(name)` (from klang): `labelColor(name)` of the dark theme, for surfaces that are dark in every theme (`stageColor`: monitors, previews, a map at night). Same names (`KanteStyle.labels`); unknown name gives transparent. See the picture areas under the roles. Test `qml/tests/tst_kante_klang.qml` |
| Inline choice in text | – | `KanteChoiceText` (from klang): a cloze, a sentence with words that cycle through options when tapped ("Es ist [spät]. Ich bin [müde]"); a word game, a language lesson. `model` `[{ text: "Es ist " }, { choices: ["früh", "spät"], index: 1 }, { text: "." }]` (`index` default 0), signal `chosen(part, index)` (`part` is the place in `model`), `text` (the sentence now), `indexOf(part)`, `textOf(part)`, `cycle(part)`, `font`, `color`, `choiceColor` (default `accentTextColor`). Wraps like text, at the spaces. A choice is underlined and in the accent colour (not colour alone), takes Tab focus with a frame in the focus colour, and Enter, Return, Space, a click or a tap move to the next option (the last to the first). A `KanteHoverTip` lists the options; screen readers hear a button named with its word and described with the options. The component keeps the picks; an app that stores them writes `index` back into its model. Test `qml/tests/tst_kante_klang.qml` |
| Legend: marker shapes | – | `KanteLegend.marker` (from klang): the shape of every key, `"fill"` (default, as before), `"ring"` (an outline in the item's colour, `lineWidth` thick: a range, a hollow point), `"line"` (a short line, `lineWidth` thick, 1.5 key sizes long: a line series) or `"hatch"` (a small `KanteHatch`: the rest, the unknown share; colour default `frameColor`). An item sets its own `marker` in the model, so one legend tells a ring from a filled point. Test `qml/tests/tst_kante_klang.qml` |
| Talk control, shared | – | `KanteTalkBase` (no look): what `KanteTalkButton` and `KanteTalkRound` share: `talkState`, `mode`, `level`, the words (`titles`, `hints`, `hint`), what a press means, Space and Enter, the signals. An app uses the two buttons |
| Wheel ground, shared | – | `KanteWheelGround`: the dark ground of `KanteDetentWheel` and `KanteZoomWheel` with the frame, or the focus ring (`focused`) in its place. An app uses the two wheels |
| Note words, shared | – | `KanteNoteWords` (non-visual): the words of the note views (states, techniques and their results, cents, rehearsal marks). `KanteStyle` holds the one instance and hands every name on; an app sets and reads them there (`KanteStyle.noteStateNames`) |
| Heat grid drawing, split off | – | `KanteHeatPlan`: the Canvas that draws the cells of `KanteHeatGrid` (fill, frame, plate, number), without input, labels or focus. An app uses the grid |
| Axis arithmetic, shared | – | `KanteAxisMath` (non-visual): round steps, the decimals a label needs, the ends and ticks of an axis, for `KanteLineChart`, `KanteScatterChart`, `KanteBarChart` and `KanteScaleBar`. `KanteStyle.niceStep` still hands its step on. Test `qml/tests/tst_kante_axismath.qml` |
| Bar times, shared | – | `KanteBarTimes` (non-visual): a bar's start, number and the bar at a time, the part in effect and the rehearsal marks, for the two lanes and the two staffs. An app uses the four views. Test `qml/tests/tst_kante_bartimes.qml` |
| English words, German shipped | – | Every built-in text of `qml/Kante` is English and in `qsTr()`; the German texts are in `i18n/kante_de.qm` (see "Words and translations"). New properties: `KanteDateField.previousMonthText` / `nextMonthText`, `spaceHint` of the talk buttons. `KanteBassStaff` names notes in English (B, ♯, ♭); with the German file H, is, es. Test `qml/tests-de/tst_words_de.qml` |

### Added in Kante 1.86

From Klappe: a caption halo for plans, an edge grip for a folded column, a scale bar for a plan, a picked marker in the track timeline that the keys move and a table header that sorts. From Klecks: room for pictures in an option tile. For Klappe Companion and Mitori: a bento for start pages and a thumb bar. From Kontor (a web interface for a music collection): a shelf of spines, a cover wall, an album hero, lyrics lines, finds, a picture comparison, path blocks and a folder tree (web only).

| Element | Web | QML |
|---|---|---|
| Tuner note | – | `KanteTunerGauge`: the note name grows into the room under the scale, up to `maxNameGrow` (4) times (for Kontra) |
| Level zone once | – | `KanteLevelMeter`: the zone is named under the track only, no longer in the read-out too (for Kontra) |
| Notation over tablature | – | `KanteBassStaff.alignTo`, `KanteTabStaff.alignTo` (default null): each names the other staff. With the same bars, bars per line and width, header and bar padding are the wider of both, so bar lines, notes and the position line stand at the same x (for Kontra) |
| Stripboard colours | `data-strip="int-day\|ext-day\|int-night\|ext-night"` on a strip (a `small` takes the quieter ink); custom properties `--strip-<name>`, `--strip-ink`, `--strip-ink-dim` | `KanteStyle.strips`, `stripColor(name)`, `stripInk`, `stripInkDim`; palette roles `stripIntDay`, `stripExtDay`, `stripIntNight`, `stripExtNight`, `stripInk`, `stripInkDim`. From Klappe's shooting schedule: the classic INT/day white, EXT/day yellow, INT/night blue, EXT/night green, as surfaces with two lines of text. Both inks read at 4.5:1 or more on all four in dark and light (test `qml/tests/tst_kante_strip.qml`). Write INT/EXT and day/night on every strip, and part the strips by a line or a gap: white has no edge on a light ground |
| Sweep over days | – | `KanteCalendarGrid.sweepable`: a drag over days picks a stretch, tinted meanwhile; `daysSwept(from, to)` comes on release, the earlier day first. A tap stays `dayClicked`, a finger still scrolls the page. Off by default. Klappe's blocked times need it |
| Bento | – | `KanteBento`: a grid of tiles for a start page, for Klappe Companion (tiles the person arranges) and Mitori (a fixed start menu). `columns` (default 2, 4 from `unit(680)` width), `spacing`; each child with a `key` is a tile and takes the first place it fits, in the sequence of `order` (keys; unnamed ones after, as declared), by `columnSpan` and `rowSpan` (sizes 1 × 1, 2 × 1, 2 × 2); `shown: false` leaves it out. Any item can be a tile, also one in another look. Every cell is as high as the fullest tile needs, at least `minCellHeight` (`unit(120)`); with `fillHeight` (the room on the page) the cells grow up to `maxCellHeight` (`unit(240)`). `cellWidth`, `cellHeight`, `rows`, `shownKeys`. `arrangeable` (default false): press and hold lifts a tile, dragging moves it while the others make room, Escape puts it back, Ctrl and an arrow moves the tile in focus; `arranged(order)` asks the app, which stores the order and writes it to `order`; hidden tiles keep their place in it. `moveTile(key, steps)` for a menu (on past a place that the packing would undo), `cancelArranging()`, `liftedKey`. The page under it does not scroll during a drag. Arrows move the focus. `picking` (with `arrangeable`), for a page in an arranging mode: a tap picks a tile (`pickedKey`), the next one moves it there, a tap on itself lets it go; nothing opens. `sizeOf(key)` names a tile's size as `KanteBento.Size` (Small, Wide, Big). Tests `qml/tests/tst_kante_bento.qml`, `tst_kante_bento_pick.qml`; gallery section "bento" |
| Bento panel | – | `KanteBentoPanel`: under a `KanteBento` with `picking`: name, size and "Hide" of the picked tile; with none picked how to move one, and the hidden tiles to show again (`hiddenKeys`, default every tile with `shown: false`). `sizeAsked(key, size)`, `hideAsked(key)` and `showAsked(key)` ask the app, which stores and sets the tiles. Texts: `tipText`, `hideText`, `hiddenText`, `sizeTexts`. Test `qml/tests/tst_kante_bento_pick.qml`; gallery section "bento" |
| Bento tile | – | `KanteBentoTile`: a `KanteOptionTile` that opens something and shows what is in there: sign (`icon` or `glyph`) top left, `figure` and `unit` top right (`aside` adds items), the body (default slot) in the middle, `stretch` gives it the free height, `text` and `hint` at the bottom, `corner` for a button bottom right. `titleOnTop` and `subtitle` for a big tile; `tier` None, Good, Check, Bad as a bar along the top edge (name the state in words too); `filled: false` shows bars while the values are worked out. Screen readers hear a button with text, figure, unit and hint. `KanteOptionTile.barColor` is new for it |
| Rows and switches hold their content | – | `KanteListRow` is as high as its marker and trailing item, also `stacked`; a hidden item counts, and an item must not bind its height to the row's. `KanteSwitch`: a label longer than its room wraps, in every style |
| Thumb bar | – | `KanteThumbBar`: the one to three most frequent actions of a page, fixed at the bottom: `startAction`, `mainAction` (yellow), `endAction` (Actions; null leaves the button out), each at least 56 px high and equally wide, unless a label needs more than its share and the others can spare it; `bottomInset` for a gesture area. Test `qml/tests/tst_kante_thumbbar.qml` |
| Path as a way | – | `KantePath` extended: `connected: true` joins the node bars. An entry may be a card: `badge` (a review pill, "2 fällig"), `image` (url, at the right), `actions` [{id, text, emphasis: primary\|quiet\|normal, image}] as buttons in the node (`actionTriggered(index, id)`). Entries with `folded: true` stand behind one toggle row after the others: `foldedText` (empty: nothing folds) while closed, `foldedOpenText` while open; the row stays where it is, keeps focus and tells a screen reader `expandable` and `expanded` (`foldedOpen`; not on Qt 6.10). Without these the path draws as before |
| False colour | – | `KanteFalseColor`: how far each part of a picture is from a reference, in stops, as a coarse grid over a camera picture (Klappe Companion's greenscreen meter): `values` (row by row, null: not measured, the picture shows), `columns`, `tolerance` (a third of a stop), `limit` (one stop), `strength`; a tap (`current`) or hover marks a cell, its value shows in the picture and is read out (`shown`, `formatter`, `accessibleName`). `KanteStyle.falseColor(level)` 0 to 4 and `falseColorInk`, the same in every theme. `KanteFalseColorScale` beside it: five `labels` (set them when you set `tolerance` or `limit`) and a `title`; never without it. `entries` [{color, text}] (first on top; empty: the five levels) shows a scale of the app's own, such as a camera template's legend, each text in the dark or light ink that reads on its colour; `orientation: Qt.Horizontal` lays the patches side by side, from under to over, for a line under a picture. Test `qml/tests/tst_kante_falsecolor.qml` |
| Waveform | – | `KanteWaveform`: per column of a picture the darkest, middle and brightest value over a target band: `model` (`{low, mid, high}` or null), `minValue`, `maxValue`, `bandFrom`, `bandTo`, `ticks`, `formatter`, `yTitle`, `xTitle`; `traceSource` (url of an image drawn as the trace in place of `model`), `panes` (names such as `["R", "G", "B"]` for an RGB parade: equal columns with a rule between and each name in its colour, `paneColor(name)`; `[]`: one pane), `groundOpacity` (0 to 1, below 1 the picture under it shows through). Test `qml/tests/tst_kante_analyse.qml` |
| Vectorscope | – | `KanteVectorscope`: where a picture's colours lie around the circle of hue, for Klappe Companion's camera monitor. Square, sized by its parent, on the stage ground. Graticule: outer circle (100 % saturation), inner circle (50 %), cross, the six 75 % targets R, Mg, B, Cy, G, Yl as boxes at their Rec. 709 Cb/Cr positions, worked out from the bars' components (angle and radius each: R 102.9° / 0.77, Mg 49.7° / 0.89, B 354.8° / 0.75, Cy 282.9° / 0.77, G 229.7° / 0.89, Yl 174.8° / 0.75 of the circle; angles counter-clockwise from the right, the circle ends at Cb/Cr 0.5). `traceSource` (url of the trace image, under the graticule), `skinLine` (123°), `barsShown` (default true; false hides the six 75 % targets, own `targets` stay), the trace image fills the square of side 2 × `radius100` around the centre, so chroma 0.5 at its edge circle matches the graticule, `targets` [{name, angle, radius, color}] as dashed boxes with their name, `gain` (1 or 2: radii are enlarged and targets that leave the circle are hidden, so all six at 2; "2×" in the corner; the trace is the app's to draw at that gain), `title`, `accessibleName`, `accessibleDescription`; `pointOf(angle, radius)`, colours from `KanteStyle.scopeColor(name)`. Test `qml/tests/tst_kante_analyse.qml` |
| Page dots | – | `KantePageDots`: the page indicator for swiping between views: `count`, `currentIndex` (the app's binding), `names` (tooltip and screen-reader text; else "2 / 4"); the current dot wide in the primary colour, the others small. A tap on a dot or Left/Right sends `activated(index)`; every dot has a tap area of `touchSize` (default max(44, unit(44)); for a 48 dp rule max(48, unit(48))). Test `qml/tests/tst_kante_analyse.qml`. |
| Frame guide | – | `KanteFrameGuide`: frame lines for an aspect ratio over a picture: `ratio` (width / height, 0: nothing), `sourceRatio` (of the picture underneath, default 4/3, centred in the item), `label` (in the top right corner). Dims what lies outside (stage ground, alpha 0.6), frame border and a centre mark in the accent colour; `picture` and `frame` give the rectangles. Takes no input. Test `qml/tests/tst_kante_analyse.qml` |
| Overlay button | – | `KanteOverlayButton`: a button for floating over a live camera picture: translucent stage ground, `text`, `checkable` and `checked` (checked: filled with the primary colour, dark text), `minHeight` high (default max(44, unit(44)); for a 48 dp rule max(48, unit(48))), cut corner and heading font as `KanteButton`; `sign`: a Component drawn in place of the words (`KanteGear`). `KanteToolButton` and `KanteChip` take their ground from the theme and a chip is 24 px high, so neither covers it. Test `qml/tests/tst_kante_analyse.qml`. |
| Detent wheel | – | `KanteDetentWheel`: a wheel to choose one of a few options over a live picture, upright (a side bar) or flat (above a shutter): `names`, `spoken` (full names for a screen reader), `currentIndex`, `orientation`, `stepSize`, `grip` (0 follows the finger, 1 clings hard). Drag, tap, mouse wheel, arrow keys, Home, End. `activated(index)`; `grain()` (running between two), `detent()` and `stopped()` (its end) for the app's haptics. Test `qml/tests/tst_kante_monitor.qml`. |
| Zoom wheel | – | `KanteZoomWheel`: a wheel that turns freely between `from` and `to` over a live picture, as the zoom ring of a lens: `value`, `marks` (values engraved with their number), `format` (value => text), `orientation`, `octave` (pixels from a value to its double). Drag, tap, mouse wheel, arrow keys (a notch), Page Up and Page Down (the next mark), Home, End. `moved(value)`; `grain()` (a notch), `detent()` (a mark) and `stopped()` (its end) for the app's haptics. Test `qml/tests/tst_kante_zoomwheel.qml`. |
| Shutter button | – | `KanteShutterButton`: the round button that takes a picture over a live one, `text` (screen reader), `diameter` (default max(64, unit(64))), `tone`. Test as above. |
| Gear | – | `KanteGear`: a drawn gear for settings, `color`; needs no icon theme. |
| False colour layer | – | `KanteFalseColorLayer`: a shader (`KanteFalseColorLayer.frag`, built by `tools/build-shaders.sh` into the committed `KanteFalseColorLayer.frag.qsb`) that colours a live picture per pixel by bands of its Rec. 709 luma: `source` (an item such as a `VideoOutput`; a `ShaderEffectSource` copies it and hides the original), `bands` [{from, to, color}] (0 to 1, the first band that holds a pixel wins, at most ten, more are ignored; in none: grey luma), `strength` (0 to 1); `colorAt(luma)`. Copy the `.qsb` with the `.qml` files (see "Compile the module ahead of time"). Needs the GPU scene graph: the software renderer draws no shader. Put a legend beside it. Test `qml/tests/tst_kante_analyse.qml` (the pixel test skips without a GPU path; run it with `QT_QUICK_BACKEND=rhi QT_QPA_PLATFORM=offscreen`) |
| Exposure colours | – | `KanteStyle.exposureColor(name)`: the named colours of camera makers' exposure (false colour) scales, `purple`, `blue`, `teal`, `green`, `darkGrey`, `lightGrey`, `pink`, `straw`, `yellow`, `orange`, `red` (palette group `exposure`, role `exposurePurple` and so on), the same in every theme; another name: `stageTextColor`. `exposureInk(name)` and `pictureInk(ground)`: dark or light ink, whichever has more contrast (4.5:1 or more on all eleven), for a legend. Use with `KanteFalseColorLayer` bands and `KanteFalseColorScale.entries`. Test `qml/tests/tst_kante_analyse.qml` |
| Mono layer | – | `KanteMonoLayer`: a live picture in black and white on the graphics card (`KanteMonoLayer.frag`, built by `tools/build-shaders.sh` into the committed `.frag.qsb`, copied with the `.qml` files). `source` (an item such as a `VideoOutput`; a `ShaderEffectSource` copies it and hides the original), `weights` (a `vector3d` or a list of three numbers: how much red, green and blue make the grey; default Rec. 709 luma 0.2126, 0.7152, 0.0722; `[1, 0, 0]` shows red alone); `colorAt(r, g, b)` is the CPU reference. Needs the GPU scene graph. Test `qml/tests/tst_kante_analyse.qml` (the pixel test skips without a GPU path; run it with `QT_QUICK_BACKEND=rhi QT_QPA_PLATFORM=offscreen`) |
| Lut layer | – | `KanteLutLayer`: a live picture through a colour chain on the graphics card (`KanteLutLayer.frag`, built by `tools/build-shaders.sh` into the committed `.frag.qsb`, copied with the `.qml` files). Per pixel: `decode` (`"srgb"` default, `"linear"`) to linear, `matrix` (a `matrix4x4` with the 3x3 in its upper left, or nine numbers row-major; default identity), `encode` to the LUT's input curve (`"acescct"` default, `"logc3"` (ARRI LogC3 EI 800), `"srgb"`, `"linear"`), then the 3D LUT `lutSource` (a strip of `lutSize` tiles of N x N, width N\*N: tile = blue, x = red, y = green, row 0 = green 0; `lutSize` 2 to 65, default 33; trilinear in the shader; empty, still loading or broken: no LUT; give an absolute url, a relative one is read against Kante's folder), mixed with the input by `strength` (0 to 1). Result clamped, alpha 1. `decodeAt(name, v)` and `encodeAt(name, v)` are the CPU reference of the curves. Needs the GPU scene graph. Test `qml/tests/tst_kante_analyse.qml` (the pixel test skips without a GPU path; run it with `QT_QUICK_BACKEND=rhi QT_QPA_PLATFORM=offscreen`) |
| Picked frame | – | `KantePickedFrame`: the look of a lifted tile (cyan frame, tint, square handle), so far inside `KanteTile.picked`, now shared with `KanteBento` |
| Table header: sorting | – | `KanteTableHeader.sortable` (from Klappe's report tables; also per column `sortable: false`), `sortColumn` (-1 none), `sortOrder`, `sortRequested(column)`, `ascendingText`, `descendingText`: the titles become buttons with hover, Tab focus, Enter and Space and a focus frame for the keyboard; the sorted column shows an arrow; the app owns the order (usually ascending, descending, none) and writes it back. Without `sortable` the header looks and reads as before. Screen readers hear "Title, ascending". Gallery: table header |
| Option tile: media | – | `KanteOptionTile.media` (from Klecks: five brightness levels with preview pictures): items shown above the name and hint, such as `Image`s; the tile keeps its own name (DemiBold) and hint styling, selection look, keyboard focus and screen reader role. Not a default property; without it the tile is as before. Test `qml/tests/tst_kante_optiontilemedia.qml` |
| Picture tile | – | `KantePictureTile` (from Kaiwa: the units of its learning path): a framed picture with its words below on the page, to pick one of several things known by their picture (`KanteOptionTile` puts a picture inside a card). The picture is the default slot (`media`, fill it with `anchors.fill: parent`), `aspect` width over height (2). `tone` colours the 4 px frame (default `frameColor`), which follows `KanteStyle.corners`: the stair and the cut cover the picture's corners; System: square. `title` wraps, `meta` is a small mono line in `metaColor`, `badge` a pill at the picture's top right (`badgeState`, a `KantePill.State`), `dimmed` a scrim with a muted title (say why in `meta`, never the dim alone). `selected` draws a frame around picture and words (muted); keyboard focus draws it in the focus colour, further in on a selected tile; hover a faint one; the app sets `selected`. Click, Space, Return and Enter send `clicked()`, `doubleClicked` as any button. A screen reader hears one selectable button, `reading` (default title, meta, badge). Stretched, the words stay at the top. Test `qml/tests/tst_kante_picturetile.qml` |
| Pixel sprite | – | `KantePixelSprite` (from Kaiwa: its lantern and letter): a small drawing of square dots. `rows` is one string per row, one letter per dot, "." empty; `colors` maps each letter to a colour, which the app takes from `KanteStyle`; a letter without one stays empty. `dot` is the size of a dot in whole px (default `unit(3)`), so the edges stay crisp. Implicit size from the widest row and the number of rows. `reading` is what a screen reader hears; empty: decoration, ignored. No motion. Test `qml/tests/tst_kante_pixelsprite.qml` |
| Shape canvas: caption halo | – | `KanteShapeCanvas.captionHalo` (from Klappe: names and measures on a floor plan crossed by view cones and walls; default `false`): draws every caption with `Text.Outline` in `KanteStyle.backgroundColor`, the theme's ground, so it reads over tinted shapes and lines in light and dark. Nothing else changes; with `false` the captions are as before. Test `qml/tests/tst_kante_captionhalo.qml` |
| Shape canvas: speed of grid and captions | – | `KanteShapeCanvas` (from Klappe) draws and updates faster, the same API: the grid draws only the lines in view (each a one pixel rectangle; a crossing is as dark as before); the caption items are a pool, so a new plan, also through an empty one, reuses them instead of building 272 `Text` items again, and a row is written only where its value changed; the caption extents and colours are worked out once per plan or look, not per caption. A surplus caption item is hidden, not removed (it stays until the canvas goes). 610 shapes, 272 captions, 900x600, GUI thread per frame (setting the property and polish, Xvfb with Mesa software GL, medians; still with the `Canvas`, the offscreen frames since the scene graph are in the row below): pan 15 to 9 ms, zoom 18 to 12, playing plan 22 to 15, new plan 52 to 14. Test `qml/tests/tst_kante_canvaspicture.qml` compares scenes with the plain drawing (within the edge tolerance of the scene graph row below); `qml/tests/tst_kante_captionpool.qml` |
| Shape canvas in the scene graph | – | `KanteShapeCanvas` (from Klappe: panning a 610-shape plan) draws its ground, grid and shapes with `KanteShapePlan` in Qt's scene graph instead of one `Canvas`; needs Qt 6.11 (`ShapePath.cosmeticStroke`). A pan moves one layer, a zoom scales it; each shape is a fill, a selection frame and a line in model units, runs of at most 25 shapes per `Shape`, and only a new shape object writes its paths. **A changed shape must be a new object**: one changed in place and handed in again is not drawn anew. Captions are checked against a box of the view and one view's size around it, so a pan re-checks none until the view leaves it. Frames of 610 shapes and 272 captions, offscreen, before → after: pan 19.5 → 1.5 ms, zoom 17 → 10, the same shapes again 21 → 5, one more shape 16 → 5, a new plan 99 → 78. Edges are smoothed by another rasteriser: the test allows a pixel up to 64/255 from the old picture, and 4 % of the drawn pixels over 24/255 (worst measured 49/255; `qml/tests/tst_kante_canvaspicture.qml`). Tests `tst_kante_shapeplan.qml`, `tst_kante_captionpaint.qml` |
| Edge grip | – | `KanteEdgeGrip`: an upright strip (`heightMedium` wide) at the edge of a window or view that stands for a folded column: symbol (`iconSource`) over the name (`title`) turned along the strip, bottom to top at `edge: Qt.LeftEdge`, top to bottom at `Qt.RightEdge`. Click, Enter, Return and Space send `toggled()`; the app owns the column and `expanded` (open: frame and ink in the focus colour). Its height is that of symbol and name unless the app sets one; then both stand as one group in the middle and the name is elided when it does not fit. Tab focus with a frame, tooltip and screen-reader description from `expandText`/`collapseText`, role button named `title`. Test `qml/tests/tst_kante_edgegrip.qml`; gallery section "randgriff" |
| Scale bar | – | `KanteScaleBar`: `pixelsPerUnit` (px per metre) in, the longest round length of `lengths` (default 0.1 to 50) not wider than `targetWidth` (default `unit(120)`) out as `length`; draws a bar with end ticks and the label, in the locale's decimal separator ("0,5 m"; `unit`, `locale`, or `formatter(length, unit)` for another wording). Hidden when `pixelsPerUnit` is 0. Test `qml/tests/tst_kante_scalebar.qml`; gallery section "maßstabsleiste" |
| Capitals: ß as SS | – | Qt capitalises a lowercase ß to itself, which reads as a B in Rajdhani and JetBrains Mono ("Größe" showed "GRÖBE"). `KanteStyle.caps(text, font)` returns the text with ß and ẞ written SS when `font` is in capitals, else unchanged; the components that draw caller text in `titleFont`, `headingFont` or `labelFont` use it (`KanteSectionLabel`, `KanteButton`, `KanteTabBar`, `KanteHeading`, dialogs, toasts, pills, and so on). Display only: `text`, `Accessible.name` and tooltips keep the original. `KanteSectionLabel` is now an `Item` around a `QQC2.Label` (`text`, `font`, `color`, `elide`, `horizontalAlignment`, `contentWidth`, `rule` as before; aliases of the inner label for what apps set: `verticalAlignment`, `wrapMode`, `maximumLineCount`, `lineHeight`, `textFormat`, `contentHeight`, `truncated`, `padding`, `topPadding`, `leftPadding`, `rightPadding`, `bottomPadding`) |
| Heat grid: drawn, not built | – | `KanteHeatGrid` draws its cells (fills, frames, numbers) in one `Canvas` and keeps one item for the focus, the ring and the focus tooltip and one for the hover tooltip, not about seven items per cell. Screen readers hear a row at a time, as in `KanteCalendarHeatmap`: an item per row with the role `Row`, named with its cells' names (gaps left out), plus the focused cell: 25 rows of 40 columns went from 7197 items to 178, creating from about 300 to 43 ms and a new `cells` from about 80 to 12 ms (offscreen, a loaded machine; `qml/perf/tst_heatgrid_perf.qml`). Looks, keys, focus, tooltips, clicks and accessible names are as before; the contrast of the number is worked out once per level, not per cell. `cellAt(row, column)` stays: it gives any cell of the grid an item lying over it (`row`, `column`, `value`, `level`, `text`, `shown`, `current`), made when asked for and kept, following the scroll and the data, so an app can hang a mark on a cell; the focus item is `kanteHeatCell`. New: `cellRect(row, column)` (a cell's place in the grid), `levelAt(row, column)`, `lookOf(row, column)` (how it is drawn: `level`, `text`, `color`, `framed`, `plate`, `ink`, `shown`, `numbered`) and `rowSummary(row)` (what a screen reader hears for the row). A `formatter` that reads values outside the grid (a language, a unit) redraws the numbers when they change |
| Track timeline: picking a marker | – | `KanteTrackTimeline` (from Klappe: moving a mark of a figure or camera in time without the mouse): a marker takes `selected: true` and is then drawn half as large again in a frame of the focus colour (not by colour alone); `pickedMarker()` gives it as `{track, index}` and screen readers hear its text. A click on a marker, or Enter on the marker under the playhead (again: the next one there, rows top to bottom), says `markerPicked(track, marker)`; a click beside every marker and Escape say `markerPicked(-1, -1)`. The app owns the choice. While a picked marker could be dragged (`draggable`, row shown, nothing locked), Left / Right say `markerStepped(track, marker, direction, shift)` (direction -1 or 1, Shift held) instead of seeking one second; Kante does not move it. Test `qml/tests/tst_kante_timelinepick.qml` |
| Endless web motion on the compositor | Marching stripes (busy button, banner, indeterminate progress bar, page load bar), the skeleton shimmer, Kante Gold's sheen and the running light moved by `transform` on a pseudo-element instead of `background-position` or an animated `@property`, which repainted the element in every frame: one of them cost 16 to 100 ms of main thread a second in Chromium, now about 1 ms. Same picture (pixel comparison in four themes at four points of the loop; stripe edges differ by anti-aliasing). The running light needs `hypot()` and container units (2023 browsers); `.is-pending` keeps its repainting light, which lasts seconds at most. `tools/check-motion.py` (in `build.sh`) fails on an endless animation of anything but transform or opacity | – |
| Hazard stripes: one moving track | – | `KanteHazard` (and `KanteBanner`'s edges) moves one track instead of re-evaluating the place of each stripe per frame: a 1200 px edge took 1.9 s of CPU in 8 s, now 1.2 s (offscreen, software renderer; most of the rest is rasterising there). Test `qml/tests/tst_kante_hazard.qml` |
| Date and time field: popup built on first open | – | `KanteDateField` and `KanteTimeField` build their popup's content (month grid; hour and minute cells) on the first open and keep it, not with the field: a closed date field took 10.3 ms to create, now 1.2 ms; a time field 4.9 ms, now 1.2 ms (offscreen, loaded machine). The popup's `objectName` stays `"popup"`; its content is a `Loader` named `"popupContent"`. Test `qml/tests/tst_kante_lazypopup.qml` |
| Calendar heatmap: days counted, not dated | – | `KanteCalendarHeatmap` counts its days from the first one instead of making a JS `Date` per day, twice (days and month names): half a year 17 → 8 ms to create, five years (Mitori's All years) 174 → 69 ms. A `Date` is made only where a date is formatted (tooltip, screen reader names). Same days, shown days and month names as before, checked against `Date` across leap days, summer time, new year and both first weekdays (`qml/tests/tst_kante_heatdays.qml`); `cells` entries now hold `year`, `month` (0–11) and `day` instead of `date` |
| Tiles and progress bars: no hidden parts | – | `KanteHazard` makes its stripes only while it shows, `KanteBrackets` its corners only from focus to the end of the fade: a `KanteTile` at rest has 32 items instead of 62 (about 1.2 → 0.6 ms to create), a `KanteProgressBar` 700 px wide that knows its value takes 0.05 instead of 0.65 ms |
| Month grid: lighter cells | – | `KanteCalendarGrid` works out the day font once instead of per cell and builds a day's dots and holiday or absence bar only on the days that have them: about 6.2 → 4.7 ms per month (same picture, pixel for pixel). Measure with `qml/perf/tst_calendar_perf.qml` |
| Chart read-out and teleprinter: less main thread | `shrippen.js` parses a chart's line points, labels and values once per element and text instead of on every pointer move: three lines of 3000 points took 1.4 ms a move, now 0.1 ms; a changed attribute is parsed anew. The teleprinter reads all label heights before it empties them: 60 labels forced 65 layouts at load, now 7. `tools/check-js-speed.py` (in `build.sh` with Playwright) keeps both under a budget | – |
| Lighter web files | `docs/v1/shrippen.css` carries no comments (`tools/build-css.py`; 57 → 35 KB gzipped); read them in `css/` and `tokens/`. `fonts.css` loads WOFF2 first and TTF as the fallback (`tools/build-web-fonts.sh`, run by hand when a font changes; Rajdhani without Devanagari): 960 → 118 KB. An app that vendors Kante copies the `.woff2` files too. The scroll meter follows the page's scroll timeline (`animation-timeline: scroll(root)`), without it `shrippen.js` sets `--scroll` on `.nav-meter`: 58 layouts in 60 frames of scrolling, now 0 (`tools/check-js-speed.py`) | – |
| The bar runs around the corner | `.feat`, `.tier-card`, `.hint-card`, `.callout`, `.toast`, `.dialog`, `.sheet`, `.palette`, `.login`, `.status`, `.flow-node`, `.faq details`, `.bulk-bar`, `.editbar`, `a.link-tile`, `.launch`: the colour bar goes on down the cut. `--edge` is its colour, `--edge-w` its height (4 px); a project that recolours `border-top` sets `--edge` too, one that gives the cut up (`clip-path:none`) also sets `background-image:none`. Cards (`.feat`, `.tier-card`) take a faint glow of the bar. Kante Gold keeps its gilded cuts | `KanteCard`: its bar runs down the cut (in a `KanteTile` the picture covers it); `KanteListRow`: the stripe grows in under the pointer, not in System |
| Hero hatching, heading line | `.hero::after` draws fine 45° lines on the right, `.section h2::after` a short bar in `--primary`. Both are pseudo-elements now taken | – |
| Transitions | `js/shrippen-motion.js` (part of the built `shrippen.js`) and the motion block; list under "Motion" above. Checked moving and with reduced motion by `tools/check-transitions.py` | – |
| Cover art | `.cover-art` | – (a square, `--c` or a picture inside; the base of the parts below) |
| Shelf | `.shelf` > `.shelf-tools`, `.shelf-board` (an `a` or `button` with the group, `.spines`, `.num` with the count), `.legend` | – |
| Spine | `.spines` > `a` or `button` with `--c` (colour), `--w` (width, default .5rem), `--h` (height, default the board's; at most the board's) and an `aria-label` (the name); `.is-lean` leans the last one. Hover and focus lift it (only without reduced motion), the focus ring is `--focus` | – |
| Shelf tooltip | `.shelf-tip` (`hidden` hides it): fixed, the app sets `left` and `top` (on hover and on focus); holds a `.cover-art` and text | – |
| Cover wall | `.cover-wall` (auto-filling grid) > `a.cover` > `.cover-art`, `b` (title), `small` (line under it), optional `em` (mark at the top right); `.is-missing` on `.cover` greys it. The picture lifts on hover and focus (not with reduced motion). Not `.wall-stage`, the screen wall of `kante-wall.js` | – |
| Cover choice | `.cover-cell` > `label.check` (checkbox at the top left) + `a.cover`; a checked box outlines the cover in cyan. `.strip-covers`: four covers in a row | – |
| Album hero | `.hero-album` > `.hero-glow` (a `.cover-art`, blurred) and `.hero-body` > `.cover-art`, a `div` with `h1`, `p`, `.btn-row` (main action `.btn-accent`, others `.btn-outline`). Dark in every theme: roles, `--cyan` and `--focus` take the values of Kante dark, also in Gold; a wash over the glow keeps the text at 4.5:1 or more even on a white cover. For a full-width head put it outside the page's column | – |
| Lyrics lines | `.lyrics` > `button` (a click jumps there) or `p` (only shown) > `span.num` (time), `span` (text); `aria-current="true"` marks the current line | – |
| Finds | `.finds` > `.find` > `b` (the figure), `strong` (the finding), `p`, `div` (the action) | – |
| Picture comparison | `.versus` > `figure` (`.cover-art`, `figcaption`), `b` (the arrow), `figure` | – |
| Path blocks | `.path-blocks` > `span` (`--c` colours its lower edge), `i` (the separator) | – |
| Folder tree | `ul.dirtree` > `li` > `span.dir`, nested `ul` | – |
| Goal line name and colour | – | `KanteBarChart.goalColor` (default the accent colour, as before) colours the dashed goal line; `goalLabel` (default none) writes a word above it at the right end, below it when the line is at the top, e.g. `Ziel 5 min`. Test `qml/tests/tst_kante_goalline.qml` |
| Steps met in any order, a cheer | – | `KanteSteps.reached`: indexes of steps that look and read as done wherever they stand (goals met out of order); `celebrate(index, text, author)` pulses one step once (a positive halo; no pulse and no `celebrated(index)` when `KanteStyle.animate` is off) and shows `text` in a small card laid over what lies under the steps (it takes no room, stays inside the window and takes the clicks on its own area while shown), over `author`, for `cheerTime` (4000 ms); a screen reader hears it once, as an alert. Unused, the steps are as before. Test `qml/tests/tst_kante_stepcheer.qml` |
| Steps one below the other | `.steps` (already stacks; `.is-row` is the row) | `KanteSteps.orientation` (default `Qt.Horizontal`, unchanged): `Qt.Vertical` puts the steps one below the other over the full width, for a narrow column: the state's bar at the left edge, the label beside the sign, wrapping. Every label shows (`compact` stays false); a clickable step is at least `unit(44)` high, others as high as their label (about `unit(36)` for one line). Test `qml/tests/tst_kante_stepvertical.qml`; gallery section "navigation" |
| Slim banner with a link | – | `KanteBanner.slim` (default false): one line without stripes, `title` as a bold word, `text`, and `linkText` as a link that fires `linkActivated()` (Tab, Return, Enter, Space, focus brackets, a screen reader hears a link); it wraps when narrow. For a state that is no fault, e.g. `DEMO · recorded answers · Choose a tutor →`. Test `qml/tests/tst_kante_stepcheer.qml` |

### Added in Kante 1.85

From Klappe: a multi-line text field and a floating card without a head line.

| Element | Web | QML |
|---|---|---|
| Scatter chart: own ticks, inverted y | – | `KanteScatterChart.xTickMarks`, `yTickMarks` (`[{ value, label }]`) draw the app's ticks and labels instead of the automatic ones, and `yInverted` turns the y axis (larger y lower). `yFormatter` words the tooltip's y value too. From Klecks: a focus distance in dioptres labelled in metres, "∞" at the top. |
| Text area | `textarea.input` | `KanteTextArea`: `KanteTextField`'s look (`KanteFieldSkin`: sunken box, 2 px bottom edge cyan on focus, `invalid` red, disabled dimmed, placeholder inside the box) around a `QQC2.TextArea`. Grows with its text up to `maxLines` (default 6), then scrolls. Enter starts a new line, Tab and Shift+Tab leave the field (no tab character). `text`, `placeholderText`, `readOnly`, `wrapMode`, `selectedText`, `cursorPosition`; `area` is the inner `TextArea` for the rest. Set `Accessible.name` |
| Opaque surfaces | – | `KanteStyle.opaqueSurfaces` (default `false`): `true` gives `dialogColor` alpha 1 with the same colour. `KanteDialog`, `KanteDialogSkin`, `KanteToast`, `KantePopupSkin` (popups, menus), `KanteSheetSkin` (sheets, drawers) and `KanteFloatingCard` draw their ground with that role, so they follow. For phone apps in daylight, where the page behind shows through a 89–97 % ground; set it once at start. Glass layers (`glassColor`) stay translucent: they blur what lies beneath. Test `qml/tests/tst_kante_opaque.qml` |
| Floating card | – | `KanteFloatingCard`: a Kante card (`dialogColor`, `frameColor`, `chamferSmall`) with a hard shadow floating over content, no head line; the caller sets `x`, `y`. Content as children; `padding` (default `KanteStyle.unit(10)`) is the space to the edge. Implicit size: the children plus the padding on both sides, so a child must not size itself from the card's width. The shadow (the card's shape, 3 px down and right) shows only in Kante (`KanteStyle.themed`). `KanteFloatingPanel` draws its card with it. Test `qml/tests/tst_kante_floatingcard.qml`; gallery section "schwebende karte" |
| Revision colours | `data-revision="white\|blue\|pink\|yellow\|green\|goldenrod\|buff\|salmon\|cherry"` on `.tile`, `.band`, `.strip button`, `.fact`, `.progress-bar > i`; custom properties `--rev-<name>` | `KanteStyle.revisions` (names in the fixed order of screenplay revision pages), `KanteStyle.revisionColor(name)`; palette roles `revisionWhite` … `revisionCherry`. From Klappe: an edge line next to changed lines and a swatch beside the revision's name. Like labels they are data and keep their colour in System. Every colour reads at 3:1 or more (WCAG 1.4.11) on the surfaces a mark sits on (the app roles ground, card, sunken, dialog, selection): dark from 4.08, light from 3.49; on every background token except bg2 (the border colour): dark 3.5 to 16.1, Leinen 3.35 to 7.4, Kante Light 3.56 to 7.6. On bg2 some fall below 3:1. `.stage` and `.strip button` are dark in every theme and use the dark values. Light theme: darker readings of the paper colours, white is a grey (`#717171`). Name the revision beside the colour |
| Shape canvas: caption items | – | `KanteShapeCanvas` captions are `Text` items over the canvas (from Klappe: the 272 captions of a 610-shape plan took half of a frame, `fillText` 45 µs each). The canvas draws shapes only, so a caption costs it nothing and a pan moves one container. Same place, font, size (model units, `captionSize`), line spacing, colour, opacity, `textRotation` about the anchor and culling as before; a caption is no longer a canvas drawing, so glyph edges differ a little (anti-aliasing). A caption sized in model units is a whole pixel size scaled to the exact one. The Text items take no mouse input, and screen readers skip them. Public API unchanged. Plan of 610 shapes, 272 captions, offscreen on a loaded machine: paint handler 20 ms to 5 ms, a whole frame while panning 45 ms to 28 ms. Test `qml/tests/tst_kante_captionitems.qml`; measure with `qml/perf/tst_shapecanvas_perf.qml` |

### Added in Kante 1.84

From Klecks: a line chart for values below 1, with labels that read right.

| Element | Web | QML |
|---|---|---|
| Line chart scale | – | `KanteLineChart.minSpan`: the least height of the scale above `minValue`. Default 1, as before: a series that stays below 1 sits in the bottom of the plot. `minSpan: 0` fits the scale to the data (1-2-5 steps with `axis`); without data, or with only values at `minValue`, a span of 1 stays |
| Line chart labels | – | `KanteLineChart.locale` (default `Qt.locale()`): the axis labels carry the decimals their step needs (0.25 reads "0,25", not "0,3"; 2.5 reads "2,5"), and the read-out writes its values in fixed notation in the locale, with its decimal point and thousands separator ("0,25", "1.234"), never as an exponent. At most 6 decimals: a step below 0.000001 repeats its labels, and a read-out value shows 6 decimals. `tickText(i)`, `valueText(v)` give the texts |

### Added in Kante 1.83

From Klecks: a side panel that scrolls, with a bar the user finds.

| Element | Web | QML |
|---|---|---|
| Scroll area | – | `KanteScrollArea`: a vertical scroll container; children are the content (a `ColumnLayout` with `width: parent.width`), its height is that of its children (a layout's implicit height), its width the area's less the bar. **Bar**: a track and a handle in `sunkenColor`, `ruleColor` and `mutedTextColor` (`focusColor` while dragged, `accentColor` on hover), sized by `KanteStyle` units; shown while the content is higher than the view (`scrollable`), not only while moving, and only then it takes its gutter (`barWidth`) from the content. Drag the handle, click the track to page (0.9 of the view). **Wheel**: Qt's own step is small on Linux, so a `WheelHandler` sets it: one notch is `wheelLines` (default 3) lines of `lineHeight` (default `KanteStyle.unit(24)`), at most half the view, eased over `KanteStyle.durationFast` (at once without `KanteStyle.animate`); a touchpad's pixel deltas pass 1:1 and at once. **Keys** (area focused): Page Up / Down (0.9 of the view), Home, End. `contentY` (writable), `scrollBy(px)`, `scrollTo(y, immediate)`, `scrollToTop()`, `scrollToEnd()`. **Nested scrollers**: a `ListView` or `Flickable` inside keeps its own wheel events while it can move; at its end the area takes them. A wheel with Ctrl, Shift or another modifier is not taken by the area: it goes on to a parent's handler (a zoom, say), and nothing scrolls. There is no touch drag or flick; wheel, touchpad, bar and keys scroll. Not for horizontal scrolling. Content that shrinks when narrower (scaled to the width) takes its size from `area.width - area.barWidth` (not its parent's width, which follows the bar), or the bar comes and goes without end. Test `qml/tests/tst_kante_scrollarea.qml`; gallery section "scrollbereich" |
| List view | – | `KanteListView`: a `ListView` with `KanteScrollBar` (the bar of `KanteScrollArea`, now a shared component) at its right edge instead of the style's, which the desktop style draws over the rows. Sections, `currentIndex`, `keyNavigation`, delegates and `positionViewAtIndex` work as in `ListView`. An existing list swaps the type, drops its attached `ScrollBar.vertical` and sizes its delegates by `rowWidth`. **`rowWidth`**: the view's width less the bar's gutter while the bar shows (`scrollable`), else the full width; delegates, section delegates, headers and footers use `width: ListView.view.rowWidth`. `barWidth` as in the scroll area. Drag the handle, click the track to page (0.9 of the view); the wheel is the `ListView`'s own. No touch, no horizontal bar. Rows that shrink when narrower (a page scaled to the width) take their size from `width - barWidth`, not `rowWidth`, or the bar comes and goes without end. Test `qml/tests/tst_kante_listview.qml`; gallery section "listenansicht" |

### Added in Kante 1.82

From Klappe: notes on a plan that turn with a selection.

| Element | Web | QML |
|---|---|---|
| Caption rotation | – | `KanteShapeCanvas` shape `textRotation` (degrees, clockwise like `rotation` of an image, default 0; Kante 1.82, for Klappe's note cards): all lines of the caption are drawn turned about its anchor, the centre of the shape's box, the circle's or line's caption spot, or for `textAnchor: "topLeft"` the polygon's **first point** (the top left corner when the corners are listed from there clockwise, which a turned card keeps; an unturned caption keeps the corner of the box). Gap and line spacing turn with it. A card turned by an angle with the same `textRotation` carries its text inside. 0 or none: the caption is drawn as before, the same picture. Captions out of view are hidden, turned ones by a circle about the anchor that holds all lines. Test `qml/tests/tst_kante_canvastext.qml` |

### Added in Kante 1.81

From Klecks, Kontra, Klappe and Mitori: what their screens built locally. All generic.

| Element | Web | QML |
|---|---|---|
| Least step width | – | `KanteSteps.minStepWidth` (default `KanteStyle.unit(110)`, as before): the least width of a step with its label; a smaller value lets more steps keep their names before the bar turns compact (8 steps in 848 px) |
| Tool button icon fallback | – | `KanteToolButton`: with an `icon.name` or `icon.source` that is not found (the theme lacks the name, the url does not load) the button shows its `text`, also with `display: IconOnly`, as `TextOnly`; an icon that is there stays alone. A name wins over a url, as drawn: a missing name shows the text even if `icon.source` loads. Kante and System. The app no longer needs a probe `IconImage` of its own (Klappe's `PlanTools`). Needs `text`. Gallery: section buttons |
| Line chart thresholds | – | `KanteLineChart.thresholds`: `[{ value, color, series, label }]`, dashed horizontal lines (1.5 px, as the goal line of `KanteBarChart`). `color` colours the line, `series` (index) takes that series' data colour, neither: the accent colour; `label` is written above the line at the right end, or below it when there is no room above it. Without `maxValue` the scale grows to hold the line; above a fixed scale it is not drawn. `yOf(value)` gives its y |
| Line chart axis captions | – | `KanteLineChart`: `xStart`, `xEnd` (under the plot, left and right), `xTitle` (centred below them), `yTitle` (above the y labels, left). The chart keeps the room itself (`padTop`, `padBottom`, `plotHeight`), a caller sets no margins. `compact` shows none. Without them the layout is unchanged |
| File drop area | `.drop` | `KanteFileDrop`: files and folders from the file manager. `hint`, `chooseText` (the button; empty: none), `dropped(urls)`, `chooseRequested()`, `dragOver`. Dashed outline, cyan while a drag is over it. Takes Tab; Return, Enter and Space fire `chooseRequested()` (the app opens its file dialog); a drag without urls is refused. `KanteDropZone` stays the placeholder of a tile dragged inside the app |
| Note mark motion | – | `KanteNoteMark`: a live mark whose `noteState` turns to "hit" pulses once (scale 1.15 to 1, `duration`); to "wrong" or "missed" it shakes sideways (2 units, twice, within `duration`). A transform of the sign: size and layout stay, neighbours do not move. `play()` runs the motion of the current state (the lanes call it for a note changed while playing); marks created in a state, also those a lane rebuilds, stay still. Only with `KanteStyle.animate`. `moving` tells a motion runs |
| Dialog motion | – | `KanteDialog` fades and scales in (opacity 0 to 1, scale 0.96 to 1, `duration`) and fades out (`durationFast`). Only with `KanteStyle.animate`; without it `enter` and `exit` stay as the style (or the app) set them |
| Tile image and placeholder | – | `KanteTile.source` (image url, scaled to fill and cropped) and `placeholder` (default true): while no image is on screen (no `source`, loading, failed) the stage shows a sunken field with a picture sign. `content` still goes on top. `name` and `figure` are optional: with both empty (`captioned` false) the caption row is left out and the tile is only as high as its stage plus the bar |
| Combo box keys | – | `KanteComboBox` (focused) takes plain letters and digits, arrows, Home, End and Space itself, Return and Enter while its popup is open (they choose); Delete, Backspace, Page Up and Down and, with the popup closed, Return and Enter, which the box does nothing with, stay with the window (`Keys.onShortcutOverride`), so a window `Shortcut` on "l" or "1" no longer fires while the box has focus. Ctrl, Alt and Meta combinations and Escape still reach the window. `KanteSearchCombo` is a text field and already takes its keys |
| Clickable steps | – | `KanteSteps.clickable` (default false) and `activated(index)`: click, Return, Enter or Space; the steps take Tab, show a frame under the pointer and focus brackets |
| Plan image | – | `KanteShapeCanvas` shape `kind: "image"` (for Klappe, a floor plan as background): `source` (absolute url or path; a relative one resolves against Kante, so pass `Qt.resolvedUrl(…)`), `points: [x, y]` top left corner, `width`, `height` (model units), `rotation` (degrees, clockwise, about the corner), `opacity` (0..1). Drawn in shape order; a missing image draws nothing and is no error; never hit (keyAt, clicks and drags see through it) |
| Heat grid reserves | – | `KanteHeatGrid.reserveRowLabels`, `reserveColumnLabels` (labels that may come) and `reserveColumns` (columns the implicit width keeps room for): a grid that switches between data sets keeps its cells in place. The label room takes the longest of the reserve and its own labels, within `rowLabelWidth` and `columnLabelMaxLength`. Empty (default): unchanged |
| Failed steps | – | `KanteSteps.errors`: indexes of failed steps, passed, current or upcoming: negative bar, an exclamation mark on a filled negative square, label in the negative colour, a current step's outline negative; no done check. Screen readers hear "Fehler" (`stateNames.error`) |
| Tile image size | – | `KanteTile.sourceSize` goes to the image's `sourceSize`: a big photo is decoded at that size (e.g. `Qt.size(360, 240)`), not at its own. Unset: full size, as before |
| Scatter chart | – | `KanteScatterChart`: `points` `[{ x, y, series, shape, label, size, angle }]` on an x / y plane, all in one Canvas (batched by shape and colour, 20 000 points stay cheap; only the hovered or focused point gets a ring and a tooltip). `shape` `"dot"` (default; square in the Kante style, round elsewhere), `"triangle"` (turned by `angle`, degrees counter-clockwise from +x, default 90: up; e.g. a camera's view direction) or `"cross"`; `size` scales the mark (`pointSize` at 1; a cross 1.5, a triangle 2.5 times). Colour: `valueKey` (a field of the points) on four levels of `KanteStyle.levelColor` from `scaleColor` (focus colour) between `minValue` and `maxValue` (NaN: from the points); else `series` → `KanteStyle.dataColor(series)`; else `pointColor` (`dataColor(0)`). Dots lie under crosses under triangles, each by ascending level. `equalAspect`: one unit as long on both axes (a map, a top view), the shorter axis grows around its centre, both tick at the same step. Axes: ends rounded out to 1-2-2.5-5 steps (`xMin`, `xMax`, `yMin`, `yMax` fix them; NaN: from the points), a grid line and a label per tick, `xTitle`, `yTitle` with `xUnit`, `yUnit` (`unit` sets both) in brackets ("Ost (m)"). `xTickMarks`, `yTickMarks` `[{ value, label }]` replace the automatic ticks of an axis with the app's own (a grid line and the label at each value; a tick outside the axis is left out, the ends stay as without, so fix them to show every tick; e.g. dioptres labelled in metres: `[{ value: 0, label: "∞" }, { value: 0.5, label: "2" }]`); `yInverted` (default false) lets larger y lie lower, so that 0 = ∞ is at the top. The tooltip's y value comes from the data; `yFormatter` (`function (value) -> string`, default null) words it in the axis' unit, e.g. metres for dioptres (`formatter` still words x, y and the legend alike). `legend` (default on when it has entries): a `KanteLegend` below, a key per `seriesNames` entry ("" leaves one out), then one per level, bounds on a round step from a multiple of it, the top bound reaching the highest value, so a top level can stay empty ("0–5", "5–10"; `levelOf` cuts at the same bounds; without a fixed `minValue` / `maxValue` a single value takes the top level and the legend shows only that value, "5"); `exactLevelStart` (default off) starts the first level at the lowest value (`minValue`, else the points') instead of a rounded-down multiple of the step ("3–23", not "0–20"); `openTopLevel` (default off) writes the top key "≥ n" (its start, never above the highest value, so the step may shrink), as `levelOf` already puts every value above the last bound there; `integerLevels` (default off) for counts such as views: whole-number steps (at least 1), keys without decimals ("3", "3–22", each ending on its last integer), and with fewer integers in the range than levels only as many levels as integers, in the top colours; it combines with the two options above; `legendModel` for a legend of one's own. Tooltip on hover and on focus, also the accessible description (`tipOf(i)`): `label`, the coordinates with unit ("x 1,27 m · y 3,40 m"), `valueTitle` and the value. `interactive` (default true): Tab focuses a point (`currentIndex`), the arrows go to the nearest point in their direction, Home / End to the first and last point inside the plot, Enter / Space or a click fire `activated(index)`; at the edge the focus stays. `xOf(v)`, `yOf(v)`, `pointAt(x, y)` and `axes` give the drawn geometry. The x axis is not mirrored right to left |
| List row text that wraps | – | `KanteListRow.overflow` (from Mitori: a tablet list cut long technique names): `KanteListRow.Overflow.Elide` (default, one line each, cut with "…") or `Wrap` (name and second line take the lines they need, the row grows, `trailing` stays beside them). A `stacked` row wraps as before |
| Tablature that fills its height | – | `KanteTabStaff.fill` (from Kontra: four lines and a third of the page empty): as many lines as fit at `lineSpacing`, no more than the piece needs, then the spacing grows until they fill the height, up to `maxGrow` times (default 1.5); a staff lower than one line shrinks. Bars per line stay as at `lineSpacing`. `systems` is not read then, `shownSystems` tells the lines; the height comes from outside. Without `fill` nothing changes |
| Staffs that stay fast | – | `KanteTabStaff`, `KanteBassStaff` (from Kontra: a page turn took 57 ms, a resize step up to 550 ms): lines are kept while they stay in view, so a page turn builds only the line that comes in; inputs that change together (a resize changes width, bars per line, spacing, header) lay out once per turn of the event loop; bar lines, stems and beams of a tab line are one shape; technique signs, labels and note marks are built only when they show something. `settleMs` (default 0) waits that long after the last change of size, spacing or `minBarWidth` before laying out (`layoutSize`, `layoutSpacing`, `layoutMinBarWidth` are the ones in use), also when only the spacing changes; for a window being dragged, or a presentation that goes full screen and scales the spacing at once. `lineRevision` counts the layouts |
| Staffs that move | – | `KanteTabStaff`, `KanteBassStaff` with `KanteStyle.animate`: on a page turn the lines move up, the top one fades out and the next comes in at the bottom; a line that comes or goes when the room changes fades in or out while the others move to their place; a new spacing grows or shrinks the lines from their old height (up and down only, the width stays). In the first moments after it was made (`grown` false, `KanteStyle.durationSlow` after its first layout) a staff takes changes of its room at once: a page still laying out does not grow the lines in. A note mark built by a state change on a live line moves as a live mark does. Without motion everything jumps as before |
| Glass panel | – | `KanteGlassPanel`: a layer over an app's content that shimmers through blurred, as Plasma's popups (first user: Kontra's mixer over the staffs). `blurSource` (the content behind, a sibling below the panel, not its ancestor), `edge` (`KanteGlassPanel.Edge` Top, Bottom, Left, Right), `open`, `panelSize` (size along the edge's axis, default the content's), `padding`, `barColor` (4 px accent bar on the inner edge, default none), `accessibleName`; children are the content. It slides in along the axis of `edge` (a transform, so the caller's anchors stay; `KanteStyle.durationSlow` in, `duration` out) and jumps without `KanteStyle.animate`; while sliding it lies outside its place, so clip the parent. `shown` (open or still moving), `moving`, `slide` (0..1). Blur: a live `ShaderEffectSource` of the part of `blurSource` under the panel (it follows the slide and both items' geometry; still, the panel draws no frames of its own), through `MultiEffect` (`KanteStyle.glassBlur`), tinted with `KanteStyle.glassColor`; a line in `frameColor` on the inner edge. Closed it costs nothing (no copy, no effect). Without a GPU (`software`, Qt Quick software renderer), without `blurSource` or with `blurAllowed: false` there is no blur (`blurred` false) and the tint is the denser `glassDenseColor`. A rectangle: the blur cannot follow a cut corner. System style: tint from the platform ground. Tokens: app roles `glass` (dark `bg0` 0.93, Leinen `bg-panel` 0.94: close to `glassDense`, because a renderer that cannot blur, or a panel too thin to smear much content, still tints as if it had — content behind reads as shapes, not text), `glassDense` (0.96, 0.97), shape `glassBlur` 48 (round 22, owner 13.11.2026: 0.72/0.74 and 32 let text behind the mixer and the settings header read) |
| Setting group tile | – | `KanteSettingGroup` (from Kontra: a long settings page): a `KanteCard` tile with a header row (the group's `title` as a `KanteHeading`, `countText` right-aligned in `KanteSectionLabel` style, e.g. "5 Einstellungen"; the app writes the plural text) and the rows below, as children. `count`: the visible `KanteSettingRow`s inside (also nested; any item with `isSetting: true` counts as one), kept live as rows come, go or hide. `Accessible.role` Grouping, `name` the title |
| Tab bar: underline look, manual activation, accessible name | – | `KanteTabBar.look` (`KanteTabBar.Look` `Notched`, default, or `Underline`: plain text and a 2 px accent line under the selected tab, for a bar in a page header; the line and the accent text colour carry the selection, not colour alone), `activation` (`KanteTabBar.Activation` `Automatic`, default: Left/Right select and activate at once, like a tap, as every existing app relies on; `Manual`, round 23: the arrows only move the selection, the bar keeps focus and nothing opens; Return, Enter, Space or a tap activate it — `KanteStickyHeader`'s tabs only, so the page does not jump on every arrow) and `accessibleName` (`Accessible.role` PageTabList) |
| Sticky, shrinking page header with a scrollspy | – | `KanteStickyHeader` (from Kontra: a long settings page): a page's title and a `KanteTabBar` (Underline look, `activation` Manual), one tab per section, over a `KanteGlassPanel` that blurs the page under it. `flickable`, `title`, `model` (tab labels), `targets` (the section item of each tab, e.g. `KanteSettingGroup`s), `tabsName`. `currentIndex` follows the section at the top as the page scrolls (scrollspy); the arrow keys only move the bar's own selection (it keeps focus, nothing scrolls yet), a tap, Return, Enter or Space activate it and scroll there. The scrollspy stands aside only from an arrow move until it is acted on, the user scrolls by themselves or the bar loses the focus (`browsing`); after `scrollTo` the jumped-to tab stays current until the page moves (`jumped`), also at the page's bottom, where the last tab would otherwise win. `scrollTo(index)` scrolls that section to just below the header and then moves the keyboard focus to its first control, as a Tab from the section's top would. Past `shrinkAt` of scrolling the header shrinks to `compactHeight` (smaller title, less padding; `KanteStyle.animate`, else at once); `expandedHeight` is reserved at the top of the content. Pair it with `KanteFocusFollow.topInset` |
| Focus follower under a sticky header | – | `KanteFocusFollow.topInset`: height of a layer that covers the view's top (a sticky header); the focused item is kept below it, not under it |
| Track timeline | – | `KanteTrackTimeline` (from Klappe, floor plans for a film shoot): tracks over time. `duration`, `position` (seconds, the playhead), `tracks` `[{ name, label, shown, segments: [{ from, to, text, selected }], markers: [{ at, text }] }]` (`label` a colour of `KanteStyle.labels` or "text", "muted", "accent", "focus", "warning", "ground" (the app's background: a sign on a filled bar reads in every label colour); `""` or an unknown name gives the text colour), `trackHeight`, `labelWidth`. A ruler with ticks at a readable step, one row per track with its name and an eye button (`hideText` / `showText`, the app's words, give "Ausblenden: Spur 1" as tooltip and name for screen readers; `toggleShown(track)`), segments as bars with their text, a selected one framed in the focus colour and bold, markers as diamonds with a tooltip, hidden rows dimmed, the playhead over all rows. `seek(seconds)` on click or drag, Left / Right one second, Home / End (the item takes Tab); `segmentClicked(track, segment)`. `timeAt(x)`, `xAt(seconds)`, `segmentAt(x, y)`, `markerAt(x, y)`. Dragging, opt-in with `draggable: true`: a marker moves in time (`markDragged(track, marker, seconds, done, shift)`), so does a segment's start or end (`edgeDragged(track, segment, edge, seconds, done, shift)`, edge `"from"` / `"to"`). A press that moves less than `dragStart` stays a click (seek, `segmentClicked`, so a narrow segment is still picked); a drag shows a line with its time (`formatTime(seconds)`, default `m:ss.d`) and the resize arrow over what can be grabbed; hover and tooltip stay. Kante does not snap: the app answers in the signal and may set `dragSeconds` to show a snapped time; `done` is the release. `locked: true` on a track, marker or segment, and a hidden row, take it out of the dragging. `grabAt(x, y)`. Never by colour alone: text in the segment, a diamond for a marker, bold and a wider frame for the selection |
| Shape canvas | – | `KanteShapeCanvas` (from Klappe): a pannable, zoomable vector view for a plan drawn from data. `contentWidth`, `contentHeight`, `gridStep` (model units, e.g. metres), `shapes` `[{ kind: "line"\|"polyline"\|"polygon"\|"circle", points: [x0, y0, x1, y1, …], radius, width, label, stroke: "solid"\|"dashed"\|"dotted", fill: "none"\|"solid"\|"tint", text, key, selected, opacity }]`, shapes drawn in order in Qt's scene graph (`KanteShapePlan`, needs Qt 6.11), captions as Text items over it. A changed shape must be a new object: one changed in place and handed in again is not drawn anew. `label` is a colour of `KanteStyle.labels` or "text", "muted", "accent", "focus", "warning", "ground" (the app's background: a sign on a filled shape reads in every label colour); `width` is in model units (0 = hairline); `text` stays at the small font's size at every zoom; selected shapes are framed in the focus colour; `opacity` (0..1, default 1) fades a shape of any kind with its frame and caption. `zoom` (pixels per model unit, read / write), `fitOnLoad`, `fit()`, `mapToModel(px, py)`, `mapFromModel(x, y)`, `keyAt(px, py)`. Wheel or pinch zoom about the pointer; pan with the middle button, with space held or from empty ground; plus, minus, 0 and the arrows when focused. `shapeClicked(key, x, y)` and `shapeHovered(key, x, y)` (key `""` over nothing; x, y in model units) for the app's own selection and tooltip. Hit test: inside a filled polygon or circle, or within a few pixels of an outline, line or polyline; the topmost shape wins |
| Shape canvas: editing | – | `KanteShapeCanvas.editing` (from Klappe: moving figures and drawing walls on a floor plan): the left button edits instead of panning; `shapeDragged(key, fromX, fromY, x, y, done)` reports a left drag, `key` of the shape it began on (`""` on empty ground), start and current point in model units, `done` on release. The canvas changes nothing; the app moves or draws and hands back new `shapes`. Pan stays on the middle button and with space held |
| Ground label | – | `KanteShapeCanvas` shape `label: "ground"` (for Klappe: a dot in a filled circle): the app's background (`KanteStyle.backgroundColor`), so a sign on a filled shape reads in every label colour. Fill and stroke take it like any label |
| Popover at a point | – | `KantePopover.openAtPoint(x, y, item)` (for Klappe: a card beside a figure on a plan): x and y in the coordinates of `item`; the card opens right of the point, left when there is no room, its top near the point, kept inside the window, with a small pointer on the side facing the point and clear space around it. `pointerSide` ("left" or "right", the side that bears the pointer; "" after `openAt`, and after `openAtPoint` when there is no room for a pointer) and `pointerY` tell where it landed. `closeOnOutside` (default true): false keeps it open on a press outside, Esc still closes it. `openAt(item)` is unchanged |
| Popover beside a rectangle | – | `KantePopover.openAtRect(item, rect, bounds, side)` (Kante 1.81, for Klappe: a card beside an element on a plan, kept inside the plan): `rect` in the coordinates of `item`, `bounds` an Item (null: the window); the card opens right of the rectangle, left when `bounds` has no room, its top near the rectangle's middle and inside `bounds`, the pointer at the middle, `pointerSide` and `pointerY` as after `openAtPoint` (which is `openAtRect` with an empty rectangle). `side` (`KantePopover.Side` `Auto`, `Right`, `Left`) forces a side. `rectSlot(item, rect, bounds, side)` → {x, y, side, fits, mid} (`mid`: where the pointer aims, below the card's top) tells where the card would stand, in the coordinates of `item`, without opening it, for an app that chooses the side itself (to keep clear of the mouse). Test `qml/tests/tst_kante_popoverrect.qml` |
| Command palette | – | `KanteCommandPalette` (for Klappe: Ctrl+K in an editor): a card at the top middle of the window with a `KanteTextField` over the matching commands. `commands` `[{ id, text, group, also, keys, enabled }]` (`also`: extra search words, a string or a list, never shown, e.g. the name in another language; `keys` a string or a list, one `KanteKeycap` each; `enabled: false` shows the command dimmed, the arrows skip it and it does not fire). Filter: every word of the search is a part of the text, the group or `also`, any case; an empty search lists all. `fallback` (`null`, or `{ id, text }`; `icon` is ignored, there is no icon column) is the only entry when a search finds nothing, instead of `emptyText`: Enter or a click fires `triggered(fallback.id)`, and `query` still holds the typed text after the close, so the app can bind `text` to "Search for “" + query + "”". Matches stand under their group (`KanteSectionLabel`), commands without a group first, then the groups as they first appear. Up and Down move (round at the ends), Enter fires, Esc closes; the pointer highlights, a click fires. `triggered(id)` (the palette closes first), `open()`, `close()`, `query`, `entries`, `current`; `placeholderText`, `emptyText`, `accessibleName` are the app's words |
| Floating panel | – | `KanteFloatingPanel` (for Klappe: tools over a borderless floor plan): a Kante card with a hard shadow floating over content; the caller sets `x`, `y`. Head line with `title` (`KanteSectionLabel` style) and a sign that folds it; `collapsed` (default false) shows the head only, then the height is `headerHeight`; `toggle()`; `collapseText`, `expandText` (tooltip and screen readers). Content as children, sized by the caller; the panel is as wide and high as they and the head. The head takes Tab and shows a frame; Enter, Return, Space or a click fold it |
| Split handle: fold | – | `KanteSplitHandle.collapsible` (default false), `collapsed` and `collapseToggled(collapsed)` (for Klappe: a side column that folds away): with `collapsible` a double click, Enter, Return, Space or the screen reader's press action asks to fold the pane, or to open it again, instead of going back to `defaultValue`; the signal carries the state it asks for. Without `collapsible` the keys do nothing. The app owns the state and the size, like `value`: it sets `collapsed` and the size, the handle changes nothing itself. Without `collapsible` a double click resets as before |
| Tile without a tier | – | `KanteTile.tier: KanteTile.Tier.None` for a picture nobody judges: a plain bar (`frameColor`) and a muted figure. Every tile is a button with its name and figure to a screen reader. `implicitHeight` follows the width a grid gives the tile, so the caption stays under the picture. Test `qml/tests/tst_kante_tile.qml` |
| Tile stage ratio | – | `KanteTile.stageAspect` (width over height, default 1.5: 3:2 as before) for a stage of another shape, e.g. 2.39 for a storyboard frame. The stage and the tile's `implicitHeight` follow it |
| Shape canvas speed | – | `KanteShapeCanvas` paints faster (from Klappe: 610 shapes and 272 captions took 20 ms to record, a frame of a playing plan): colours, caption colours and tints are worked out once per paint, the context's dash, fill colour and text alignment are set only when they change, shapes and captions outside the view are skipped. 610 shapes with 272 captions: 20 ms to 15 ms; the same plan zoomed in three times (a ninth in view): 16 ms to 6 ms. The picture is the same, pixel for pixel, for glyphs up to two em wide (CJK included). What is left is `fillText` (about 45 µs a call in Qt, 12 ms of the 15): the cost grows with the number of captions in view. Measure with `qml/perf/tst_shapecanvas_perf.qml` (not in the normal suite) |
| Transport markers and tenths | – | `KanteTransportBar.markersVisible` (default false; for Klappe: cue points) adds two drawn buttons beside play, to the previous (before the frame buttons) and the next marker (after them); `markerStepRequested(-1 \| 1)` asks for the jump, the app knows the markers; keys `[` and `]` with `markersVisible`; `markerBackText`, `markerOnText` are the app's words. `timeFormat`: `"m:ss"` (default, as before) or `"mm:ss,d"` (tenths of a second, cut off, comma: "01:05,3") for `positionText`. `time(s)` follows it |
| Shape canvas: caption lines | – | `KanteShapeCanvas` shape `text` may hold `"\n"` (from Klappe, notes as text cards): each line is drawn under the one before, 1.25 font sizes apart; the canvas does not wrap, the app does. `textAnchor: "topLeft"` on a polygon starts the caption at its top left corner with a small margin (default `"center"`, as before). Shapes and captions out of view are still skipped, now by the height of all lines |
| Shape canvas: caption in model units | – | `KanteShapeCanvas` shape `captionSize` (from Klappe, notes that must fit a card at every zoom and on paper): the caption's font size in model units. It then scales with the zoom (lines 1.25 sizes apart, margin 0.3 sizes for `textAnchor: "topLeft"`) and is left out below 4 px. Without it the caption keeps the small font at every zoom, as before. The canvas font string now ends in `, sans-serif`: Qt ignored a family it did not know and fell back to 10 px |
| Shape canvas: double click | – | `KanteShapeCanvas.shapeDoubleClicked(key, x, y)`: as `shapeClicked` (`key` `""` on empty ground, x, y in model units, left button); both clicks of the double click still report `shapeClicked`, the double click follows the second |
| Shape opacity | – | `KanteShapeCanvas` shape `opacity` (0..1, default 1, clamped; from Klappe, plan layers shown at 30 / 60 / 100 %): fades the fill, stroke, selection frame and caption of a shape of every kind, not only `kind: "image"`. The hit test ignores it |
| Note state, shared | – | `KanteNoteState` (non-visual; Kante 1.24, 1.27, 1.31 kept the same code four times, now once): the state, cents and technique result of each note, apart from `notes`. `notes` (set by the view, not bound: a binding loops), `revision`, `hidden` (marks Off), `stateCounts`, `techniqueCounts`; `setNoteState(i, state[, cents])`, `setTechniqueResult(i, result)`, `resetStates()`, `stateOf(i)`, `centsOf(i)`, `techniqueResultOf(i)`, and as shown (`hidden` gives "pending" / ""): `shownState(i, revision)`, `shownTechniqueResult(i, revision)`, `techniqueSummary(revision)`, `centsSuffix(i, revision)`; signals `stateSet`, `techniqueSet`, `reset`. `KanteBassStaff`, `KanteTabStaff`, `KanteTabLane`, `KanteKeyLane` hold one and hand on; an app uses their functions as before |
| Staff frame, shared | – | `KanteStaffFrame` (non-visual): what `KanteBassStaff` and `KanteTabStaff` share besides their notation. The room (`width`, `height`, `spacing`, `minBarWidth` taken over at once or `settleMs` after the last change, as `layoutSize`, `layoutSpacing`, `layoutMinBarWidth`), the layouts of the lines on show (`lineCache`, `lineModel`, `syncLines()`; a page turn lays out only the line that comes in), the loop cut into lines (`cutLoop`, `loopX`) and the lookups in time (`lastAtOrBefore(list, t)`, `barAt(bars, t)`, `barLabel(bar, i)`). The staffs fill its inputs; an app has no use for it |

Fixed: `KanteHeading` titles in Kante follow `horizontalAlignment` (section labels stay left, beside their rule); a `KanteScope` held as a property or with its own content finds its window through its target and no longer writes the themes it dressed once that has left the window or once a part below has been taken apart (no binding on `enabled` any more; with Kante off, the target's roles still follow its parent); `KanteSettingRow.resetText` is `qsTr("Reset")` (was German). Screen readers press segments of `KanteSegmented`, tabs of `KanteTabBar` and `KantePageBar` and the cross of `KanteCallout` (before, only a tap did). `KanteButton` builds its hard shadow, focus ring and icon only when they show (about a tenth less time to create a button).

### Fixed in Kante 1.81.1

Found by Kurrent's performance test (its task list opened in 8 to 10 s of main-thread time).

`KanteToolButton`: Kante's ground and its content (layout, `KanteIcon`, label) sit in `Loader`s active while `KanteStyle.themed` only; before, every tool button built them and hid them in System. `KanteButton` (and the generated `KantePlasmaButton`): the shape and Quiet's ground are `Loader`s active where Kante draws (`drawn`, and themed for Quiet), the label is a `Loader` active while `drawn`. Per button, created in a row (`qml/perf/tst_controls_perf.qml`, offscreen, fastest of five): `KanteToolButton` in System 1.07 → 0.75 ms (a plain `ToolButton`: 0.57 ms), `KanteButton` 1.98 → 1.25 ms. Test `qml/tests/tst_kante1811.qml`.

### Added in Kante 1.80

From Jidoka (scripts on a schedule): the state of a run in colour, sign and word, the last runs as a strip with a read-out per run, and a lane chart of runs over a day. All generic: any list of results over time can use them.

| Element | Web | QML |
|---|---|---|
| Pill by result | `.pill[data-state="ok\|warn\|bad\|run\|off"]` (existing uses of `ok`, `warn`, `off` now show colour and sign too, e.g. Andon `editor.html`, Leuchtfeuer `app.js`): ✓, !, ✕, ▶ (breathes) and – before the word, in the colour of the same state as `.status` | – |
| Status light, running | `.status[data-state="run"]` (info colour) | – |
| Result strip | `svg.ticks` (`viewBox="0 0 <n> 1"`, `preserveAspectRatio="none"`) > one `rect[data-state="ok\|warn\|bad\|run\|off\|miss"]` per run, oldest left; `miss` is hollow and dotted (a run that did not come); shape carries the state as well as colour: ok a short column (lower 55 %, set by CSS `y`/`height`), bad a full column, warn hollow, run hollow dashed, miss hollow dotted; legend `.legend.is-ticks`; `data-tip="Label · value"` per rect gives the read-out inside a `.chart-wrap[data-readout]` with `.readout` (on pointer movement only, not on focus). Legend: `.legend i[data-state]` | – |
| Lane chart marks | In an `svg.chart`: `.ev[data-state="ok\|warn\|bad\|run"]` (circle, rect, bar), `.ev.is-plan` (hollow: planned), `.ev.is-late` (dashed: window without a run), `<a data-tip>` around a mark links it, `text.lane-name` names a row; with `.grid`, `.now` and an hour axis in text. `.ev` also colours the bars of a duration chart, with shapes besides colour that hold at any height (`rect.ev.is-bar`: ok a narrow column of half the width, bad the full width, warn hollow, run dashed hollow; lane marks differ by form, circle and square; legend `.legend.is-bars`); a linked mark takes focus without a `--focus` outline: the mark gets a 4 px stroke in `--focus` (it replaces the stroke of a hollow mark), hover lowers the opacity. Legend: `.legend i.is-round`, `i.is-plan`, `i.is-late` | – |

### Added in Kante 1.79

From Mitori: "Discard the round?" with Cancel is ambiguous (abort the round, or cancel the question?). The reject button can be named like the accept button.

| Element | QML | Note |
|---------|-----|------|
| Dialog reject button | `KanteDialog` | `rejectText` names the reject button (Cancel, No, Close or Abort, the first of them the footer has) after what it does ("Keep going" for "Discard the round?"); "": the standard text. Works as `acceptText`: the footer of every style, also after a switch at run time, and after the button box sets its standard texts again (a language change). `rejectButton()` returns the button shown now. Both names together: `acceptText: "Discard"`, `rejectText: "Keep going"` |

### Added in Kante 1.78

For Kaiwa in a window 533 px wide: a list row and a path node that keep their content when space runs out. Both opt-in: without `minTextWidth` and `text` nothing changes.

| Element | QML | Note |
|---------|-----|------|
| List row, narrow | `KanteListRow` | With `minTextWidth` set (default 0: never stack; e.g. `KanteStyle.unit(160)`), when the texts would get less than it, the meta figure and the `trailing` items move to a second line under the texts, left-aligned with them, and title and subtitle wrap instead of eliding; the row grows. `stacked` (read-only) says which state it is in. Wide rows look as before. The focus rules of 1.51 hold in both states: the items keep their place in the Tab order. A row without meta and `trailing` never stacks |
| Path node with a sentence | `KantePath` | An entry of `model` may carry `text`: a third line under title and meta in the body font, wrapped, never elided; the node grows with it. A screen reader hears it after the meta line |

Found in Mitori on Android: with Kante on, Kirigami's toolbar at the top of the window showed the platform's colours (Material: `#fffbfe`).

| Element | QML | Note |
|---------|-----|------|
| Window scope | `KanteWindowScope { window: root }` | Put it into a `Kirigami.ApplicationWindow` instead of `KanteScope { target: root.contentItem }`. It themes the content and the global toolbars of every bar style (ToolBar, Titles, Breadcrumb), on each page and on the page stack's bar. With Kante off the bars have Kirigami's Header colours again. |

```qml
Kirigami.ApplicationWindow {
    id: root
    KanteWindowScope { window: root }
}
```

Pages on `pageStack.layers` (modal pages) get a scope too. Why: Kirigami's bars set the `Header` colour set themselves, which stops them inheriting from the window, so a `KanteScope` on `contentItem` never reached them. Kirigami names no hook for the bars: a page's is `Page.globalToolBarItem`, the page stack's is a Loader inside the `PageRow` that no property names (found from `pageStack.globalToolBar.leftHandleAnchor` upwards). `KanteBarScope` is the scope of one bar; `KanteWindowScope` creates it as the bar's child, so both go together (a scope made by a Loader died before the bar of a page that slides out after a pop). Test `qml/tests/tst_kante178.qml`: bars in the three styles, Kante and Leinen, first, pushed and popped page, and back to the platform's colours.

Bar ground: the page ground (`KanteStyle.backgroundColor`), like the web nav (`.nav` on `--bg-void`), not the window role `dialogColor` that `KanteScope` gives its target. The page and its bar are one surface, set apart by the rule below.

`KanteScope` got two properties for this: `backgroundRole` (KanteStyle role of the target's `backgroundColor`, default `dialogColor`) and `restorePlatform` (Kante off gives the platform's colours back, for a target with a colour set of its own).

The bar scopes are `shallow` (`KanteScope.shallow`, 1.79) unless `KanteWindowScope.shallow` is set (below): while the bar is enabled they do not watch its items (27 to 53 per page bar, the scope on `contentItem` already watches them); a disabled button in an enabled bar is dressed by the scope on `contentItem`, which reaches the bar's items (they inherit the bar's theme, the bar itself does not) and has watched them anyway. Only a disabled bar (the page below a pushed one) is swept by its own scope, since its items would take the window role, not the bar's; enabled again, the scope lets go of them. A shallow scope sweeps a disabled target only once it has stayed disabled for `KanteScope.disabledDelay` (400 ms by default, longer than Kirigami's page slide; 0 = at once): Kirigami disables a page while it slides in, and sweeping the whole page then (about 480 items, 0.9 s on a Pixel 4) held back the first frame; enabled again before the delay, nothing is swept, and `resweep()` takes the same way. The bar scopes set `disabledDelay: 0`: a bar is small, and its scope must dress it before the scope on `contentItem` dresses its items with the window role. Watching them always made a change of style in Mitori about 100 ms CPU slower (Debug, alternating runs: 815 ms against 705 ms with shallow scopes and 676 ms without bar scopes). Tests `tst_kante178.qml` `test_bar_scopes_watch_nothing`, `test_disabled_bar` and `test_disabled_button_in_bar`, `tst_scope_shallow.qml` `test_shallow_short_disable_sweeps_nothing`.

`KanteWindowScope.shallow` (default off) makes the scope on `contentItem` shallow too, for an app whose pages carry a `KanteScope` of their own: the non-shallow one watched every item of every new page (about 200 ms on the desktop, about 1 s on a Pixel 4). What is lost: a disabled item inside an enabled page is then dressed only by a non-shallow scope above it, here or in the page. The bar scopes are then not shallow, so a disabled action in an enabled bar is still dressed (by the bar's own scope). Set it once, at creation: the scopes read it when they are made. Test `tst_kante178.qml` `test_shallow_window_scope_watches_nothing`.

Not themed: the thin separators Kirigami sets to `Header` inside the bars (they keep the platform's line colour). With `KanteStyle.materialStyle` the scope stays off, as `KanteScope` does.

### Added in Kante 1.77

Found by Plasmai's benchmark on Android: the app drew ~90 frames a second and used half a core while idle.

| Element | QML | Note |
|---------|-----|------|
| Busy indicator | `KanteBusyIndicator` | The platform's `BusyIndicator` in a `Loader` active while `running`; stopped, nothing is built and the item is hidden (`indicator` is the built one, else null). Use it instead of `QQC2.BusyIndicator { running: x; visible: x }`: Material fades a stopped indicator out with an `OpacityAnimator`, and an Animator advances only while its item is drawn, so an indicator hidden as it stops never ended its fade and the window drew at the display rate while it was open. |

`KantePullToRefresh` uses it: it built its indicator before the first pull and kept it, hidden, after each refresh.

### Added in Kante 1.76

A strip over a whole piece, for Kontra's song map (LH-FOR-06).

| Element | QML | Note |
|---------|-----|------|
| Song map | `KanteSongMap` | One column per bar, its height the value (a hit rate over the last runs), colour on the `KanteHeatGrid` scale; a bar without data is a dashed mark, never a zero. Tooltip and accessible name say the number (`tips`, default "Bar 5: 82 %"). Drag over bars, or Shift with the arrows and Enter, to choose a range (`rangeChosen(from, to)`, e.g. the loop); the range is tinted and underlined. A long piece keeps bars `minBarWidth` wide and scrolls. Between runs, not while playing. |

### Fixed in Kante 1.76.1

Found by the review of Kante #129.

`KanteSongMap`: mirrored and too long for its width, the view starts at bar 1 (`contentX` at the right end); another number of bars places it at bar 1 again (new values with as many bars keep it, so fresh results do not move the view), a new width or direction keeps its distance from bar 1 (`viewFromStart`); with the focus the current bar stays in view. A shorter piece cuts `selectionFrom`/`selectionTo` at its last bar, or sets both to -1 when no bar of the range is left; neither emits `rangeChosen`.

### Fixed in Kante 1.76.2

Found by Kontra's benchmark of 9.11.2026.

`KanteScope` queues an item with new children once until its sweep, not once per child (`pending`). While Kontra's notation view opened, 5250 entries stood in the queue, and one sweep looked at 1.4 million children: the app stood still for 2.7 s, and for 0.8 s on the next line. Now 17 ms and 10 ms.

### Fixed in Kante 1.76.3

Found by Plasmai's benchmarks (widget: objects created at start; app: pages five to eight times slower than with Kante 1.27).

`KanteButton` (and the generated `KantePlasmaButton`): the `KanteLoader` shown while `busy` sits in a `Loader` that is active while `busy` only; before, every button built it and hid it. Plasmai's widget: 2860 of 20650 objects at start.

`KanteIcon`: an `IconImage` without `name` and `source` looks up an empty name in the icon theme on every change, uncached (~6.5 ms on Plasma; offscreen and in the tests it costs nothing, so it went unseen). `source` is a transparent placeholder (`blank`) unless `iconSource` is a url, and `pick()` runs once per new size (`Qt.callLater`, skipped for the same name and size). Buttons on Plasma: ~9 ms each before, ~1 ms now; `KanteDateField` 50 → 22 ms.

### Added in Kante 1.75

A document read in its own page, with marks on what the fields hold.

| Element | CSS | Note |
|---------|-----|------|
| Document page | `.doc-reader` > `.doc-reader-bar` + `.doc-pages` > `.doc-page` > `canvas`/`img` | The page a `.doc-view` frame shows: a bar and the pages to scroll |
| Mark in a document | `.doc-mark` | What a field holds, marked on a `.doc-page`; its box is set by script |

### Fixed in Kante 1.75.1

Found by Mitori's performance test (five years of practice days on one page).

`KanteCalendarHeatmap`: the days are drawn as one `Shape`, a path per level (`levelPaths`), not a `Rectangle` per day; `cellLevels` holds each day's level in the order of `cells`. Screen readers hear a week at a time: an item per column, named with the week's days in full and their tips (`weekName(week)`). Mitori's page of five years: 744 ms before, about 525 ms with this alone; a new size draws the paths anew instead of moving 1800 items.

### Fixed in Kante 1.74.3

Found by Mitori's QA round (keyboard, English).

`KanteOptionTile`: Return and Enter choose; title and hint wrap to two lines. `KanteTile`: Enter too.

### Fixed in Kante 1.74.2

Found by Mitori's performance test (five years of practice days on one page).

`KanteCalendarHeatmap`: one tooltip and one pair of handlers for all days, the dates from one list `cells`; `cellAt(x, y)` and `hoveredIndex` are new. A year: about 95 ms before, about 47 ms now.

### Fixed in Kante 1.74.1

Found by running real plasmoids against 1.73.0.

`KanteIcon`: in a layout on Plasma icons came out grey and soft, because the theme's file was picked before the size was known. It now picks after the size is set, and again at a new size. `KanteButton`: under the desktop style (padding 0) icon and label ran to the edge; with a label it now keeps at least 8 px on each side, a lone symbol stays in the middle even on a narrow button, styles with at least that much padding are unchanged, Fusion (4 px) gets a little wider.

### Added in Kante 1.74

A workbench that keeps the receipt in view (Andon: the VAT bench, where each open bank line becomes a finished expense). The fields stand beside the document, and each field shows what its sources say.

| Element | CSS | Note |
|---------|-----|------|
| Wide bench | `.bench.is-wide` | A narrower list, for a desk with a document |
| Desk with a document | `.bench-doc` > `.bench-main` + `.bench-side` | Fields left, document right; the side stays in view while the fields scroll. Stacks in a desk under 44rem; above that a table too wide for its column scrolls sideways rather than run under the document |
| Document | `.doc-view` | An `iframe` or `img` filling the side; also an empty placeholder |
| Comparison | `table.compare`, `td.compare-to` | One row per field: its sources, then the value it will hold. A value in a source cell is a `.field-suggest-pick` in a `.field-suggest[data-suggest-for]`, so a click takes it |
| State of a row | `.compare-state[data-state="ok\|missing\|auto"]`, `td[data-differs]` | Set, missing, or set by the service; a source that differs from the others is marked; the value already in the field takes `aria-pressed="true"` from the app, Kante only marks clicks |

### Added in Kante 1.73

Everything sits where it should: buttons centred, icons in their colour on every platform, placeholders inside the field. Found in Mitori, under the Material controls.

| Element | QML |
|---|---|
| Icon in one colour | `KanteIcon` (`iconSource`, `color`; a theme name needs a width and a height): used by every Kante component that shows a symbol |
| Track colour | `KanteSliderSkin.trackColor` |

Fixed: `KanteButton`: icon and label sat 2 px too low under the Material controls (Android, AppImage), because the content followed the style's uneven padding. They now stand in the middle. Icons in buttons, chips, tabs, menus and tiles stayed dark on the dark ground on Android and in an AppImage: `Kirigami.Icon` colours a mask only with the Plasma theme. The new `KanteIcon` colours them on every platform. `KanteTextField`: Material floated the placeholder above a focused field, across the frame and cut off at the edge of a bar. It now stays inside the box, and a long one is shortened. This also holds for `KanteDateField`.

### Added in Kante 1.72

A suggestion under a field (Andon: what a learned model guesses for an expense, as Paperless-ngx shows its suggestions). The app only suggests; nothing is filled in until the user clicks a value.

| Element | Web | QML |
|---|---|---|
| Field suggestion | `.field-suggest[data-suggest-for]` right after the field's control in a `.field`: a second line, small and muted as `.field-hint`, wraps. `data-suggest-for` is the id of the field (`input`, `textarea` or `select`). Markup: `<p class="field-suggest" data-suggest-for="cat-1"><span>Vorschlag:</span> <button type="button" class="field-suggest-pick" data-value="c2">Hosting</button>, <button type="button" class="field-suggest-pick" data-value="c5">Software</button></p>`; the word ("Vorschlag:") and the separators come from the app. A line without `data-suggest-for` is the app's own: Kante styles its picks but does not act on them (Andon's `data-set-act`). In a `label.field` the line is a `span` and the buttons make the label invalid HTML (a label holds one control): use `div.field` with `<label for>` | – |
| Suggested value | `button.field-suggest-pick`: a text button, no box, in the link colour with a dotted underline (solid on hover), the focus ring on `:focus-visible`. A click (`shrippen.js`) sets the field to `data-value` (else the button's text) and fires `input` and `change` (bubbling). The picks follow the field on every `input` and `change`, by click or by hand: the one equal to its value is `aria-pressed="true"` (plain text, taken), the others `"false"`; before the first change Kante sets none. A `select` takes the value only if one of its options has it; a missing, disabled (also by its `fieldset`) or read-only field stays as it is | – |

### Fixed in Kante 1.71

A dialog with a wrapping text no longer reports a binding loop while it is built (found in Mitori).

| Change | Web | QML |
|---|---|---|
| Dialog content size | – | `KanteDialog`: `contentHeight` follows the content once the dialog is built (`kanteBuilt`, set after `Component.onCompleted`). The loop showed in Mitori (Kirigami page, Material); a test here waits for the height |

### Fixed in Kante 1.70

A dialog of its content's size measures its content (found in Mitori).

| Change | Web | QML |
|---|---|---|
| Dialog Fit | – | `KanteDialog`: `contentWidth`/`contentHeight` take the content item's own size (an app's layout) and else its item's (`kanteContent`), not Qt's implicit size, which a second child (the colour scope) voids. The scope stays in the content (disabled items, 1.51); a test opens a dialog with a disabled item. Test `qml/tests/tst_kante170.qml` |

### Fixed in Kante 1.69

A chip that is one choice of a set keeps the app's choice (found in Mitori: its grade chips).

| Change | Web | QML |
|---|---|---|
| Chip as a choice | – | `KanteChip.choice` (default false): a tap only emits `clicked`; `checked` stays the app's binding. Without it a checkable chip toggles itself as before (filters). Test `qml/tests/tst_kante169.qml` |

### Fixed in Kante 1.68

A heading that may wrap shows its whole text in Kante too (found in Mitori: the long titles of its comments). Kante draws a heading's text itself, over the hidden original; that text was one line and elided.

| Change | Web | QML |
|---|---|---|
| Wrapping heading | – | `KanteHeading` with `wrapMode` (not a section label): Kante's text takes the heading's width, `wrapMode` and `maximumLineCount`; without `wrapMode` one line and elided as before. Test `qml/tests/tst_kante168.qml` |

### Added in Kante 1.67

An app can offer Leinen as a choice of its own (Mitori's style setting: Breeze, Material, Kante, Leinen, Shinki).

| Element | Web | QML |
|---|---|---|
| Leinen by choice | – | `KanteStyle.preferLight` (default false): `light` is true whatever the platform theme says; `preferDark` wins when both are set. Test in `qml/tests/tst_kante.qml` |

### Fixed in Kante 1.66

A window with a Kante dialog or page scope that the garbage collector takes leaves no errors in the log (found in Mitori). The collector takes the functions of a component before the component and its Timers go: a deferred step that fired in between found no function and wrote `TypeError: Property 'resweep' … is not a function`.

| Change | Web | QML |
|---|---|---|
| Deferred steps after the collector | – | `KanteScope` (`resweep`, `sweepPending`) and `KanteDialog` (`applyAccept`, now a Timer of its own instead of `Qt.callLater`) skip a step whose function is gone. Test `qml/tests/tst_kante165.qml` fails on every `TypeError` warning |

### Fixed in Kante 1.65

A window that holds a Kante dialog goes down without a crash (found in lmix, whose detached pages are windows of their own with a removal question in each). When the garbage collector took such a window (made with `createObject(null)` and no longer held), the app crashed in `QQmlBind::~QQmlBind`: the dialog's Bindings are children of its content item, which Qt deletes inside the popup's destructor, and on their way out they gave the old background back to the half-deleted popup.

| Change | Web | QML |
|---|---|---|
| Dialog goes with its window | – | `KanteDialog` and `KanteDialogSkin` give nothing back when they go (`Component.onDestruction` sets their Bindings to `RestoreNone` before Qt deletes them); a switch of style while they stand gives the platform's background, header and footer back as before. Test `qml/tests/tst_kante165.qml`: windows with a `KanteDialog`, a `QQC2.Dialog` or `Kirigami.Dialog` with `KanteDialogSkin`, a sheet, a popover and an inline message, open or closed, in every style and after a switch, collected by the garbage collector or destroyed. `KanteSheetSkin`, `KantePopupSkin` and `KanteMessageSkin` give back the opacity of the popup's background, which goes later; they were not affected |

### Added in Kante 1.64

From the review of 1.63 and from Mitori's technique map and exam mode: the heat grid keeps the focus where it was, frames level 0 more clearly and fills a width; the bar chart gets a scale that starts above 0.

| Element | Web | QML |
|---|---|---|
| Focus in the heat grid | – | `KanteHeatGrid`: when the focused cell turns into a gap or goes away (new `cells`, `showEmpty: false`), the focus moves to the nearest drawn cell (same row, else same column, else the nearest), not to the first, and the view does not jump to the start; the same holds for the current cell without the focus (`nearestOf(row, column)`). When every cell turns into a gap while one has the focus, Tab goes on and Shift+Tab back (before, both went backwards), and the grid stays a Tab stop only until the focus leaves (no warning "Cannot set activeFocusOnTab to false"). A current cell the app sets onto a gap moves to a drawn one only while the focus is in the grid; without it, the app may set the row now and the column later without the cell being moved in between |
| Level 0 frame | – | Level 0 and the cell without data are framed in `KanteStyle.frameColor` (before `ruleColor`), as the legend keys; measured on the page ground 1.53:1 dark and 1.36:1 Leinen (the rule had 1.44:1 and 1.27:1), on level 0 1.63:1 and 1.28:1 |
| Row label font | – | `rowLabelFont` (default the small mono label font, as before), e.g. `KanteStyle.smallFont`, so long technique names stay readable on a phone; the row labels' width is measured in it |
| Grid that fills its width | – | `fillWidth` (default false): the columns share the width beside the row labels, square cells as large as it allows and `cellSize` at least (narrower: `cellSize`, then the cells scroll if `scrollable`). Without a width set from outside the grid is as wide as its legend, if that is wider; a text wider than the cell widens the column and the cell is no longer square. For a fixed number of columns, e.g. Mitori's forms, 8 a row on a phone and 11 on a tablet: pad the rows with `null` and `showEmpty: false`. `cellSide` is the side the cells take |
| Bar chart floor | – | `KanteBarChart`: `minValue` (default 0) is the floor of the scale: the axis, the grid lines, the bars and the goal line start there (a goal below it is not drawn); with `axis` and no `maxValue` the top is rounded up to a whole step above the floor. A stack loses its bottom part below the floor. `minBarHeight` (pixels, default 0) is the least height of a bar with a value, so a bar on the floor still shows (a value below the floor looks the same); the read-out says the real value. `heightOf(value)`, `barHeight(i)` and `yOf(value)` give the drawn sizes |

How Mitori can use it. The technique map with level 0 in the legend and readable names:

```qml
KanteHeatGrid {
    minValue: 0; maxValue: 4
    showEmpty: false
    columnLabelsVertical: true
    rowLabelWidth: width * 0.4
    rowLabelFont: KanteStyle.smallFont
    legendLevels: [0, 1, 2, 3, 4]           // level 0 with its word, framed like its cells
    legendLabels: ["0 not rated", "1 seen", "2 with help", "3 sure", "4 exam-ready"]
    // …
}
```

The forms of Shinki Toho, a fixed number a row that fills the width:

```qml
KanteHeatGrid {
    readonly property int perRow: wide ? 11 : 8
    width: parent.width
    fillWidth: true                         // cells as large as the width allows
    cellSize: KanteStyle.unit(22)           // at least
    scrollable: false
    showEmpty: false                        // the padding nulls are blank
    minValue: 0; maxValue: 4
    cells: rowsOf(forms, perRow)            // rows of perRow entries, the last padded with null
}
```

The exam mode, the average per round on a scale from 1 to 4:

```qml
KanteBarChart {
    values: rounds.map(r => r.average)      // the real averages, 1 to 4
    minValue: 1
    maxValue: 4
    minBarHeight: KanteStyle.unit(3)        // a round with average 1 still shows
    axis: true
    axisTitle: qsTr("Average")
}
```

### Added in Kante 1.63

A heat grid with labels, built for two apps: Kontra's fretboard quiz (hits per string and fret, a percentage in each cell) and Mitori's technique map (a grid per group, techniques × attacks, each place the best level 0–4 of its techniques, blank where a technique does not answer an attack; 20 and more attacks on a phone).

| Element | Web | QML |
|---|---|---|
| Heat grid with labels | – | `KanteHeatGrid`: `rowLabels` (top to bottom), `columnLabels` ("" leaves one out), `rowTitle` and `columnTitle` (e.g. "Saite", "Bund"); `cells` one list per row, an entry a number, `null` (no data) or `{value, label, tip, accessibleName}`. The value stands in the cell as a number (`showValues`, `formatter` or `unit`; `label` replaces it, `""` leaves the cell blank; screen readers still hear the value, as the word of its level in `legendLabels` or the number), so the colour is never the only sign; the number takes the ink that reads best on its level and, where none reaches 4.5:1, sits on a small plate of the ground. Levels 0 to 4 as `KanteStyle.levelColor(level, 4)`, the scale of `KanteHeatmap`, between `minValue` and `maxValue` (NaN: from the cells); with `minValue: 0`, `maxValue: 4` and whole values each value is its level; all values alike on the scale are level 0, and the legend then shows that one level. Level 0 (the sunken ground) has a fine rule frame, so it stays apart from the page ground and from a gap. No data is the ground with a rule frame and `emptyText` ("–"); `showEmpty: false` leaves a blank gap instead that takes no focus, no tap and no screen reader's attention, and the keys skip it; a grid of gaps only is no Tab stop, and a current cell the app sets onto a gap moves onto a drawn one before it takes the focus. `legend` below the grid, a `KanteLegend` that wraps when narrow: a key per level of `legendLevels` (default `[0, 1, 2, 3, 4]`, e.g. `[1, 2, 3, 4]` without level 0) with its value or `legendLabels[level]` (by level, so `legendLabels[0]` names level 0), `legendTitle` before them, `noDataText` after them when a cell has no data, with a framed key like the framed cell, or with `showEmpty: false` a blank key like the gap (`legendModel` holds the entries). A tooltip per cell on hover and on focus (`tip`, default "<row>, <column>: <text>"), the same text as the cell's accessible name unless `accessibleName` says otherwise. Row and column come from `rowNames` / `columnNames` (e.g. "Bund 1" where the label is ""), else from the labels; with neither the part is left out, never replaced by an index. `interactive` (default true): one Tab stop, arrows move, Home / End to the row's ends, Ctrl+Home / End to the first and last cell, Enter / Space or a click fire `activated(row, column)`; `currentRow`, `currentColumn`; right to left Left goes on. When the cells change, the current cell moves onto a cell that is there, so the focus stays on a cell. The focus ring is two lines, the focus colour outside the cell and the fill's ink (ground or strong text) inside its edge, so it stands out 3:1 on every level, also on level 4, which is filled with the focus colour. `KanteHeatmap` stays the unlabelled grid of days. The web has no labelled heat grid yet (`.heat`, `.heat-legend`) |
| Wide heat grids | – | `KanteHeatGrid` on a narrow screen: `scrollable` (default true) lets the cells scroll sideways when the grid is narrower than they are, the row labels stay at the start side, a horizontal scroll bar shows (`scrolling` says when); the focused cell is scrolled into view, its ring included, and right to left the view starts at the first column on the right. `rowLabelWidth` caps the row labels (0: as wide as the longest; bind it to e.g. `width * 0.4` on a phone); longer names elide, the full name shows as a tooltip. `columnLabelsVertical` turns the column labels upright, reading upwards from one line above the cells, so long names allow narrow columns; they are as long as the longest name and never cut, unless `columnLabelMaxLength` caps them (then they elide, the full name as a tooltip). `columnTips` gives a column label a tooltip of its own (e.g. the Japanese name). `cellSize` is the smallest side of a cell (larger on a tablet) |
| Blank legend key | – | `KanteLegend`: an item with `frame: false` draws its key without the frame, a blank key for a blank place (the gaps of a `KanteHeatGrid` with `showEmpty: false`); items without it keep their frame |

How Mitori's technique map can use it, a grid per group:

```qml
KanteHeatGrid {
    Layout.fillWidth: true
    minValue: 0; maxValue: 4                // whole values are the levels
    showEmpty: false                        // null: no such combination, a blank gap
    columnLabelsVertical: true
    rowLabelWidth: width * 0.4
    cellSize: wide ? KanteStyle.unit(34) : KanteStyle.unit(26)
    rowLabels: grid.rows.map(r => r.title)
    columnLabels: grid.columns.map(c => c.extra ? c.title + " · " + c.extra : c.title)
    columnTips: grid.columns.map(c => c.jp || "")
    cells: grid.rows.map(r => r.cells.map(c => c.ids
        ? { value: level(c), label: level(c) > 0 ? String(level(c)) : "", tip: tipOf(r, c) }
        : null))
    legendLevels: [1, 2, 3, 4]
    legendLabels: ["", "1 seen", "2 practised", "3 sure", "4 ready"]
    noDataText: "no such combination"
    onActivated: (row, column) => openSheet(grid.rows[row].cells[column])
}
```

### Fixed in Kante 1.61.1

Taps through a sheet (found in Mitori): a `KanteListRow` under a modal popup also took the taps meant for the popup, when what the popup's tap landed on only watches the press (a `TapHandler`, as in `KanteLevelPicker`). In Mitori a rating in the technique sheet opened the row underneath as well.

| Change | Web | QML |
|---|---|---|
| Rows under popups | – | `KanteListRow` takes no tap that lands on a popup drawn above it (a sheet, a dialog, a drawer); a row inside a popup yields only to popups drawn above its own (higher `z`, or the same `z` and opened later). Other items in the overlay (Kirigami's passive notifications, an app's toast) do not count. `underPopup(scenePoint)` |

### Fixed in Kante 1.62.1

| Change | Web | QML |
|---|---|---|
| Calendar heatmap edges | – | `KanteCalendarHeatmap` mirrors at the width it gets, so right to left the grid sits at the right edge also when a layout makes it wider than its implicit width; a single week names the month of its last drawn day (Monday 30 November: November, not December) |

### Added in Kante 1.62

| Element | Web | QML |
|---|---|---|
| Calendar heatmap | – | `KanteCalendarHeatmap`: days on a calendar grid, a column per week (`weeks`, newest on the right, ending with `endDate`), a row per weekday from `firstDayOfWeek` (the locale's). Labelled axes: weekday names on every second row, the month's short name above the week it begins in (the first column names the month of its last day when the next name is three weeks away or more). `levels` {"YYYY-MM-DD": 0..4} coloured as `KanteHeatmap` (`KanteStyle.levelColor`), `tips` {"YYYY-MM-DD": text} shown after the date as the tooltip on hover, or for three seconds after a tap (touch); screen readers hear the date in full (`Locale.LongFormat`). Mirrored with `LayoutMirroring` (newest week on the left). Pair it with a `KanteLegend` for the levels. Mitori's practice days |

### Added in Kante 1.61

| Element | Web | QML |
|---|---|---|
| Level colour | – | `KanteStyle.levelColor(level, count, base)`: the colour of a level 0..`count` (4) on a scale, as `KanteHeatmap` draws it (which now uses it): 0 (or no number) the sunken ground, then `base` (the focus colour unless given) in steps of 0.88 / `count` opacity, full at `count`. For shares by level, such as how many techniques of a grade sit at each rating in Mitori |
| Legend | – | `KanteLegend`: a key and a word per item (`model` [{color, text, value}]), wrapping onto more lines when narrow (a long word under its key), the lines balanced so the last does not hold one item alone; the key `swatchSize`, square in the Kante style and round elsewhere like `markerRadius`; screen readers hear "value text". Every chart without axes needs one |
| Part tooltips | – | `KanteProgressBar.parts`: a part's `text` ("5 sure") shows as its tooltip on hover and names it for screen readers |

### Added in Kante 1.60

| Element | Web | QML |
|---|---|---|
| Level dots | – | `KanteLevelDots`: a level as a row of dots, `value` of `count` (4) filled with the accent, the rest sunken and framed, such as how well a technique sits in Mitori's programme list. Small enough for a list row; the number of filled dots says it, not the colour alone. `names` gives screen readers the word per level (`names[0]` for none), else "3 / 4"; `dotSize` (8 px), square in the Kante styles, round in System |
| Level picker | – | `KanteLevelPicker`: pick a level 1..`count` as a row of equal buttons, the number large and the word from `names` small under it, the chosen one filled with the accent (Mitori: "Wie sitzt die Technik?" 1 seen … 4 ready for the exam). Unlike `KanteSegmented` a tap on the chosen level sends `picked(level)` again (rating the same today is a new rating); presentational, the app sets `value`. Left / Right move the focus ring, Space or Enter pick; radio buttons "3 sure" for screen readers. Fills the width it gets, implicitly wide enough for its longest word; narrower, the words set tight (no letter spacing, `tight`), and only narrower still they elide inside their buttons |

### Added in Kante 1.59

| Element | Web | QML |
|---|---|---|
| Launch tile | – | `KanteOptionTile` with `checkable: false` opens something instead of being chosen (Mitori's start menu): no chosen state, screen readers hear a button with name and hint (a radio button as before when checkable). `glyph`: a character in place of the icon, such as a kanji (技 for the programme), in the Japanese family and the icon's colour and size |
| Transport for video | – | `KanteTransportBar` for a video player (Mitori): `metronomeVisible` and `countInVisible` false hide those toggles and their keys M and C; `speedSteps` (e.g. `[0.25, 0.5, 0.75, 1]`) shows fixed tempi as a segmented row in place of the spin box, + and − move to the next step, `speedLabel(step)` gives "25 %"; `frameStep` adds single-frame buttons back and on beside play/pause (a hollow triangle and a bar, unlike the solid rewind mark; keys , and .) that send `frameStepRequested(-1 | 1)`, names in `frameBackText` and `frameOnText`. + and − also move to the right step from a tempo between steps, and the segments keep showing the app's tempo after a click. Without these properties the bar is as before |
| Transport right to left | – | Every `KanteTransportBar` keeps its order right to left (`LayoutMirroring`): rewind left, play, frame on right, tempi from slow to fast, as it runs along time like a timeline. Before, the order mirrored but the marks did not |

### Added in Kante 1.58

| Element | Web | QML |
|---|---|---|
| Footer start | – | `KanteDialog.footerStart`: the app's own buttons (`KanteButton`, usually Quiet) at the start of the footer, before the standard buttons and apart from them, such as lmix's "Shortcuts…" beside Close in its keys overview. In every style (Kante, Kante Light, System) and after a switch at run time; the footer makes room for them. Right to left (`LayoutMirroring`, as Kirigami's window sets it for an RTL language) they stand at the right and the standard buttons on the left. They are no standard buttons: their own `onClicked`, no accept, reject or role (before, an app had to rename a standard button such as Help, which also sends `helpRequested`). The footer grows to their height and shows without a standard button too; a button taken out of `footerStart` leaves the footer |

### Added in Kante 1.57

| Element | Web | QML |
|---|---|---|
| Menu item end | – | `KanteMenuItem.trailing`: items at the row's end, in a row after the value and before the shortcut, such as ◀ ▶ of a direction (`KanteToolButton`s with `focusPolicy: Qt.NoFocus`) or the lengths as `KanteSegmented` (lmix's effect menu, which had its own rows for them). They take their own clicks; a click beside them triggers the item, and the menu grows to fit them. Their keyboard (Left / Right on the highlighted row) and their height stay the app's; draw text in `ink` to follow the highlight. Without trailing items the row is as before |

### Added in Kante 1.56

| Element | Web | QML |
|---|---|---|
| Line weights | `--line-border` 1px, `--line-mark` 2px, `--line-edge` 3px, `--line-hatch` 6px (1.87) | `KanteStyle.borderWidth` 1 (borders, grid lines), `lineWidth` 2 (lines that mark: today, the picked day, the now line, an underline), `edgeWidth` 3 (the colour edge of an entry: a calendar's or project's colour on its left side) with `edgeRadius` (0 in the Kante style, 1 elsewhere). In every style; `hatchStep` 6 (1.87, the stripe and the gap of a hatched fill, see `KanteHatch`) |
| Markers, meters, swatches | – | `markerSize` (a quarter grid unit, at least 4 px) with `markerRadius` (square in the Kante style, round elsewhere) for day dots and legend keys; `meterHeight` (a fifth of a grid unit, at least 3 px) with `meterRadius` for a thin meter such as a day's load; `swatchSize` (0.7 grid units) for a colour key in a legend or menu; `dashPattern` [6, 4] for an edge that runs past its room |
| Tint levels | `--level-wash` 6%, `--level-fill` 12%, `--level-strong` 22%, `--level-edge` 40% (for `color-mix()`) | `washLevel` 0.06 (a tray, a quiet area), `fillLevel` 0.12 (free time, a draft), `strongFillLevel` 0.22 (a planned block), `edgeLevel` 0.4 (the border of such an area), for `KanteStyle.tint(colour, level)` on a colour that is data (a project's, a calendar's) or a tone role |
| Opacities | `--level-done` .6, `--level-dim` .5 | `doneOpacity` 0.6 (something done, such as a completed task) and `dimOpacity` 0.5 (out of range or minor: a day of another month, half-hour lines) |
| Calendar sizes | – | `minuteHeight` (an hour is 1.5 grid units) for an hour grid, `calendarEntryHeight` (1.1 grid units) for an entry line in a month cell |
| Fixed | – | A combo box with `KanteFieldSkin` in a style that sizes it from its own background (`org.kde.desktop`) cut its value short ("Erledigu…" in Kurrent's heatmap): the skin draws the value 8 px in and clear of the arrow. In the Kante style the box is now as wide as its widest entry plus that room, at least `KanteStyle.comboMinimumWidth` (120 px at a grid unit of 18), and follows a font change; System keeps the style's width. The skin sets `implicitWidth`, so a fixed width goes into `width` or `Layout.preferredWidth` |

From Kurrent's Agenda (day, week and month views), which drew its hour grid, boards and month cells with sizes and tints of its own; now they are Kante's, so other apps with a timeline or a board use the same. The weights, the dash, the levels and the opacities are tokens (`tokens/palette.json` `shape.lines`, `shape.dash`, `levels`; `variables.css`), checked against each other by `check-tokens.py`. Gallery: section 1.56.

### Added in Kante 1.55

| Element | Web | QML |
|---|---|---|
| Dialog sizes | – | `KanteDialog.size`: `Fit` (default, the content's width as before), `Small`, `Medium` and `Large` (24, 36 and 48 grid units wide, at most 90 % of the window, also in height; content taller than that scrolls in the app's own `ScrollView`, the dialog does not clip it). From lmix's dialog review: one of three widths instead of a width per dialog |
| Destructive question | – | `KanteDialog.destructive`: the bar on top and the accept button (Ok, or Yes of a yes/no question) in the negative colour, for a yes that removes or resets something; the button names what goes (`acceptText: "Remove bus"`), Cancel comes before it (GNOME order). `kanteBarColor` follows unless the app sets it. Kante style only: in System and Kante Light the dialog stays the platform's, with its own button order |
| Destructive button | – | `KanteButton.destructive`: a `Normal` or `Quiet` button with its text in the negative colour, in the Kante style only (System and Kante Light keep the platform's button: Plasma's styles take no label colour), for a removal that should not outweigh the actions beside it, such as lmix's "Remove bus" at the foot of a popover; `Destructive` stays the filled red button of a question. Filled buttons keep their ink |
| Fixed | – | `KanteDialog.acceptText` holds when the button box sets its standard texts again (a language change, also the one at start once the app's translations are in): in German the button read „OK“ |

### Added in Kante 1.54

| Element | Web | QML |
|---|---|---|
| Day dots in the month grid | – | `KanteCalendarGrid.dots`: day number → list of tones (`muted`, `accent`, `negative`, `warning`, `positive`, `focus`), up to three square dots in the cell's top right. Kurrent's Agenda marks appointments, tasks and overdue tasks per day; without it the Kante style fell back to the plain grid |
| Range in the month grid | – | `KanteCalendarGrid.rangeFrom` / `rangeTo` (day numbers, 0 = none) tint a stretch of days with `tint1Color`, such as the days a view shows |
| Page bar density | – | `KantePageBar.density`: `Normal` (heightMedium), `Compact` (three quarters of heightSmall, at least as high as the leading and trailing items, labels 85 %) and `Band`, a strip of unit(8) with one segment per page in place of the labels (current page in the focus colour, a busy page in its kind's colour, both full height; the others half as high in the muted text colour, at least 3:1 on the ground; in Kante Light the full segments take the platform's colours, on Breeze the focus colour reaches 2.8:1 and a warning 2.2:1, so there they stand out mainly by their height; the tooltip shows the label, then the page's own tooltip, and the label stays the accessible name). Band hides the leading and trailing items, and its segments tell the busy kinds apart by colour only (the screen reader hears the kind; the current page shows no busy state): for a page whose errors must be seen, keep Normal or Compact. Its target is the strip itself, 8 px high, below the 24 px of WCAG 2.5.8; room for more would be taken from the page next to it, so where the pages must be easy to hit, keep Normal or Compact as well. For lmix, whose operators want the room for the inputs |

### Added in Kante 1.53

| Element | Web | QML |
|---|---|---|
| List row takes a tap on every row | – | `KanteListRow` in a `ListView` (or another Flickable that grabs the press) emitted `clicked` only on its first row: on release Qt 6.11 hands the point over in another item's coordinates, so the row thought the press had left it. The row now judges the tap in scene coordinates. lmix's cue lists in the Show side bar could not be chosen by click |
| Scope leaves no call behind | – | `KanteScope` deferred its sweep of new children with `Qt.callLater`. A delegate torn down right after its content grew (a page or dialog going away) left the call behind, and it ran in the gone context: "Property 'alive' … is not a function". Both deferred sweeps now run on timers of the scope's own, which go with it |

### Added in Kante 1.52

| Element | Web | QML |
|---|---|---|
| Workbench desk stays in view | `.bench-desk` is sticky beside the list (`top: 1rem`); a desk taller than the window scrolls itself. Andon's VAT bench with 77 open lines: a click on a line far down showed its desk at the top of the page, out of view. Below 60rem (desk under the list) it scrolls with the page as before | – |

### Added in Kante 1.51

From Kontra's QA of 28.10.2026: P7 (200 %, deuteranopia, keyboard and screen reader), P4 (teacher at a beamer, Kante Light), P1 (beginner, light Breeze system theme). The fixes sit in Kante, so the apps need nothing of their own.

| Element | Web | QML |
|---|---|---|
| Disabled items under a scope | – | `KanteScope` themes disabled items too. Kirigami gives a disabled item a colour table of its own in the platform's colours, whatever its parents set: in Kante (dark) on a light system a Kirigami drawer showed white separators, a disabled entry at 1.7:1. In Kante each disabled item below `target` gets the roles (text in `disabledTextColor`), also items made later or disabled later; Kante Light and System keep the platform's disabled colours, also after Kante was on. A disabled item with colours of its own (`Kirigami.Theme.textColor: "red"`) keeps them: a colour that is neither the platform's for a disabled item nor Kante's counts as the app's, and the scope leaves that item alone. In a popup that is not open yet the scope waits for its window before it judges. The scope watches the subtree only once Kante is on (about 0.1 s more for the 8600 items of the gallery when Kante is switched on) |
| Popup ground | – | `KanteScope.popup`: a popup or drawer whose `background` lies beside its content; the scope themes both. `KanteScope { target: drawer.contentItem; popup: drawer }`: a GlobalDrawer was white below its entries, "close sidebar" at 1.4:1 |
| Focus trap | – | `KanteFocusTrap` for a sheet that lives in the page (not a window dialog): `area`, `first` (default: the area's first stop), `returnTo`, `behind` (items), `behindMode` Behind.Disable (no focus, no click) or Behind.Hide (screen readers skip them too), `active` (default: while `area` is visible), `trapped`. While trapped the focus moves to `first`, Tab past the area's last stop goes to its first stop and Shift+Tab back (KeyNavigation, so nothing outside is touched; a stop before `first` stays reachable), `behind` is disabled or hidden; afterwards their own bindings and the ends' KeyNavigation come back, and the focus goes to `returnTo` when it was in the area or got lost |
| Callout with a title only | – | `KanteCallout` draws no empty line under a title without `text` (it was about 40 px too tall) |
| String colours on a light ground | – | The "kante" string preset comes from the palette (`string0`..`string5` in `tokens/palette.json`, `KanteStyle.kanteStrings`) in Kante and Kante Light. Light (Leinen and Kante Light): raspberry, blue, ochre, strong text, muted, cyan, at least 4.5:1 on the light grounds (the fret digits are drawn in them); the four bass strings stay apart under deuteranopia (purple and cyan looked alike). Kante Light moves a colour that reads below 4.5:1 on an unusual platform ground (hue kept). Dark Kante keeps its colours; Kante Light on a dark system now takes the dark palette's (purple, cyan, yellow …) instead of the platform roles; System keeps its platform roles. `KanteTabStaff` draws its string lines in full colour on a light ground (at 0.7 they missed 3:1) |
| Histogram bars for screen readers | – | `KanteTimingHistogram`: each bar is an accessible item named with its range and count, "−20 to −10 ms: 3 notes" (`binText`, "%1 to %2 %3: %4", with `countText`; an app translates it once). Before, screen readers heard only "early" and "late" |
| List row with a control | – | `KanteListRow` with a focusable `trailing` control (a `KanteInfoTip` "?"): Tab reaches the row, then the control; Shift+Tab from the row's first control goes to its row (from a later one to the control before it); leaving the row the control gives up the row's focus. Before, once the "?" had the focus, Tab into the row went straight to it, and Shift+Tab passed over the row |

### Added in Kante 1.50

Rehearsal marks for Kontra (round 16, finding J10: generated songs had no part names). The part names of a song (Intro, Strophe, Refrain, Bridge, Outro, or letters A, B …) stand in a framed box over the first bar of each part, in tab, notation and the lanes. Not colour alone: frame and word carry it; nothing moves, so reduced motion has nothing to stop. No web twin: the practice components are QML only.

| Element | Web | QML |
|---|---|---|
| Rehearsal mark | – | `KanteRehearsalMark`: `text`, `pixelSize` (default the platform font), `maximumWidth` (a longer name is cut short with "…", `truncated`; without room for one letter and "…" the mark draws nothing, `fits`), `groundColor` (fill, default `backgroundColor`). Frame and name in the strong text colour, the name bold (uppercase Rajdhani in Kante); Kante and Kante Light cut the top-right corner (`cutSmall`), System stays square. Screen readers hear "Part Refrain · B" (`KanteStyle.partText`, "Part %1", an app translates it once) |
| Part names | – | `KanteStyle.rehearsalText(names)`: a name or a list of names as one label; blanks and repeats left out, the rest joined with " · " (`["Refrain", "B"]` → "Refrain · B") |
| Sections in tab and notation | – | `KanteTabStaff`, `KanteBassStaff`: a bar's `section` (a name or a list, joined as above) puts a rehearsal mark over that bar, in a row of its own on top of each line; the mark is cut short before the next mark on the line or the line's end. Without any `section` the layout is the old one. The screen-reader description names the part of the current bar (the last mark at or before it): "Bar 3 of 4, Part Refrain · B" |
| Sections in the lanes | – | `KanteTabLane`: the same `section` per bar; the marks get a row above the bar numbers and move with the bar, cut short before the next mark; shown only while whole in the plot. `KanteKeyLane`: the mark sits above the bar line, right of the bar number. Both name the part being played first in their description; it is looked up only when the bar changes, not per frame |

### Added in Kante 1.49

From Kontra's QA night (27.10.2026): a keyboard-only player at 200 %, deuteranopia.

| Element | Web | QML |
|---|---|---|
| Return presses buttons | – | `KanteButton`, `KanteToolButton` (and `KantePlasmaButton`): Return and Enter press a focused button like Space (Qt Quick Controls take only Space); a disabled one lets the key through. `KanteStyle.pressByKey(button, event)` for own buttons |
| Focus in view | – | `KanteFocusFollow { flickable: … }`: when the keyboard focus moves to an item in the flickable's content, the view scrolls the least it can to show it plus `margin` (default 16 px); taller items show their top. A press in the flickable (a button, a row, a tile) never moves it |
| Skipped step | – | `KanteSteps.skipped`: indexes of passed steps the user left out; a muted 4 px bar and a dash in a hollow square instead of the check, "skipped" for screen readers (`stateNames.skipped`) |
| Axis title | – | `KanteBarChart.axisTitle`, written upwards left of the axis labels; `KanteTimingHistogram.axisTitle` (default "Notes") |
| Wrong note | – | `KanteTabLane`, `KanteKeyLane`: a wrong note's head (marks Full) is framed in the strong text colour, so it differs from a string's colour by shape, not only by red |

### Added in Kante 1.48

The workbench (Andon's VAT check: open bank lines become finished expenses). A list to scan beside a desk for one entry; the entry being worked on is a selected row, so it is cyan.

| Element | Web | QML |
|---|---|---|
| Workbench | `.bench` > `.bench-list` + `.bench-desk`: the list in a column of 16 to 22rem, the desk beside it; below 60rem the desk goes under the list | – |
| List entry | `.bench-list` > `a.bench-entry` or `button.bench-entry`: `b` (name), amount, `small` (line), `small` (count), `.progress-segs` (how complete) in two lines and a bar; the current one `aria-current="true"`: cyan tint and bar, as `.list-row[aria-selected]`. An `.h-label` above, a `.legend` below | – |
| Desk | `.bench-desk` > `.bench-top` (`h3` and `p` left, `b` amount right), then `.bench-cols` > `.bench-col` (two columns, one when the desk is narrower than 38rem) and `.bench-pair` (two fields side by side, one when its column is narrower than 20rem); desk and columns are size containers | – |
| Field origin | `.field-label` > `.field-origin`: where a value came from ("last expense", "receipt"), lower case after a dot | – |
| Facts | `dl.kv`: term beside value, terms as small mono labels | – |
| Pick | `.picks` > `label.check.pick`: a radio (`.check-dia`) or check box (`.check-box`) per card, `.pick-thumb` (an `img`; empty, it draws the lines of a page), `.pick-text` (`b`, `small`), then a `.pill` or `.num`. Checked: cyan tint and bar. `.is-other`: a weaker candidate, its preview faded and its title in the secondary text colour | – |
| Sum bar | `.sumbar` > `.progress-bar` with one `i` per part (`--p` share, `--c` colour from the data palette) and `i.rest` (hatched), `.sumbar-line` (sum left, rest right; `data-state="ok"` or `"bad"` on the rest) and a `.legend` (`i.rest` hatched there too) | – |

### Added in Kante 1.47

Waiting feedback (Andon: every page change, form and fragment load). The page load bar, the pending light and a busy region show only after 150 ms, so a fast answer stays calm; that delay is in the CSS, the app only sets the states. `.loading`, `.btn-status` and `.step-time` show at once: put them in only where a wait is certain (a placeholder before a fragment, a line after 8 s).

| Element | Web | QML |
|---|---|---|
| Page load | `<div class="page-load" aria-hidden="true">` once per page; `.is-on` while a page change loads: marching stripes in a 3 px bar on top | – |
| Pending link | `.is-pending` on the clicked link, tab or card: a running light around it | – |
| Busy region | `aria-busy="true"` on a region (not `html`, `body`, a `dialog`, `.dialog`, `[role="dialog"]` or a button): its children dim to 40 %, except `.runner`, `.loading`, `.loader`, `.progress-bar`, `.btn-row` and `.btn-status` (direct children only: a busy form keeps its button and status line readable when they sit directly in it); the fade runs only without reduced motion | – |
| Loading word | `.loading` > `.loader` + text: squares and "Lädt …" in one line | – |
| Button status | `.btn-status` under a `.btn-row`: a reserved line for "Dauert länger …" or an error (`data-kind="error"`), so the row does not jump | – |
| Step time | `.steps > li > .step-time`: elapsed time of a live step | – |

### Added in Kante 1.46

Choosing a period by its state (Andon's VAT check: each quarter with its deadline and what it comes to). `button.status[aria-pressed]` marks an entry in cyan; a period is the chosen value of a control, so it is yellow.

| Element | Web | QML |
|---|---|---|
| Status as a choice | `a.status` (a link, like `button.status`); the chosen one `aria-current="page"`: tinted and a 4 px `--yellow` bar at the bottom (ochre on Kante Light, 5:1; the name keeps its colour: yellow text fails there), the focus ring stays on top of it; `aria-current="false"` is not chosen, the state's bar stays on top | – |
| Statuses in a row | `.status-row` > `.status` (or `a.status`): equal columns of at least 9rem, wrapping when narrow | – |

Fixed: a busy outlined button (`.btn-outline.is-busy`, also ghost and data) showed its stripes in one 28 px tile at the top right, moving and jumping back: the outline's cut is an unrepeated background image. Busy, the stripes now repeat over the whole button and march through it.

### Changed in Kante 1.45

qmllint (property-override): `KanteAudioMeter` declared `scale` as a bool and so hid Item's own `scale`, the size factor. Anything reading or animating the meter's `scale` got the bool instead.

| Element | Web | QML |
|---|---|---|
| Audio meter | – | `KanteAudioMeter.showScale` switches the labels; `scale` is Item's size factor again. Removed: the bool `scale`; a project that set it sets `showScale`. Old code: a literal `scale: true` or `scale: false` no longer loads ("Invalid property assignment: number expected": the file that holds it does not load); a binding such as `scale: showLabels` loads and goes wrong silently, as the size factor 1 (no labels) or 0 (the meter shrinks to nothing). Search for `scale:` on every `KanteAudioMeter` |

### Changed in Kante 1.44

Kontra's aim against the beat (DIDAKTIK I5): the summary said whether a run held laid-back (+10 to +30 ms), but the histogram did not show the band, so the player could not see how far the notes sat from it.

| Element | Web | QML |
|---|---|---|
| Bar chart | – | `KanteBarChart`: `ranges` [{from, to, label}] shade spans behind the bars, in columns like `markers`: a tint (`tint1Color`), dashed edges and the label in a box above the bars, one row below the marker labels; clipped to the chart. Not colour alone: edges and label carry it |
| Timing histogram | – | `KanteTimingHistogram`: `bandMinMs`, `bandMaxMs` (NaN: none) and `bandText` draw a target band, labelled "Target +10…+30 ms"; `rangeList()`; screen readers hear the band after the mean |

### Added in Kante 1.43

From lmix (QA of its Mix page, 25.10.2026): the page needs a size the operator drags (monitors over inputs, the audio column), menus with sections, icons, shortcuts and values instead of 18 flat entries, a "View" popover with segments and switches, colour tags as swatches in a menu row, a source chooser that shows every kind at once, and an undo in place of a confirmation. Catalogue with shots in Kante and Kante Light: [`proposals/2026-10-lmix/`](proposals/2026-10-lmix/).

| Element | Web | QML |
|---|---|---|
| Split handle | – | `KanteSplitHandle`: the grip between two panes. `orientation` (Qt.Vertical: a bar dragged up and down, sets a height; Qt.Horizontal: sets a width), `value` (px, the app binds and stores it), `from`, `to`, `defaultValue` (double click or Delete resets; NaN: none), `inverted` (a pane on the right or below grows against the drag), `step`; `moved(value)` within the limits. Three short lines on a 1 px rule, focus colour on hover, drag and keyboard focus; arrows, Page Up / Down, Home / End. A slider for screen readers (`accessibleName`) |
| Keycap | – | `KanteKeycap`: a key or shortcut as a cap (mono, sunken ground, frame with a 2 px bottom edge). `text` as given (the platform's native text) |
| Menu item | – | `KanteMenuItem`: a `QQC2.MenuItem` with icon (`icon.name`/`icon.source`, text colour), `valueText` (the current value of what it opens, mono, muted; also its accessible description), `shortcutText` (default: the action's shortcut) as a `KanteKeycap` in Kante and Kante Light, plain text in System, `destructive` (negative text colour), `iconRoom` (keeps the icon's room, texts line up). Indicator, arrow, highlight and background stay the platform's |
| Menu section | – | `KanteMenuSection`: a heading inside a `QQC2.Menu` (`text`, `rule` for the thin line above; off for the first). Keyboard and mouse pass over it; a heading for screen readers |
| Popover | – | `KantePopover`: a card at a button for a few settings that apply at once (no title bar, no buttons). `openAt(item)` opens it below the item, above when there is no room below, inside the window; `title`; content as children (a column). Esc or a click outside closes it. Uses `KantePopupSkin` |
| Swatch picker | – | `KanteSwatchPicker`: a row of `KanteSwatch`es to choose a colour. `colors`, `names` (screen readers, tooltips), `currentIndex` (-1 none), `noneText` (a struck-through "none" first), `size`; `picked(index)`. One tab stop, Left / Right, Space / Enter; radio buttons for screen readers |
| Table header | – | `KanteTableHeader`: column titles in label style over rows, with a rule. `columns` [{title, width (px, 0 = share the rest), align}], `spacing`; rows line up with `columnX(i)` and `columnWidth(i)`. Column headers for screen readers. Sorting (1.86): `sortable` (also per column: `sortable: false`) makes the titles buttons with hover, Tab focus and Enter/Space; `sortColumn` (-1 none) and `sortOrder` (`Qt.AscendingOrder`/`Qt.DescendingOrder`) show an arrow; a click or key sends `sortRequested(column)`, the app sets the order (usually ascending, descending, none) and writes both back. `ascendingText`, `descendingText` name the direction for screen readers |
| Option tile | – | `KanteOptionTile`: one of several kinds as a tile (`icon`, `text`, `hint`), checkable and `autoExclusive`. Chosen: selection tint with a 2 px focus-colour frame; hover tint 1; keyboard focus ring; cut corner in Kante and Kante Light. Radio button with name and hint for screen readers |
| Toast action | `.toast` action (1.11) | `KanteToast.actionText` ("Undo") puts a button at the right; a click emits `actionTriggered()` and hides the toast. `actionShortcut` shows a `KanteKeycap` beside it (the app handles the key) |
| Dialog accept button | – | `KanteDialog.acceptText` names the accept button after what it does ("Add input" instead of OK), `acceptEnabled` locks it while the form is incomplete; both hold for the footer of every style, also after a switch at run time. `acceptButton()` returns the button shown now |
| Dialog reject button | – | `KanteDialog.rejectText` (1.79) names the reject button (Cancel, No, Close, Abort) after what it does ("Keep going"), as `acceptText` does for the accept button; every style, also after a switch at run time and a language change. `rejectButton()` returns the button shown now |

### Changed in Kante 1.43

`KanteSheetSkin` and `KanteMessageSkin` replaced `background` in Kante as the popup skin did before 1.42, so a sheet or an inline message lost its platform background after leaving Kante (hidden, unsized). Both now keep the platform background (opacity 0 while Kante is on) and draw their card (`kanteBackground`, the same property) behind the content.

| Element | Web | QML |
|---|---|---|
| Sheet and message skin | – | `KanteSheetSkin`, `KanteMessageSkin`: `popup.background` / `message.background` stay the platform's; in Kante the card is a child of the popup item / the message at z -0.5. A sheet without a background gets the card too |
| Toast | – | `KanteToast` stays while the pointer is over it or its action has keyboard focus, and then gets its full `life` again (every toast, with or without an action) |

### Changed in Kante 1.42

lmix in Kante Light (QA 25.10.): the File menu opened see-through, its items straight over the video. Kante Light starts from Kante for a moment (the saved style loads after the default); leaving Kante put the platform's menu background back, but Qt had hidden and unsized it when the Kante card replaced it.

| Element | Web | QML |
|---|---|---|
| Popup skin | – | `KantePopupSkin` no longer replaces `background`: in Kante it draws its card (`kanteCard`) behind the content and hides the platform background (opacity 0, at least as wide as the widest item); leaving Kante shows the platform background again, sized as before. A menu or combo list keeps the platform's size in every style. A popup without a background gets the card behind its content. Removed: the property `kanteBackground`; a project that read it or the card through `popup.background` uses `kanteCard` |

### Changed in Kante 1.40

Kontra logged `TypeError: Value is undefined` at `KanteTabStaff.qml:220` when it hid the staff by passing no notes while the position stood behind a note.

| Element | Web | QML |
|---|---|---|
| Tab staff, bass staff | – | `KanteTabStaff`, `KanteBassStaff`: the accessible description reads the current note only when it exists; emptied `notes` no longer log an error before `currentIndex` follows |

### Changed in Kante 1.39

Kontra's setup at half a laptop screen (700 px, QA 14.10.): five steps did not fit, the last label was cut ("LET'S").

| Element | Web | QML |
|---|---|---|
| Steps | – | `KanteSteps`: narrower than its labels need (a width set by a layout), only the current step keeps its label, the others show their sign alone (`compact`; `fullWidth`, measured from the labels themselves, so it follows a font change, also when the steps are created asynchronously, as in a `Loader`; `count`); screen readers still hear every step with its name. Its own size (`implicitWidth`) is always `fullWidth`, whatever it shows, so it is compact only under a width set from outside and gets its labels back when that width grows (a Row sizing itself could stay compact after a longer model or a layout that shrank it). `KanteSteps` is an `Item` with the steps in a `Row` now; `spacing` stays |

### Changed in Kante 1.38

The transport's toggles in Kontra (owner, 14.10.): metronome and count-in, both on by default, were filled accent buttons beside the play button, three buttons of the same weight. The lamp before the word already told the state.

| Element | Web | QML |
|---|---|---|
| Transport toggles | – | `KanteTransportBar`: loop, metronome and count-in show their state by the lamp alone (filled square on, hollow off), never as a filled button; screen readers get them as check boxes (`Accessible.checked`). They stay checkable and checked with the app's state, so Qt reports it when a screen reader starts after the app |
| Tool button without fill | – | `KanteToolButton.fillChecked` (default true): false keeps a checked button unfilled in Kante, for a toggle that shows its state itself; `filled` (read only) is `checked && fillChecked`. The platform style in System draws checked as it does |

### Changed in Kante 1.37

A ghost note in tab (Kontra, round 11, finding F8): the fret in parentheses and a sign "( )" above it read as "(0(0(0" in sixteenths. Printed tab writes only the parentheses.

| Element | Web | QML |
|---|---|---|
| Ghost note | – | `KanteTabLane`, `KanteTabStaff`: a ghost note shows its fret in parentheses and no other sign; a `techniqueResult` frames the parenthesized fret (head on the lane) with the result's shape. `KanteTechniqueMark.signVisible` (default true): false draws only the result's frame and stroke, and only with a result |

### Added in Kante 1.36

KanteKpi for screen readers (Kontra's start page, persona P7): Orca read the figure and its label as two loose texts ("7 MIN", "PRACTISED").

| Element | Web | QML |
|---|---|---|
| KPI name | – | `KanteKpi`: `Accessible.name` is "label: value" (only the value without a label), `Accessible.description` the change (`delta`); the texts inside are ignored by screen readers |

### Added in Kante 1.35

The loop range in tablature and bass staff for Kontra (QA 13.10., persona P2): the workshop mode loops bars 3 and 4, the tab lane showed it, tab and notes did not. Same properties, roles and shape as on `KanteTabLane`. Catalogue with shots in Kante and Kante Light: [`proposals/2026-10-kontra/bauteile.html`](proposals/2026-10-kontra/bauteile.html) (`loop-*`).

From lmix (a broadcast and show app on Kante), which had kept them locally until its review sent them here: a page bar for apps with a few large pages (Inputs, Audio, Outputs, Setup), a ground for picture areas that stays dark in Leinen too, and vertical sliders for its faders.

| Element | Web | QML |
|---|---|---|
| Loop in tab and staff | – | `KanteTabStaff` and `KanteBassStaff`: `loopStart`, `loopEnd` (seconds, -1 for none, as on the lane): a `tintHighlightColor` tint with `focusColor` bracket edges ([ and ]), as high as the cursor, behind the staff. One part per line (`loopParts` [{x, w, sys, left, right}]); a loop that runs on to the next line is open at the line end and goes on there without bracket. An edge on a bar start or end sits on the bar line, else at the time's x. In tablature the fret grounds inside the loop carry the tint |
| Page bar | – | `KantePageBar`: the bar at the foot of an app window that switches pages (as DaVinci Resolve's page bar). `model` (labels, mono uppercase as Kante labels), `currentIndex`, `activated(index)` (fires on every change made in the bar, not for the current page again), `tooltips` (optional hints). The current tab is raised on `cardColor` (cut top right) with a marker line in `focusColor` along its top edge; hover is `tint1Color`; the ground is `sunkenColor` with a `ruleColor` line on top. `busy` (list of bools) puts a dot on a tab, something runs on that page; `busyKinds` (`KantePageBar.Kind` Normal, Info, Warning, Error) colours it (accent text, info, warning, negative), Warning and Error draw a diamond instead of a round dot, so the kind is not colour alone; screen readers hear `kindNames` (the app may set its own) as the tab's description. Items declared inside the bar sit at its right end (`trailing`, the default property: a program picture, a panic button), `leading` takes items for the left end. Tabs scroll sideways when they do not fit and keep the current one in view. Tab focus, Left / Right, Home / End; a focus frame around the current tab. Each tab is an `Accessible.PageTab` (name, selected), the bar a `PageTabList`. System: no cuts, no motion, platform colours |
| Picture areas | `.stage` (dark in both themes) | `KanteStyle.stageColor` (`#282828`, Gruvbox bg0) and `stageTextColor` (`#ebdbb2`, for a "No signal" label or a safe-area frame): the ground of monitors, video previews and image stages, dark in every kind and scheme, Leinen, Kante Light and a light platform theme in System included, because colour is judged there. Opaque; roles `stage` and `stageText` in `palette.json` (`app.dark` and `app.light`). Colour labels on it (1.87, from klang): `KanteStyle.stageLabelColor(name)`, the dark theme's `labelColor(name)` in every kind and scheme; `labelColor` follows the theme and its light-theme colours are too dark on a stage. Web: `.stage` restores the dark `--red`, `--aqua` … for `data-label` inside it |
| Vertical slider | – | `KanteSliderSkin` follows `control.orientation`: with `Qt.Vertical` (a fader) the sunken track runs along `availableHeight`, the accent fill grows from the bottom to the value and the square handle moves in y. Horizontal sliders are unchanged; `vertical` (read only) on the skin |

### Fixed in Kante 1.34.1

Two-digit years in `KanteDateField` (found in Plasmai): with a short format such as "dd.MM.yy" or "M/d/yy" the field shows "26", and leaving it read its own text back as 1926 (`Date.fromLocaleString`). Plasmai saved a running entry's start 100 years back, and Kimai refused a stopped one as too long.

| Change | Web | QML |
|---|---|---|
| Two-digit years in this century | – | `KanteDateField`: a two-digit year is the year in the century around today, at most `twoDigitYearsAhead` (20) ahead: "26" is 2026, "99" is 1999. `fullYear(twoDigits)`. Applies to the field's `format` and the typed fallback ("1.10.26") |

### Added in Kante 1.34

A Japanese face for Japanese text in pieces (found in Kaiwa): `KanteRubyText` lays out one `Text` per character, `KantePitchCurve` one per mora, `KanteDiffText` one per part. A lone 来 or 。 gives Qt no context, so under a non-Japanese locale (de_DE) its font fallback took a Chinese face: other glyph forms (Han unification), kanji on a lower baseline than the kana around them, 。 centred instead of in the corner. Whole lines in one `Text` were not affected.

| Element | Web | QML |
|---|---|---|
| Japanese family | – (the page sets `lang="ja"`) | `KanteStyle.japaneseFamilies` (preference list: Noto Sans CJK JP, Source Han Sans JP, Hiragino Sans, Yu Gothic, Meiryo, BIZ UDPGothic, IPAexGothic, …), `japaneseFamily` (the first installed, else the default font's family), `japaneseFont(base)` (`base` or the default font in that family, same size and weight). 1.82: `studyFont(base)`, the same at `studyScale` (1.35) times the size, for text the learner studies (a tutor's sentence, the learner's line, a correction). Default `font` of `KanteRubyText` and `KanteDiffText`, and the morae of `KantePitchCurve`. An app with its own Japanese `Text` pieces takes `KanteStyle.japaneseFont()` too |

### Added in Kante 1.33

Words to look up in the ruby text, for Kaiwa's word lookup (/LF112/): a click on a word in the character's line shows its reading, meaning and accent. The text stays one `KanteRubyText`; the app groups its segments into words and opens its own popup (`KantePopupSkin`) at `wordRect`.

| Element | Web | QML |
|---|---|---|
| Words in ruby text | – | `KanteRubyText`: a segment may carry `word` (a number ≥ 0; segments with the same number are one word, 歩 + いて). `interactive` (default false): a word underlines on hover (muted line) and fires `wordActivated(word)` on a click; Tab focuses the text, Left / Right, Home / End move the focused word (`focusWord`, a 2 px line in the focus colour), Enter / Space activate it. `words` (the numbers in order), `wordText(word)`, `wordRect(word)` (the box in the item, to anchor a popup), `wordAt(x, y)`. Screen readers hear the text, then the focused word and `wordHint` ("Enter: look up"). Without `interactive` nothing changes |

### Added in Kante 1.32

The dead note for Kontra (LH-BEW-06, round 10, personas P2 and P3): a note muted without pitch, written x in tab (Guitar Pro's dead note). Kontra judges it as a technique; a ghost note "( )" keeps its pitch and only shows its sign.

| Element | Web | QML |
|---|---|---|
| Dead note | – | `KanteTechniqueMark`: `technique` "dead" draws x, with results as every technique. `KanteStyle.techniqueNames.dead` ("Dead Note"). `KanteTabLane` and `KanteTabStaff`: a dead note's fret reads x instead of the number; `KanteBassStaff` shows the sign |

### Added in Kante 1.31

Technique marks for Kontra (LH-BEW-06, personas P3 and P4): the score says how a note is played, the app says how it was played. Tab signs as written in bass tab, the result by shape, never by colour alone. Presentational like the other practice components. Catalogue with shots in Kante and Kante Light: [`proposals/2026-10-kontra/bauteile.html`](proposals/2026-10-kontra/bauteile.html) (`techniques-*`).

| Element | Web | QML |
|---|---|---|
| Technique mark | – | `KanteTechniqueMark`: `technique` "slide" (sl), "hammer" (h), "pull" (p), "slap" (S), "pop" (P), "ghost" (( )); unknown keys draw nothing (`drawn`). `result` "" (the sign alone, muted), "played" (solid frame), "other" (solid frame, sign struck through), "unheard" (dashed frame, struck through); `color` defaults to `resultColor` (played as a hit, other as a wrong note, unheard as a missed one). Set the height, `implicitWidth` follows the sign. Accessible name: technique and result |
| Technique names | – | `KanteStyle.techniqueNames` {slide, hammer, pull, slap, pop, ghost} and `techniqueResultNames` {played, other, unheard}, an app may set its own once, like `noteStateNames`. `techniqueName(key)`, `techniqueResultName(r)` ("" for unknown), `techniqueCountsText(counts)` ("Technique played 3, Other technique 1") |
| Techniques in tab, lane and staff | – | `KanteTabLane`, `KanteTabStaff`, `KanteBassStaff`: notes take `technique` and `techniqueResult`; `setTechniqueResult(index, result)` changes one without reassigning `notes` (as `setNoteState`), `techniqueResultOf(i)`, `resetStates()` clears them too. Lane: the sign above the head, left of the state badge; tab staff: above right of the fret number; bass staff: above the staff under the state sign. A ghost note's fret reads "(5)" in lane and tab. Marks Off: signs without results; Quiet: muted, the result still told by the frame. The screen-reader description adds the counts by result |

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

All text colours reach 4.5:1 on ground, cards and fields (ash `#a39885` 5.7:1 on `--bg1`, cinnabar as text `--red-text` 6.3:1). Gold is precious: up to 10 % of a view and one gold fill per view (the primary action); gold is line and type, not surface. Spectral (SIL OFL) comes with `fonts.css` as woff2 (Latin subset). Tokens in `tokens/variables.css` (`:root[data-kante="gold"]`) and `palette.json` (`gold`), the details in the "Kante Gold" block of `css/components.css`. No QML yet: Kintsugi is web only; `KanteStyle.Kind.Gold` comes with the first app that needs it.

### Kante Light

The quieter variant for apps that should sit next to Breeze / Kirigami apps and still read as Kante. **Every color comes from the platform:** in Qt `KanteStyle` forwards `Kirigami.Theme` live (any color scheme, light or dark, switched at runtime); on the web the Breeze palette follows `prefers-color-scheme`. Kante contributes shape and type only:

| From the platform | From Kante |
|---|---|
| All colors (text, surfaces, highlight, positive/neutral/negative) | Top-right cut corner and accent bar (in the highlight color) on cards and tiles |
| Buttons (but the primary one: Kante fills it in the highlight at 4.5:1 to its label, 1.27), fields, check boxes, switches, menus, dialogs | Page and app titles in uppercase Rajdhani (`titleFont`, `KantePageTitle`, `KanteHeading { pageTitle: true }`) |
| Body text and card headings (system font) | Figures (times, durations, counts) and section labels in JetBrains Mono, sections with a thin rule |
| Other headings (`KanteHeading` without `pageTitle`) | The Kante layouts an app offers (tiles, time lines) |

- Qt: `KanteStyle.kind = KanteStyle.Kind.KanteLight`. `KanteStyle.active` is true for Kante and Kante Light (shapes, type, layouts); `KanteStyle.themed` only for Kante (palette, control skins). Views branch on `active` for layout and read colors from the roles, which stay the theme's in Kante Light. Control wrappers and skins only draw in `themed`.
- Web: `<html data-kante="light">` with the regular stylesheet. Colours in `tokens/palette.json` (`kanteLight`), written into `tokens/variables.css` (Breeze light, and dark under `prefers-color-scheme: dark`), shape and type rules in the "Kante Light" block of `css/components.css`. App CSS uses the roles (`--primary`, `--on-primary`, `--hl`, `--bg-panel`, …), never `--yellow` for "active".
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
| Version | `fabd2f` | `version-0.2.0-fabd2f?labelColor=1c1c20` |
| Tech/platform | `5ccfc4` | `Plasma-6-5ccfc4?labelColor=1c1c20` |
| License | `a89984` | `license-GPL--3.0-a89984?labelColor=1c1c20` |

---

## Social preview / OG image

`docs/social-preview.png` in every project, referenced by `og:image` (plus `og:image:width/height` and `twitter:card=summary_large_image`). Generated, not hand-made: `python3 overview/tools/make-social.py [id ...]` (from the repo root) renders it from the project's `docs/icon.svg` (needs chromium). Run it again after a logo change. Also upload it under Settings → Social preview of the GitHub repo.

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
<link href="https://fonts.googleapis.com/css2?family=Rajdhani:wght@600;700&display=swap" rel="stylesheet">
<link rel="stylesheet" href="https://shrippen.github.io/v1/shrippen.css">
<script src="https://shrippen.github.io/v1/shrippen.js"></script>  <!-- in <head>, not deferred -->
```

`shrippen.js` handles the language switch, the nav brand reveal and the copy button. Pages are **English by default** with a DE switch: every visible text exists twice (`lang="en"` / `lang="de"`), the choice is stored in `localStorage`. The project name in the nav fades in once the hero has left the viewport. The hero carries a **watermark**: `<img class="hero-wm" src="icon-mono.svg" alt="" aria-hidden="true">` as the first child of `header.hero` (huge, 7 % opacity, bleeding off the right edge and, on a short hero, below it; scrolls with the page, never fixed). The page ends with a **signature footer** (`footer.foot`): the colour logo (`icon.svg`), project name and tagline, two link columns (Project / Source) and, under a short yellow line, license · author · version. A project that is not ready yet puts a full-width **banner** (`.banner` with `.banner-inner`, `.banner-title`, `.banner-text`; `.banner-danger` for red) as the very first element of `<body>`, above the nav. Hazard stripes on its top and bottom edge come from the component itself. A vibe-coded, experimental or unofficial project shows one notice as `<div class="section"><div class="callout callout-warn">` that is always the **first element in `<main>`**, before the facts strip and the features. A project built on or forked from another one adds “based on” or “fork of” to that line, and the name is always a link to the upstream repository (in both languages, for example `<span lang="en">based on <a href="…">name</a></span><span lang="de">basiert auf <a href="…">name</a></span>`). On tablet and phone (≤900px) the hero is one column: `<br class="split">` line breaks in the name are dropped, so the name is written out in full, and its size follows the width (`--title-size-narrow`, about `154/longest-word-length` vw). The Rajdhani font link now also loads JetBrains Mono (see the template).

**Every landing page carries the Umami tracker** in its `<head>`, the same tag with the same website ID on all pages (`<script defer src="https://um.arianw.de/script.js" data-website-id="056d39ee-6a9d-4b14-9902-5a1ac399df08"></script>`); it is already in the template, so do not remove or change it. The local preview strips the script, so visits there are not counted. Start from `templates/landing.html`. Components: nav (with `.lang` switch), facts strip (`.facts`), showcase rows (`.showcase`, screenshot beside text), architecture flow (`.flow`), input-syntax tokens (`.tokens`), FAQ (`.faq`), `<kbd>`, hero (big name left, yellow install box and screenshot right, both the same width), buttons, feature boxes with a colour bar on top (`data-tier="red|yellow|blue"`), prose section, steps, table, codeblock, callout, footer with a short yellow line. All boxes have only the top-right corner cut (`--chamfer`). Page ground is `--bg-void`, cards are `--bg-panel`. Breaking changes ship as `/v2/`; `/v1/` stays stable.

**Kimai (Knust)**: the theme `shrippen/kimai-knust-bundle` takes its colours from `https://shrippen.github.io/v1/knust-palette.css` (vendored, never edited there); only its Tabler mapping is written by hand. A colour changes in `tokens/palette.json`, `./build.sh`, then `bin/sync-palette.sh` in Knust.

**Plasma widget / Kirigami app**: follow the platform theme by default and use the shared accent (`#E8DCC4`) only for brand elements; for the opt-in Kante style use `qml/Kante` (see [Kante in apps](#kante-in-apps-qt-quick--kirigami)). Do not import CSS.

**README badges**: use the badge format above.

**Icons**: follow the icon language (24×24 viewbox, cream mark, themed variant).

---

*Palette derived from [Gruvbox](https://github.com/morhetz/gruvbox) by morhetz (MIT). Adapted with a warm-cream brand accent for the shrippen project family.*

## License

MIT, see [LICENSE](LICENSE). Exceptions: `kimai/knust` and `kimai/kit` are GPL-3.0-or-later, the fonts are under the SIL Open Font License 1.1.
