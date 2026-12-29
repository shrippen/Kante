# Architecture

How this repository is meant to be built. Where the code differs today is listed under
"Known deviations". Change this file in the PR that changes the structure.

## What it does

Kante is the design system of all shrippen projects: one palette, and from it a
stylesheet for web pages, a QML module for apps, and a theme and a UI kit for Kimai
plug-ins. The projects build nothing of their own; they link the built stylesheet or copy
the module.

## Building blocks

| Path | Its one task |
|---|---|
| `tokens/palette.json` | The one source of every colour, font, line, level and motion value (durations, curves), for all themes (dark, Leinen, Kante Light, Gold). |
| `tokens/variables.src.css`, `tokens/variables.css` | The palette as CSS custom properties, and the roles built on them (text, ground, accent, state). The `.src.css` is written by hand with `{{theme.name}}` placeholders for colours and motion values and `{{theme.family-*}}` lines for the colour families; `tools/build-variables.py` fills them from the palette into `variables.css`. |
| `css/`, `js/`, `fonts/` | Kante for the web: the components' styles, their behaviour, the map and wall display scripts, the offline fonts. |
| `qml/Kante/` | Kante for apps: `KanteStyle` (all roles, the one place that picks the theme), one file per component, the skins for Qt's own controls. `KantePalette.qml` is generated. |
| `qml/Kante/KanteOwnTheme.qml` | The derivation of an app's own palette from brightness, accent and tone, without a look. `KanteStyle.makePalette` hands it on. |
| `qml/Kante/KanteNoteState.qml`, `KanteStaffFrame.qml` | What the note views share, without a look: the state of each note (played right, wrong, technique), kept for the two staffs and the two lanes, and for the lanes the next note, the screen-reader summary and a changed state put on the drawn note; and the staffs' room, line layouts, line transitions, loop split, rehearsal mark places and the x of a time, on one grid for two staffs above each other. |
| `qml/Kante/KanteStaffLines.qml` | The list of lines of the two staffs, without notation: one delegate per line, which grows and shrinks with the room. |
| `qml/Kante/KanteLoopBracket.qml` | The loop range of the two staffs and the two lanes: tint and bracket edges, across or upwards. |
| `qml/Kante/KanteLaneNote.qml` | A note of the two lanes, without a look: its changed state and whether its mark still moves. |
| `qml/Kante/KanteTextFieldWithPopup.qml` | What the date, time and search field share: the text field with its button, the room for it, Down and Escape; for date and time also the popup's place (the search list may hang on another item). Not for apps. |
| `qml/Kante/KanteNotation.qml` | What the two staffs and the tab lane ask of a written note, without a look: spelling, note value, rhythm, fret text, the note before on its string, where a technique sign stands on a tab line. |
| `qml/Kante/KanteBarTimes.qml` | The bar and part rules of the two lanes and, through `KanteStaffFrame`, the two staffs: a bar's start and number, the bar at a time, the part in effect. |
| `qml/Kante/KanteTalkBase.qml`, `KanteWheelGround.qml` | What the two talk buttons share, without a look (words, what a press means, the keys); and the ground of the two wheels. |
| `qml/Kante/KanteSideScroll.qml` | What the tab bar and the segmented control share when they are too narrow: scrolling sideways, the arrows at sides with hidden items, bringing an item into view. Not for apps. |
| `qml/Kante/KanteChoiceHold.qml` | What the tab bar and the segmented control share for a choice: `currentIndex` over the caller's binding while `activated` runs, then the binding again. Not for apps. |
| `qml/Kante/KanteReadout.qml` | The read-out box of the line chart, the bar chart and the week timeline: ground, border, padding, the caption and the line with colour square and value. Content and position are the chart's. |
| `qml/Kante/KanteNoteWords.qml` | The words of the note views and how they are put together. `KanteStyle` holds it and hands its names on, so the apps set them there. |
| `qml/Kante/KanteAxisMath.qml` | The arithmetic of axes, without a look: round steps, the decimals of a label, ends and ticks, a number with the language's decimal point. The charts, the scale bar, the heat grid, the curve and the band editor use it; `KanteStyle.niceStep` hands it on. |
| `qml/Kante/KanteTimeMath.qml` | The arithmetic of time texts, without a look: h:mm, m:ss, the two forms with tenths and the ruler's marks, each as its component shows them. The bar chart, the week timeline, the transport bar and the track timeline use it; `KanteStyle.wholeTenths` and `tenthsPerSecond` hand it on. |
| `qml/Kante/i18n/` | The German words: `kante_de.ts` (source) and `kante_de.qm` (built), loaded by the apps. The rule: built-in texts are English, in `qsTr()`, translated here; an app overrides the property or loads another translation. |
| `qml/Kante/KanteShapePlan.qml` | What `KanteShapeCanvas` draws (ground, grid, shapes) in Qt's scene graph, without input or captions. |
| `qml/Kante/KanteHeatPlan.qml` | What `KanteHeatGrid` draws (the cells and their numbers) in one Canvas, without input, labels or focus. |
| `qml/Kante/KanteHeatCells.qml`, `KanteHeatPlaces.qml` | The rules of `KanteHeatGrid`, without a look or state: what a cell holds, says and looks like; how large cells and labels are, where a cell stands and where the focus goes. Not for apps. |
| `qml/Kante/KanteOutline.qml` | The outline of every cut surface (slant or pixel stair, `KanteStyle.corners`), for the components and for an app's own shapes. |
| `qml/KantePlasma/` | The few components for Plasma widgets, which keep Plasma's theme. |
| `qml/tests/`, `qml/demo/Gallery.qml` | A test and a gallery entry for every component. |
| `qml/perf/` | Time measurements of single components, some with a budget, run by hand; timings flicker too much for the test suite. |
| `qml/tests-de/` | The tests of the German words, run with `kante_de.qm` loaded. |
| `kimai/knust/` | Knust: the Kimai plug-in that gives Kimai Kante's look. Released on its own (`knust-v*`). |
| `kimai/kit/` | The UI kit (`kpu-*`) that every shrippen Kimai plug-in copies in. |
| `templates/` | The starting point for a landing page. |
| `tools/build-*.py`, `tools/build-shaders.sh`, `tools/build-words.sh`, `tools/build-files.sh`, `build.sh` | The build: `build-files.sh` generates everything below from the sources above (the shaders' `qml/Kante/*.qsb` from their `.frag`, kept when `qsb` is missing; `kante_de.ts` and `.qm` from the `qsTr()` texts, kept without `lupdate` and `lrelease`), and CI runs it to see that nothing is stale; `build.sh` adds the checks. `tools/build-web-fonts.sh`, run by hand, packs the fonts for the web. `tools/knust-zip.sh` packs Knust's release. |
| `tools/check-*`, `tools/qmllint.sh`, `tools/structure-check.py` | The checks the build and CI run: built-in texts, tokens, endless motion on the compositor, release lists, QML tests, structure limits (a synced copy). `families.py` reads the colour families (revision, strip, exposure) for the builds and the token check, `themes.py` puts the themes together for the builds and reads Kante's version from `CHANGELOG.md`, `contrast.py` computes the text contrast of tabs and labels for the token check, and `css_selectors.py` reads CSS selectors for both. `behaviour_page.py`, `behaviour_controls.py`, `behaviour_app.py`, `behaviour_tiles.py`, `behaviour_collection.py`, `behaviour_rows.py`, `behaviour_player.py`, `behaviour_palette.py` and `behaviour_forced.py` hold the single behaviours that `check-behaviour.py` tries in a browser. `check-kit.sh`, run by hand, lists the plug-ins beside this repository that lack the current kit. |
| `tools/specimen.html`, `tools/shoot-specimen.py`, `tools/variants.py` | One page with every web component, and its pictures in each theme; the four themes, for it and the checks that go through all of them. |
| `tools/clip-fixture.html`, `tools/check-clip.py`, `tools/clip-expected.json` | The cut corner's test: one instance of every cut surface, its computed `clip-path` in four variants at two widths against the expectation. |
| `docs/v1/` | The built web files. `shrippen.github.io` copies them and serves them to every page. Generated. |
| `docs/` (rest), `proposals/`, `README.md` | Kante's and Knust's own pages; design proposals by date, kept as record; the catalogue of every token and component. |
| `tools/release-notes.sh`, `tools/sync-release-notes.sh` | The release-notes tool of all projects and its distribution. |

## Layers

```
                     tokens/palette.json   (the one source)
                               │ generated by build.sh
      ┌──────────────┬─────────┴─────┐
      ▼              ▼               ▼
 variables.css   KantePalette   knust-palette
      │              │               │
      ▼              ▼               ▼
 css/ + js/      KanteStyle      knust.css ─► kit.css
      │              │               │           │
      ▼              ▼               │           │
 docs/v1/        components, skins   │           │
      │              │    │          │           │
      │              │    ▼          │           │
      │              │  KantePlasma  │           │
      ▼              ▼    ▼          ▼           ▼
 web pages      apps and Plasma     Kimai with its
 (link /v1/)    widgets (copy       plug-ins (Knust
                qml/Kante; widgets  installed, kit copied in)
                also KantePlasma)
```

The KDE desktop itself is styled in its own repository, `shrippen/kante-plasma`, which copies
`tokens/palette.json`.

- A value stands once, in `tokens/palette.json`. Everything else that holds a colour is
  generated from it and never edited by hand.
- No raw colour or font outside `tokens/`. CSS uses the custom properties; a QML
  component asks `KanteStyle`, never `KantePalette`, and never decides the theme itself.
- Generated files are committed and changed only by `./build.sh`: `docs/v1/`,
  `qml/Kante/KantePalette.qml`, `qmldir` and `fonts/`, `tokens/palette.qml`,
  `tokens/variables.css`, `qml/KantePlasma/KantePlasmaButton.qml`, `knust-palette.css`, the kit's
  `assets.html.twig`.
- A shape or behaviour several components share is written once and used by them: in
  CSS as one rule or property, in QML as one component or function.
- Web and apps show the same thing under the same name; a theme has one name everywhere.
- Knust takes its colours from the generated palette only. The kit uses Knust's and
  Kimai's properties with a fallback, so it also works without Knust.
- Kante depends on no project: it builds and passes its checks without any of them.
  A missing element is added here first, also when only one project needs it; no
  project solves it locally (the GUI rule in `AGENT-RULE.md`).
- Every QML component has a test and a gallery entry, filed under the component's name.
- `tools/` builds, checks, packs and distributes Kante. A tool that has nothing to do
  with Kante does not live here.

## Where new things go

| Change | Touch |
|---|---|
| A new or changed colour | `tokens/palette.json`, `./build.sh`, README; a revision or strip colour also its rules in `css/` (the token check names them), one of Kimai's colour picker also `kimai/knust/DependencyInjection/KnustExtension.php` (the palette check names it) |
| A new or changed font or level | `tokens/palette.json` and `tokens/variables.src.css` (checked against each other), `./build.sh`, README |
| A new role (what a colour is for) | `tokens/variables.src.css` and `qml/Kante/KanteStyle.qml`, under the same name; README |
| A new web component | The sheet in `css/` it belongs to (each says so in its first line; a new sheet also in the list in `tools/build-files.sh`), behaviour in `js/`, README, `tools/specimen.html`, its catalogue page in `proposals/` |
| A change to how note states work, or to how the staffs lay out lines and take their size | `KanteNoteState.qml` (when a lane's mark moves: `KanteLaneNote.qml`), `KanteStaffFrame.qml` or `KanteStaffLines.qml`, never one view alone; the views `KanteBassStaff`, `KanteTabStaff`, `KanteTabLane`, `KanteKeyLane` only hand on |
| A change to how a written note is spelled, valued or linked to the one before | `KanteNotation.qml` |
| A change to how a bar is timed or numbered, or to which part is in effect | `KanteBarTimes.qml`; before the first bar the lanes show no part, the staffs the first bar's |
| A change to how the loop range looks | `KanteLoopBracket.qml` |
| A change to how cut corners look, or a component with a cut of its own | `KanteOutline.qml`; components take their points from it (`KantePolygon` where it fits) and keep bars inside with `reach` |
| A change to how the shape canvas draws its shapes or grid | `KanteShapePlan.qml`; view, input and captions stay in `KanteShapeCanvas` |
| A change to how the heat grid draws its cells | `KanteHeatPlan.qml`; values, levels, looks and words in `KanteHeatCells.qml`, sizes, places and focus moves in `KanteHeatPlaces.qml`; input, focus and labels stay in `KanteHeatGrid` |
| A new QML component | A file in `qml/Kante/`, a test in `qml/tests/`, an entry in `qml/demo/Gallery.qml`, README; `./build.sh` writes `qmldir` |
| Motion | `css/motion.css`; a transition that needs script in `js/shrippen-motion.js`, which `build.sh` appends to `shrippen.js`; `KanteStyle.motion` in QML; a duration or curve in `tokens/palette.json` (`motion`, Gold's in `gold`) |
| Something for Kimai's look | `kimai/knust/`; something Kimai plug-ins share: `kimai/kit/`, then `kimai/kit/bin/sync.sh` per plug-in |
| A theme or variant | `tokens/palette.json`, its block in `tokens/variables.src.css`, `KanteStyle`, the build scripts that list themes |
| A proposal before it is built | `proposals/<year>-<month>-<name>/` |

## Known deviations

A finding is named by its title and the date of its audit; the numbers change with every
`AUDIT.md`, older ones are in Git.

- The bass and tablature staffs are still over 800 lines each, and the note spelling in
  the bass staff and `normalizeBars` in the tablature staff are over the limits; the
  layout itself is already split into lines, beams, rests, chords and the rest (audit of
  14.11.2026, "Bestandsliste").
- What is left of "Die Notensysteme für Bass und Tabulatur führen dasselbe Gerüst
  zweimal" (audit of 14.11.2026): `KanteBassStaff` and `KanteTabStaff` each have their
  own `computeLayout`, `normalizeBars` and `layoutBeams`, which differ in the notation
  (staff lines against strings).
- Tests and gallery are filed by version number, not by component
  (audit of 14.11.2026, "Tests und Galerie sind nach Versionsnummer geordnet").
- The sheets in `css/` hold a few raw `rgba()` colours, which the token check does not
  see outside custom properties (not in `AUDIT.md`).
- Not every component has a gallery entry (skins, helpers such as `KantePolygon`,
  the Plasma components and others; not in `AUDIT.md`).
- Two components read `KantePalette` directly (`KanteSticker`, `KanteRehearsalMark`;
  not in `AUDIT.md`).
- The release-notes tool of all projects lives here (audit of 14.11.2026, "Das Werkzeug
  für die Release-Notizen aller Projekte liegt im Design System").
