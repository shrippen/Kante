# Changelog

The release notes of Kante, newest first. Each section is the text of its entry in `#changes` on
the landing page (`docs/index.html`). Releases before 1.27 are described in the
[README as of 0330db6](https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#components-added-in-kante-14), one section per version. Knust and the plugin kit keep their own logs: `kimai/knust/CHANGELOG.md`,
`kimai/kit/CHANGELOG.md`.

## [Unreleased]

### English

The note views show a piece as it is written: names, fingerings, hammer-ons and pull-offs.

#### New
- Web: a block of `.path-blocks` can be a button, to edit a path: open or picked (`aria-expanded`, `aria-pressed`), focus ring, 44px on a phone; `i` and `small` inside a block.
- Web: `.media-icon[data-icon="gear"]` draws a cogwheel, for the way to the settings.
- Web: a cover can be a button that picks it: `button.cover[aria-pressed]` with a `.check-box`, for a wall to pick from.
- Web: the `.filter-toggle` may stand in the `.page-head`, away from its filters.
- Web: `.is-tight` on the cells of a `.table` column makes it as narrow as its content, such as a number or a button.
- `KanteRunningText`: a line too long for its place runs to and fro, soft at its edges; without motion it is cut with "…". QML only.
- `KanteSteps.labelRoom` (default `KanteStyle.unit(24)`, as before): the room a named step keeps beside its label; `unit(18)` with a smaller `minStepWidth` lets more steps keep their names. QML only.
- Apps: an own palette in the Kante style. `KanteStyle.makePalette(brightness, accent, tone)` and `KanteStyle.ownPalette`: any accent stays readable, the tone tints the surfaces. Without one the palette stays as it is. QML only.
- Apps: `KanteStyle.stageAccentColor`, `stageFocusColor` and `stagePrimary…`, colours that read on the dark stage; in Leinen the focus ring there is now 4.5:1 instead of 2.3:1. QML only.
- Command palette: groups with a heading (`.g`, `.h`), a list that scrolls (`.l`) under a field (`.q > .input`), a `<small>` that goes below a long name, rows 48px under a finger, the marked row in forced colours, and no second frame in a `.dialog`. Web only.
- Web: `.shelf.is-wrapping` goes on to further boards when one is full, for thousands of spines. The spines of a shelf show in forced colours.
- Player bar: `.player-now` shows a small cover and two lines in place of `.player-title`, `.player-volume` mutes and sets the loudness (slider above 900px, nothing on a phone), `.media-icon` draws `volume` and `muted`. Web only.
- Player bar: `.player-bar` holds what plays at the lower edge of an app, above the `.bottom-nav` of a phone, there in two rows; the page, other bars and toasts stay clear of it (`--player-h`). `.table tr[aria-current="true"]` is the running row, `.sr-only-sm` hides a text from the eye below 640px only, `.media-icon[data-icon]` draws play, pause, back and next. Web only.
- Item row for a list: a `.hint-card.is-row` with a `.cover-art.is-row` holds an optional check box, the cover, name and line, a `.pill` and one button; in a row under 36rem the pill stands below the line. Web only.
- `KanteBassStaff`: `notes[i].letter` and `alter` set line and accidental as written, double sharps and flats included; a written F♯ stood there as G♭. Without them the key decides, as before. QML only.
- `a.link-tile`: `.figure` shows a number in the place of the icon, `.text` a sentence; a long name wraps beside the number. `.strip-covers.is-wide` has eight covers in a row above 640px. Web only.
- `KanteBassStaff`, `KanteTabStaff`, `KanteTabLane`: `notes[i].finger` shows the written fingering as a small digit. QML only.
- `KanteHandle`: the small square that shows where to grab a corner or a point over a picture or chart, with `size`, `selected` and `ground`. It takes no input; `KanteCurveEditor` draws its points with it. QML only.
- `KanteTrackTimeline.rowToggle`: `false` leaves out the eye button of the rows, where there is nothing to hide. QML only.
- `.cover-title` in `.cover-art`: without a picture the title stands on the area. `.cover-art.is-row` is small, for a table row. `.cover-wall.has-two-lines` gives titles a second line. Web only.
- `.seg` takes links too: `a[aria-current="true"]` is the choice shown. Web only.
- `.bulk-bar.is-wrapped`: on a phone the buttons go into further rows, none is hidden at the side. Without the class the bar scrolls as before. Web only.
- `.range.is-vertical`: an upright slider as a channel strip, `--range-h` its length. `a.help`: the "?" as a link into a manual. `.plain-card`: a plain titled card with the cut corner. `.status-line[data-state]`: one line on what a setting does right now. Web only.

#### Improved
- `KanteComboBox` and `KanteSpinBox`: the wheel scrolls the page and leaves their value; under the desktop's style it changed it on the way past. `wheelEnabled: true` brings it back. QML only.
- A fixed `.bulk-bar` stands above the `.bottom-nav` of a phone, the toast above it; a fixed `.editbar` no longer covers the menu's edge.
- In forced colours the rail of `.range` and the selected or running table row show.
- "h" and "p" stand between the two notes they link; after the target note "2 p 0" read "2 0 p". The notation draws a slur.
- In the notation a dead note has a cross as head and a ghost note its head in parentheses; the sign above shows only with a result.
- Signs, bar numbers and string names are larger and grow with the staff or lane, readable on a projector.
- `KanteTabStaff`: with technique signs a line is taller, 1.8 line spacings for each sign that sounds at once (`lineUnits` says so): a sign that would cover a number stands above the lines, on chords one over the other as the strings are drawn.
- Dead notes struck at once show their x alone, without a sign beside it.
- `KanteAudioMeter` and `KanteFalseColor` take the decimal point of the language: "-12.5 dBFS" in English, "-12,5 dBFS" in German. They always wrote a point. `locale` sets another language than the system's. QML only.
- `KanteBarChart`, `KanteCurveEditor`, `KanteBandEditor` and `KanteHeatGrid` do the same: "2.5" in English, "2,5" in German. A `formatter` of the app writes as before. QML only.

#### Fixed
- `KanteDialogSkin`: the standard buttons of a dialog (Save, Cancel, Apply …) act on it. In Kante they looked right and did nothing. QML only.
- Web: the head of a number column in a `.table` has the letters of the other heads; it looked larger. A row with a button centres its cells, as one with a `.btn-row` does. A `.group-row` right below the head has a line of its own.
- `.table.cards-sm`: on a phone the yellow bar of a `.group-row` no longer lies on its text. Web only.
- Web: a check box or radio without `.check` takes Kante's colour instead of the browser's blue.
- `KanteSegmented`: without room for all segments it scrolls like `KanteTabBar`, with an arrow at each side that hides some; the last ones could not be reached with the mouse. `edgeColor` is the colour behind it. QML only.
- `KanteTabBar`: made wider while it slides to a new tab, it shows the first tabs again; they stayed hidden although all had room. QML only.
- `KanteTrackTimeline`: without an eye in the icon theme, the button's words stay in the name column, shortened; they ran over the track and pushed the name out. QML only.
- `.hint-card.is-row`: in `ul.feed` the row is no longer laid out as a feed entry, which broke it apart; a tier written out wraps; up to 640px the title gets 11rem, so buttons go below it, and wrap where they do not fit a line. Rows get taller by that: on a phone with a short title and one button too, where they used to share a line. Above 640px buttons stand as before. Web only.
- Web: the current page of a `.pager` keeps its text under the mouse; it turned cream on yellow (1.49:1).
- Web: `.table.diff.cards-sm`: on phones the bar beside the new value no longer covers its label.
- Web: `.cover.is-missing` without a picture keeps its title readable (1.7:1 before): the area is dashed instead of faded. The label in the corner no longer covers a title or a check box (beside a title it takes up to two lines); at `.is-row` it stands below. A selected missing album has the whole frame, no longer faded with its picture.
- Web, light theme and Kante Light: on `.hero-album`, `.stage`, `.tile-img` and `.strip button`, which stay dark, links and error text took the light theme's colours and were hard to read; plain text on `.stage` and `.tile-img` did too. Kante Gold: these surfaces take Kante's dark colours, so on the album hero a link turns from patina to cyan and an outlined button's hover edge from gold to yellow.
- Web, dark: the other tabs of `.tabs` (4.17:1) and `.pill[data-state="failed"]` (4.27:1) have text at 4.5:1 or more. Kante Gold keeps its quieter tabs.
- Web, Kante Light: error text (`--danger-text`) has a red of its own, darker in light and lighter in dark, and reaches 4.5:1 on cards and table rows, also under the mouse (before 3.28:1 in dark, 4.31:1 in light). Red fills stay.
- Web: in a `.bottom-nav`, `aria-current="true"` on the `summary` of "more" marks it like the current link.
- `KanteTechniqueMark` "not heard": the dashed box stands beside the sign (above it where the tablature is tight) instead of striking through "h", "p" or "sl".
- `KanteTabStaff`: triplets have the beams of their written value and a 3; eighth triplets looked like sixteenths.

### Deutsch

Die Notenansichten zeigen ein Stück, wie es geschrieben ist: Notennamen, Fingersätze, Hammer-ons und Pull-offs.

#### Neu
- Web: Ein Baustein von `.path-blocks` kann ein Knopf sein, um einen Pfad zu bearbeiten: offen oder gewählt (`aria-expanded`, `aria-pressed`), Fokusring, 44px auf dem Handy; `i` und `small` im Baustein.
- Web: `.media-icon[data-icon="gear"]` zeichnet ein Zahnrad, für den Weg zu den Einstellungen.
- Web: Ein Cover kann ein Knopf sein, der es auswählt: `button.cover[aria-pressed]` mit einer `.check-box`, für eine Wand zum Auswählen.
- Web: Der `.filter-toggle` darf im `.page-head` stehen, getrennt von seinen Filtern.
- Web: `.is-tight` an den Zellen einer Spalte in `.table` macht sie so schmal wie ihren Inhalt, etwa eine Nummer oder einen Knopf.
- `KanteRunningText`: eine Zeile, die nicht passt, läuft hin und her, mit weichen Rändern; ohne Bewegung steht sie mit „…“ gekürzt. Nur QML.
- `KanteSteps.labelRoom` (Vorgabe `KanteStyle.unit(24)`, wie bisher): der Platz eines Schritts neben seinem Namen; mit `unit(18)` und kleinerem `minStepWidth` behalten mehr Schritte ihre Namen. Nur QML.
- Apps: eine eigene Palette im Stil Kante. `KanteStyle.makePalette(Helligkeit, Akzent, Grundton)` und `KanteStyle.ownPalette`: jeder Akzent bleibt lesbar, der Grundton tönt die Flächen. Ohne sie bleibt die Palette, wie sie ist. Nur QML.
- Apps: `KanteStyle.stageAccentColor`, `stageFocusColor` und `stagePrimary…`, Farben, die auf der dunklen Bühne lesbar sind; in Leinen hat der Fokusring dort jetzt 4,5:1 statt 2,3:1. Nur QML.
- Befehlspalette: Gruppen mit Überschrift (`.g`, `.h`), eine Liste, die scrollt (`.l`), unter einem Feld (`.q > .input`), ein `<small>`, das unter einen langen Namen rutscht, 48px hohe Zeilen unter dem Finger, die markierte Zeile auch bei erzwungenen Farben und kein zweiter Rahmen in einem `.dialog`. Nur Web.
- Web: `.shelf.is-wrapping` geht auf weiteren Brettern weiter, wenn eines voll ist, für Tausende Rücken. Die Rücken eines Regals sind auch in erzwungenen Farben zu sehen.
- Abspielleiste: `.player-now` zeigt statt `.player-title` ein kleines Cover und zwei Zeilen, `.player-volume` schaltet stumm und regelt die Lautstärke (Regler über 900px, am Telefon nichts), `.media-icon` zeichnet `volume` und `muted`. Nur Web.
- Abspielleiste: `.player-bar` zeigt am unteren Rand einer App, was läuft, am Telefon über der `.bottom-nav` und dort zweizeilig; Seite, andere Leisten und Toasts bleiben frei (`--player-h`). `.table tr[aria-current="true"]` ist die laufende Zeile, `.sr-only-sm` verbirgt einen Text nur unter 640px vor dem Auge, `.media-icon[data-icon]` zeichnet Abspielen, Pause, Zurück und Weiter. Nur Web.
- Listenzeile: eine `.hint-card.is-row` mit `.cover-art.is-row` trägt wahlweise ein Kästchen, das Cover, Name und Beschreibung, ein `.pill` und einen Knopf; in Zeilen unter 36rem steht das Etikett unter der Beschreibung. Nur Web.
- `KanteBassStaff`: `notes[i].letter` und `alter` bestimmen Linie und Vorzeichen wie geschrieben, auch Doppelkreuz und Doppel-b; ein geschriebenes Fis stand dort als Ges. Ohne sie entscheidet wie bisher die Tonart. Nur QML.
- `a.link-tile`: `.figure` zeigt eine Zahl an der Stelle des Symbols, `.text` einen Satz; ein langer Name bricht neben der Zahl um. `.strip-covers.is-wide` hat über 640px acht Cover in einer Reihe. Nur Web.
- `KanteBassStaff`, `KanteTabStaff`, `KanteTabLane`: `notes[i].finger` zeigt den geschriebenen Fingersatz als kleine Ziffer. Nur QML.
- `KanteHandle`: das kleine Quadrat, das zeigt, wo man eine Ecke oder einen Punkt über einem Bild oder Diagramm greift, mit `size`, `selected` und `ground`. Es nimmt keine Eingaben; `KanteCurveEditor` zeichnet seine Punkte damit. Nur QML.
- `KanteTrackTimeline.rowToggle`: `false` lässt den Augen-Knopf der Zeilen weg, wo es nichts auszublenden gibt. Nur QML.
- `.cover-title` in `.cover-art`: Ohne Bild steht der Titel auf der Fläche. `.cover-art.is-row` ist klein, für eine Tabellenzeile. `.cover-wall.has-two-lines` gibt Titeln eine zweite Zeile. Nur Web.
- `.seg` nimmt auch Links: `a[aria-current="true"]` ist die gezeigte Wahl. Nur Web.
- `.bulk-bar.is-wrapped`: Am Telefon brechen die Knöpfe in weitere Zeilen um, keiner ist seitlich versteckt. Ohne die Klasse scrollt die Leiste wie bisher. Nur Web.
- `.range.is-vertical`: ein senkrechter Regler als Kanalzug, `--range-h` seine Länge. `a.help`: das „?“ als Link in eine Anleitung. `.plain-card`: eine schlichte Karte mit Titel und Schnittecke. `.status-line[data-state]`: eine Zeile dazu, was eine Einstellung gerade tut. Nur Web.

#### Verbessert
- `KanteComboBox` und `KanteSpinBox`: das Mausrad scrollt die Seite und lässt ihren Wert; im Stil des Desktops änderte es ihn im Vorbeiscrollen. `wheelEnabled: true` holt es zurück. Nur QML.
- Eine feste `.bulk-bar` steht am Telefon über der `.bottom-nav`, der Toast darüber; eine feste `.editbar` verdeckt den Rand des Menüs nicht mehr.
- Bei erzwungenen Farben sind die Schiene von `.range` und die gewählte oder laufende Tabellenzeile zu sehen.
- „h“ und „p“ stehen zwischen den beiden Noten, die sie verbinden; hinter der Zielnote las sich „2 p 0“ als „2 0 p“. Die Noten zeigen einen Bogen.
- In den Noten hat eine Dead Note ein Kreuz als Kopf und eine Ghost Note ihren Kopf in Klammern; das Zeichen darüber erscheint nur mit einem Ergebnis.
- Zeichen, Taktzahlen und Saitennamen sind größer und wachsen mit System oder Spur, lesbar am Beamer.
- `KanteTabStaff`: Mit Technikzeichen ist eine Zeile höher, 1,8 Linienabstände je gleichzeitig klingendem Zeichen (`lineUnits` nennt es): Ein Zeichen, das eine Zahl verdecken würde, steht über den Linien, bei Doppelgriffen übereinander wie die Saiten gezeichnet sind.
- Gleichzeitig angeschlagene Dead Notes zeigen nur ihr x, ohne Zeichen daneben.
- `KanteAudioMeter` und `KanteFalseColor` nehmen das Dezimalzeichen der Sprache: auf Deutsch „-12,5 dBFS“, auf Englisch „-12.5 dBFS“. Sie schrieben immer einen Punkt. `locale` stellt eine andere Sprache als die des Systems ein. Nur QML.
- `KanteBarChart`, `KanteCurveEditor`, `KanteBandEditor` und `KanteHeatGrid` ebenso: auf Deutsch „2,5“, auf Englisch „2.5“. Ein eigener `formatter` der App schreibt wie bisher. Nur QML.

#### Behoben
- `KanteDialogSkin`: Die Standardknöpfe eines Dialogs (Speichern, Abbrechen, Anwenden …) wirken auf ihn. In Kante sahen sie richtig aus und taten nichts. Nur QML.
- Web: Der Kopf einer Zahlenspalte in einer `.table` hat die Schrift der anderen Köpfe; er wirkte größer. Eine Zeile mit einem Knopf zentriert ihre Zellen wie eine mit `.btn-row`. Eine `.group-row` direkt unter dem Kopf hat eine eigene Linie.
- `.table.cards-sm`: Am Telefon liegt der gelbe Strich einer `.group-row` nicht mehr auf ihrem Text. Nur Web.
- Web: Ein Kontrollkästchen oder Radioknopf ohne `.check` nimmt die Farbe von Kante statt das Blau des Browsers.
- `KanteSegmented`: Reicht der Platz nicht für alle Segmente, scrollt es wie `KanteTabBar`, mit einem Pfeil an jeder Seite, die welche verbirgt; die letzten waren mit der Maus nicht zu erreichen. `edgeColor` ist die Farbe dahinter. Nur QML.
- `KanteTabBar`: Wird sie breiter, während sie zu einem neuen Tab gleitet, zeigt sie die ersten Tabs wieder; sie blieben verborgen, obwohl alle Platz hatten. Nur QML.
- `KanteTrackTimeline`: Fehlt dem Icon-Thema das Auge, bleiben die Wörter des Knopfs gekürzt in der Namensspalte; sie liefen über die Spur und verdrängten den Namen. Nur QML.
- `.hint-card.is-row`: In `ul.feed` liegt die Zeile nicht mehr im Raster eines Feed-Eintrags, das sie zerlegte; ein ausgeschriebener Stufentext bricht um; bis 640px bekommt der Titel 11rem, die Knöpfe rutschen darunter und brechen um, wo sie nicht in eine Zeile passen. Die Zeilen werden dadurch höher: am Telefon auch mit kurzem Titel und einem Knopf, die bisher nebeneinander standen. Über 640px stehen die Knöpfe wie bisher. Nur Web.
- Web: Die aktuelle Seite eines `.pager` behält unter der Maus ihre Schriftfarbe; sie wurde creme auf Gelb (1,49:1).
- Web: `.table.diff.cards-sm`: Am Telefon verdeckt der Balken am neuen Wert dessen Beschriftung nicht mehr.
- Web: `.cover.is-missing` ohne Bild lässt seinen Titel lesbar (vorher 1,7:1): Die Fläche ist gestrichelt statt blass. Das Etikett in der Ecke verdeckt weder Titel noch Kästchen (neben einem Titel hat es bis zu zwei Zeilen); bei `.is-row` steht es darunter. Ein ausgewähltes fehlendes Album hat den ganzen Rahmen, nicht mehr mit dem Bild verblasst.
- Web, heller Modus und Kante Light: Auf `.hero-album`, `.stage`, `.tile-img` und `.strip button`, die dunkel bleiben, hatten Links und Fehlertexte die Farben des hellen Modus und waren schlecht lesbar, auf `.stage` und `.tile-img` auch gewöhnlicher Text. Kante Gold: Diese Flächen nehmen Kantes dunkle Farben, im Album-Kopf wird ein Link so von Patina zu Cyan und der Rand eines umrandeten Knopfs beim Überfahren von Gold zu Gelb.
- Web, dunkler Modus: Die übrigen Reiter von `.tabs` (4,17:1) und `.pill[data-state="failed"]` (4,27:1) haben Schrift mit mindestens 4,5:1. Kante Gold behält seine leiseren Reiter.
- Web, Kante Light: Fehlertext (`--danger-text`) hat ein eigenes Rot, hell dunkler und dunkel heller, und erreicht 4,5:1 auf Karten und Tabellenzeilen, auch unter der Maus (vorher dunkel 3,28:1, hell 4,31:1). Rote Flächen bleiben.
- Web: In einer `.bottom-nav` hebt `aria-current="true"` am `summary` „Mehr“ hervor wie den aktuellen Link.
- `KanteTechniqueMark` „nicht gehört“: das gestrichelte Kästchen steht neben dem Zeichen (in engen Tabs darüber), statt „h“, „p“ oder „sl“ durchzustreichen.
- `KanteTabStaff`: Triolen haben die Balken ihres notierten Werts und eine 3; Achteltriolen sahen wie Sechzehntel aus.

## [1.87.0] — 2026-12-23

### English

Kante shows foreign text as text: charts, messages and components no longer read markup in it or load an address from it. Take this version soon if your page or app shows names, titles or messages of others.

#### New
- `KanteLevelMeter.showLegend`: a key under the meter names the bar (average) and the tick (peak, this counts). Off by default. A tooltip says the same, and screen readers hear that the zone follows the peak: the bar could end in "too quiet" while "good" was marked. `KanteLegend` takes the markers `bar` and `tick`. QML only.
- `KanteTunerGauge.centsEnd` (read only): the right end of the cents text, at its middle height, so an app can put a "?" beside it at any size. Its x holds still while tuning. QML only.

#### Improved
- Times with tenths take the decimal point of the language: "1:23.4" in English, "1:23,4" in German. `KanteTransportBar` always wrote a comma, `KanteTrackTimeline` always a point. `locale` sets another language than the system's.

#### Fixed
- `KanteLevelMeter`, narrow: zone labels no longer overlap. Those that would are left out, the peak's zone stays; the accessible name and the tooltip then list all zones. QML only.
- `KanteLevelMeter`, right to left: the value lay over the title; they swap sides now. QML only.
- `KanteTunerGauge`: the lower brackets round the note name crossed the cents line while locking on or leaving. QML only.
- Line charts on the web show label, value and unit in the read-out as plain text; markup in them made elements.
- Components show every text as it is. Qt guessed the format, so a title, a message or a file name with an image tag in it loaded that address. `KanteUpdateCheck` takes only versions made of digits, dots and the usual suffixes, and only a date as date.
- `KanteButton`, `KanteToolButton` and the list of `KanteComboBox` no longer crash the app when a text holds an image tag; `KanteSwitch` and the placeholders of the text fields no longer load its address. They hand the text to the platform's style, which read markup in it.
- `KanteMessage` with formatted text opens only web and mail links; a link to a file or another program does nothing.
- A tile dropped into place (`Kante.settle`) glides there in Kante Gold; it went past its place, as everywhere else, though Gold has no overshoot.
- `KantePalette.version` and the head of `knust-palette.css` name the release; they said 1.15.0 since October. `palette.json` has no `meta.version` any more, and Gold's durations there are numbers in ms, like the others.
- A warning in the line under a board card's name (`.board-meta .is-warn`) has the warning colour; it was as grey as the text beside it.
- `KanteTimingHistogram`: the names of mean and target band stand above the bars, over their line, in the size of the other labels; they lay on the bars and touched the "0", which the axis says already (where zero is no bin edge, it stands above as well). The bars are lower by a row per name. QML only.
- An explanation behind a "?" (`details.help`) stays inside the window; on a phone it stuck out on the right. Needs `shrippen.js`.

#### Note
- `css/components.css` is gone, split into thirteen sheets. Who copies it takes the built `docs/v1/shrippen.css` (with variables and `base.css`) or joins the sheets in the order of `SHEETS` in `tools/build-files.sh`. Who read `meta.version` from `palette.json` takes `KantePalette.version` or the first release in `CHANGELOG.md`. The colour of the version badge there (`badges.version`) is cream now, not yellow.
- `KanteBassStaff` and `KanteTabStaff` have no `layout` and `loopParts` any more; they described a page nothing drew. `loopLayout()` takes no number of lines, `yOf()` no line.
- An app that passes HTML to a component sees it as text now. `KanteMessage.textFormat` and `KanteSectionLabel.textFormat` turn it on; the other components have no switch.
- A `QQC2` button, switch, check box or text field of the app's own still guesses the format: put a `KantePlatformText { owner: … }` into it if it shows text from outside, or an image tag can crash the app. In a list box it goes into the row (`delegate`), or take `KanteComboBox`. The styles Basic, Fusion and Material are checked, the desktop's (Breeze) is not.
- The template for landing pages allows scripts only from the page's own site and the visitor counter. A page that takes the line over moves scripts written into it to a file.

![A level meter in dark Kante: a cyan bar for the average, a cream tick for the peak in the zone GOOD, and a key below that names both](https://shrippen.github.io/Kante/shots/release-1.87-level-legend.png)
![A timing histogram in dark Kante: the names Mean +12 ms and Target +10…+30 ms stand in two rows above the bars, over their dashed lines](https://shrippen.github.io/Kante/shots/release-1.87-histogram.png)

### Deutsch

Kante zeigt fremden Text als Text: Diagramme, Nachrichten und Bausteine lesen darin keine Auszeichnung mehr und laden keine Adresse daraus. Diese Version bald übernehmen, wenn eine Seite oder App Namen, Titel oder Nachrichten anderer zeigt.

#### Neu
- `KanteLevelMeter.showLegend`: Eine Legende unter dem Pegel benennt Balken (Durchschnitt) und Strich (Spitze, sie zählt). Standardmäßig aus. Ein Tooltip sagt dasselbe, und Screenreader hören, dass sich der Bereich nach der Spitze richtet: Der Balken konnte in „zu leise“ enden, während „gut“ markiert war. `KanteLegend` kennt die Marker `bar` und `tick`. Nur QML.
- `KanteTunerGauge.centsEnd` (nur lesbar): das rechte Ende des Cent-Texts auf seiner mittleren Höhe, damit eine App in jeder Größe ein „?“ daneben setzen kann. Seine seitliche Lage bleibt beim Stimmen gleich. Nur QML.

#### Verbessert
- Zeiten mit Zehnteln nehmen das Dezimalzeichen der Sprache: auf Deutsch „1:23,4“, auf Englisch „1:23.4“. `KanteTransportBar` schrieb immer ein Komma, `KanteTrackTimeline` immer einen Punkt. `locale` stellt eine andere Sprache als die des Systems ein.

#### Behoben
- `KanteLevelMeter`, schmal: Die Bereichsnamen überlappen nicht mehr. Was überlappen würde, entfällt, der Bereich der Spitze bleibt; Screenreader-Name und Tooltip nennen dann alle Bereiche. Nur QML.
- `KanteLevelMeter`, von rechts nach links: Der Wert lag über dem Titel; jetzt tauschen sie die Seiten. Nur QML.
- `KanteTunerGauge`: Die unteren Klammerecken um den Tonnamen liefen beim Einrasten und Lösen durch die Cent-Zeile. Nur QML.
- Liniendiagramme im Web zeigen Beschriftung, Wert und Einheit im Ablesekästchen als reinen Text; Auszeichnung darin wurde zu Elementen.
- Bausteine zeigen jeden Text so, wie er ist. Qt riet das Format, darum lud ein Titel, eine Nachricht oder ein Dateiname mit einem Bild-Element darin dessen Adresse. `KanteUpdateCheck` nimmt nur Versionen aus Ziffern, Punkten und den üblichen Zusätzen und als Datum nur ein Datum.
- `KanteButton`, `KanteToolButton` und die Liste der `KanteComboBox` lassen die App nicht mehr abstürzen, wenn ein Text ein Bild-Element enthält; `KanteSwitch` und die Platzhalter der Textfelder laden dessen Adresse nicht mehr. Sie geben den Text an den Stil der Plattform weiter, und der las Auszeichnung darin.
- `KanteMessage` mit formatiertem Text öffnet nur Web- und Mail-Links; ein Link auf eine Datei oder ein anderes Programm tut nichts.
- Eine abgelegte Kachel (`Kante.settle`) gleitet in Kante Gold an ihren Platz; sie schoss wie überall sonst darüber hinaus, obwohl Gold kein Überschwingen hat.
- `KantePalette.version` und der Kopf von `knust-palette.css` nennen das Release; dort stand seit Oktober 1.15.0. `palette.json` hat kein `meta.version` mehr, und die Dauern von Gold sind dort Zahlen in ms wie die übrigen.
- Eine Warnung in der Zeile unter dem Namen einer Board-Karte (`.board-meta .is-warn`) hat die Warnfarbe; sie war so grau wie der Text daneben.
- `KanteTimingHistogram`: Die Namen von Mittel und Zielbereich stehen über den Balken an ihrer Linie, so groß wie die übrigen Beschriftungen; sie lagen auf den Balken und klebten an der „0“, die schon an der Achse steht (ist null keine Balkengrenze, steht sie mit oben). Die Balken sind um eine Zeile je Name niedriger. Nur QML.
- Eine Erklärung hinter „?“ (`details.help`) bleibt im Fenster; am Handy ragte sie rechts hinaus. Braucht `shrippen.js`.

#### Hinweis
- `css/components.css` gibt es nicht mehr, sie ist in dreizehn Stylesheets geteilt. Wer sie kopiert, nimmt das gebaute `docs/v1/shrippen.css` (mit Variablen und `base.css`) oder fügt die Stylesheets in der Reihenfolge von `SHEETS` in `tools/build-files.sh` zusammen. Wer `meta.version` aus `palette.json` las, nimmt `KantePalette.version` oder das erste Release in `CHANGELOG.md`. Die Farbe der Versionsplakette dort (`badges.version`) ist jetzt Creme statt Gelb.
- `KanteBassStaff` und `KanteTabStaff` haben kein `layout` und kein `loopParts` mehr; sie beschrieben eine Seite, die nichts zeichnete. `loopLayout()` nimmt keine Zeilenzahl, `yOf()` keine Zeile.
- Eine App, die einem Baustein HTML gibt, sieht es jetzt als Text. `KanteMessage.textFormat` und `KanteSectionLabel.textFormat` schalten es ein; die übrigen Bausteine haben keinen Schalter.
- Ein eigener `QQC2`-Knopf, -Schalter oder ein eigenes Kontroll- oder Textfeld der App rät das Format weiter: `KantePlatformText { owner: … }` hineinsetzen, wenn es Text von außen zeigt, sonst kann ein Bild-Element die App abstürzen lassen. Bei einer Auswahlliste gehört es in die Zeile (`delegate`), oder `KanteComboBox` nehmen. Geprüft sind die Stile Basic, Fusion und Material, der des Desktops (Breeze) nicht.
- Die Vorlage für Landing Pages erlaubt Skripte nur von der eigenen Seite und dem Besucherzähler. Eine Seite, die die Zeile übernimmt, legt hineingeschriebene Skripte in eine Datei.

![A level meter in dark Kante: a cyan bar for the average, a cream tick for the peak in the zone GOOD, and a key below that names both](https://shrippen.github.io/Kante/shots/release-1.87-level-legend.png)
![A timing histogram in dark Kante: the names Mean +12 ms and Target +10…+30 ms stand in two rows above the bars, over their dashed lines](https://shrippen.github.io/Kante/shots/release-1.87-histogram.png)

## [1.86.0] — 2026-12-23

### English

Kante moves: folds, menus, dialogs, themes and page changes have short transitions on the web, and the colour bar of a card runs around its cut corner. Apps get a start page of tiles, parts for a camera monitor, stripboard colours, stepped corners and a list with Kante's scroll bar. Heat grids, plans and forms open and update in a fraction of the time, and web pages load less.

#### New
- Web: transitions. Folds open their room, menus unfold, dialogs rise and fade out, tab panels come from the side of their tab, and between pages of a site the navigation stands while the rest changes. `Kante.leave(el)` and `Kante.enter(el)` let toasts and rows go and come while their neighbours glide, `Kante.wipe(change)` brings a new theme in behind a 45° edge. All of it stops with reduced motion.
- Web: the navigation shows the section being read, with a line that glides from link to link.
- `KanteStyle.corners`: apps can end Kante's cut surfaces as a pixel stair on all four corners (`Stepped`) instead of the slant (`Cut`, the default, unchanged). Two steps of `KanteStyle.cornerStep`, one on a low surface; tabs only on top. `KanteOutline` gives the outline to a shape of the app's own. QML only.
- Stepped corners reach the controls too: text fields, text area, combo, spin, date, time and search field, tag picker, segmented control, chip, `KanteMessage` and `KanteSteps`. `Cut` is unchanged. A stepped `KanteSpeechBubble` starts its tail clear of the corner stair, so a very small one is a little larger. QML only.
- `KanteCalendarGrid.sweepable`: a drag over days picks a stretch, tinted meanwhile; `daysSwept(from, to)` comes on release, the earlier day first. A tap stays a tap, a finger still scrolls the page. Off by default.
- Stripboard colours for a shooting schedule: INT/day white, EXT/day yellow, INT/night blue, EXT/night green as surfaces with two inks, as `KanteStyle.stripColor(name)`, `stripInk` and `stripInkDim`, and on the web as `data-strip` and `--strip-*`. Both inks read at 4.5:1 or more on all four in dark and light. Write INT/EXT and day/night on every strip.
- `KanteTabBar.signs`: an optional list with a Component per tab (a `KanteGear`), drawn before the label like an icon, in the tab's ink. A tab icon needs an icon theme, which Android and Windows may lack; a drawn sign does not. Give such a tab an empty label and its name in `names`.
- `KanteCommandPalette.also` and `fallback`: a command may carry `also`, extra words the search finds but never shows (the name in another language, synonyms). `fallback` (`{ id, text }`) is the only entry when a search finds nothing; Enter or a click fires `triggered(fallback.id)` and `query` keeps the typed text, e.g. for "Search for …".
- `KanteTabBar.names`: an optional list of accessible names, one per tab. A screen reader hears the name, and an icon-only tab (empty label) shows it as its tooltip. Without it a tab is named by its label, else by its icon, as before.
- `KanteTalkRound`: the talk button as a round disc over one line of words, with a mark of its own shape per state (microphone, stop square with a level ring, diamond, three bars, triangle). It shares the states, words (`titles`, `hints`, `hint`) and logic of `KanteTalkButton`; the line under the disc is what a screen reader hears.
- `KanteSpeechBubble`: a card with a tail towards who speaks (`side` Left, Right, Top or Bottom), for any content, never wider than the room it is given. The tail follows `KanteStyle.corners`. `KanteRubyText.lineWidth()` gives the width of ruby text on one line, so it grows again with its room. QML only.
- `KantePictureTile`: a selectable tile of a framed picture (2:1) with title and a small line below, an optional badge, dimmed for something closed. The frame follows `KanteStyle.corners`. QML only.
- `KantePill`: narrower than its text it ends with "…" instead of running over; `decorative` hides it from screen readers where its text is said elsewhere. QML only.
- `KantePixelSprite`: a small drawing of square dots from one string per row and a colour per letter, with an optional text for screen readers. QML only.
- Parts for Kontor (a web interface for a music collection), web only: a shelf (`.shelf`, `.shelf-board`, `.spines` with a link or button per spine, `--c`, `--w`, `--h`, `.shelf-tip`), a cover wall (`.cover-wall`, `.cover`, `.cover-cell`, `.strip-covers`), an album hero that is dark in every theme with text kept at 4.5:1 or more (`.hero-album`), lyrics lines (`.lyrics`, a `button` or a `p` per line), finds (`.finds`), a picture comparison (`.versus`), path blocks and a folder tree (`.path-blocks`, `.dirtree`). Covers are `.cover-art`.
- `KanteBento` and `KanteBentoTile`: a start page of tiles in up to three sizes, two columns on a phone, four where there is room, every cell as high as the next. A tile shows a sign, a figure, its own content, a state and a button of its own. With `arrangeable` the person moves tiles by press and hold and drag, or with Ctrl and an arrow; the app stores the order. Tiles in another look fit in too.
- `KanteBento.picking` and `KanteBentoPanel`: a start page with an arranging mode. A tap picks a tile, the next tap moves it there; the panel below gives it another size, hides it and brings hidden ones back. The app stores all of it.
- `KanteThumbBar`: the one to three most frequent actions of a page at the bottom, under the thumb, the main one yellow, each at least 56 px high.
- `KanteFalseColor`, `KanteFalseColorScale` and `KanteWaveform`: false colour over a camera picture in stops, its scale, and a waveform with a target band, for light meters. A tap or hover on a cell shows its value. The colours are the same in every theme (`KanteStyle.falseColor`).
- Parts for a camera monitor: `KanteVectorscope` (graticule with the six 75 % targets, skin line, own targets, gain and trace), `KanteWaveform.panes`, `traceSource` and `groundOpacity` (an RGB parade, an image as trace, a ground the picture shows through), `KantePageDots` (page indicator, 44 px tap areas), `KanteFrameGuide` (frame lines for an aspect ratio over a picture), `KanteOverlayButton` (a toggle over a live picture) and `KanteFalseColorLayer` (false colour by luma bands on the graphics card; its `.qsb` shader file goes with the QML files).
- `KanteStyle.exposureColor(name)` and `exposureInk(name)`: the named colours of camera makers' exposure scales (purple, blue, teal, green, darkGrey, lightGrey, pink, straw, yellow, orange, red), the same in every theme, and the ink that reads on each. `KanteFalseColorLayer` takes up to ten bands (was six; RED's video mode uses nine). `KanteFalseColorScale.entries` shows a scale of the app's own, such as a camera template's legend; `orientation: Qt.Horizontal` lays the patches side by side, for a line under a picture. `KanteMonoLayer`: a live picture in black and white from `weights` (Rec. 709 luma, or one channel), on the graphics card; its `.qsb` shader file goes with the QML files.
- `KanteLutLayer`: a live picture through a colour chain on the graphics card: sRGB or linear `decode`, a 3x3 `matrix`, `encode` to ACEScct, LogC3 (EI 800), sRGB or linear, then a 3D LUT from a strip picture (`lutSource`, `lutSize`), mixed in by `strength`. For a camera monitor: calibration to a camera's log space, then the show's look. Its `.qsb` shader file goes with the QML files.
- `KantePageDots.touchSize` and `KanteOverlayButton.minHeight` can be set, for apps with a 48 dp rule (default max(44, unit(44)), unchanged; for a 48 dp rule max(48, unit(48))).
- Controls for a camera monitor: `KanteDetentWheel` (a wheel for a few options, upright or flat, that clings to each and clicks in: drag, tap, mouse wheel or keys; `grip` sets how firmly; `grain`, `detent` and `stopped` let the app make the device tick), `KanteShutterButton` (the round button that takes a picture) and `KanteGear` (a drawn gear, for settings without an icon theme). `KanteOverlayButton.sign` shows such a sign in place of the words, which stay the name for a screen reader.
- `KanteZoomWheel`: a wheel that turns freely between two values, as the zoom ring of a lens, with numbers engraved at the marks the app names; upright or flat, by finger, mouse wheel or keys.
- `KanteComboBox`: a box made higher than usual, as for a finger, has rows as high in its list, up to max(48, unit(48)).
- `KanteTile.Tier.None`: a tile for a picture nobody judges, with a plain bar and a muted figure. Every `KanteTile` now tells a screen reader that it is a button, with its name and figure.
- `KanteVectorscope.barsShown` (default `true`): `false` hides the six 75 % targets; own `targets` stay.
- `KanteOptionTile.barColor`: a bar along the top edge, such as a state. None by default.
- `KanteTableHeader` can sort: `sortable` (and `sortable: false` per column) makes the titles buttons with hover, a focus frame, Tab, Enter and Space; `sortColumn` and `sortOrder` show an arrow on the sorted column. A click or key sends `sortRequested(column)`; the app sets the order (for example ascending, descending, none) and writes both back. Screen readers hear the title and the direction. Without `sortable` the header looks and reads as before; its titles now take mouse presses, so nothing under the header gets them.
- `KanteStyle.opaqueSurfaces` (default `false`): when `true`, the ground of dialogs, toasts, popups, menus and drawers (`dialogColor`) has alpha 1 with the same colour, so the page behind does not show through. For phone apps used in daylight. Off, nothing changes.
- `KanteShapeCanvas.captionHalo` outlines every caption in the theme's ground colour, so names and measures stay readable over cones, walls and tinted shapes. Off by default.
- `KanteEdgeGrip`: an upright strip at the edge of a window that stands for a folded column, with a symbol over the name turned along the strip. A click, Enter or Space asks to open the column; the app owns the state. It has a focus frame, a tooltip and a screen-reader description.
- `KanteScaleBar`: a bar with end ticks and its length ("0,5 m") for a plan. It takes the pixels per metre, picks the longest round length that fits a target width and writes it in the locale's decimal separator.
- `KanteSteps.reached` and `celebrate(index, text, author)`: steps met in any order look done, and one step can pulse once with a word from a character in a small card laid over what lies under them (it takes no room) (no pulse when motion is off). `KanteBanner.slim`: a one-line banner without stripes, with an optional link (`linkText`, `linkActivated`), for a state that is no fault such as a demo. Unused, nothing changes.
- `KanteSteps.orientation: Qt.Vertical`: steps one below the other for a narrow column, with the bar at the left edge and every label beside its sign, wrapping. Horizontal stays the default and is unchanged.
- `KanteHatch`: diagonal lines on a plain ground for a share that is not data (the open rest, "unknown", "not available"), as the web's `i.rest`. Colour from a role, stripe and gap from the new line token `--line-hatch` (`KanteStyle.hatchStep`, 6 px). `KanteLegend` draws it as a key too.
- `KanteHoverTip`: a tooltip for any item (an area of a chart, a point on a map, a word), on hover and on keyboard focus. In the Kante style the card with the cut corner and the focus bar, elsewhere the platform's tooltip.
- `KanteCanvas`: a `Canvas` that repaints itself when the kind, light or dark or a role colour changes.
- `KanteStyle.stageLabelColor(name)`: the colour labels of the dark theme for surfaces that are dark in every theme (`stageColor`), where the light theme's `labelColor` is too dark.
- `KanteChoiceText`: a sentence with words that cycle through options when tapped (a cloze), with Tab, Enter and Space, underlined choices, a tooltip with the options and wrapping like text.
- `KanteLegend.marker`: `"fill"` (as before), `"ring"`, `"line"` or `"hatch"` per legend or per item, so a legend can tell a ring from a filled point.
- `KanteBarChart.goalColor` and `goalLabel`: the goal line can take another colour, such as grey, and carry its name ("Ziel 5 min") above its right end. Without them nothing changes.
- `KanteOptionTile.media`: a slot for extra content, such as preview pictures, shown above the tile's name and hint. The tile keeps its own label and hint styling, so an app no longer replaces `contentItem` to add pictures. Without it the tile is unchanged.
- `KanteTrackTimeline` can pick a marker: a click on it, or Enter on the one under the playhead, picks it; the app marks it and it is drawn larger in a focus frame. Left and Right then step it (`markerStepped`, Shift reported) instead of seeking; Escape or a click beside the markers drops it.
- `KanteListView`: a `ListView` with Kante's scroll bar at its right edge. The desktop style draws its own bar over the right edge of the rows, hiding frames, figures and trailing items; here the bar has a gutter while there is something to scroll, and `rowWidth` gives delegates the width left (`width: ListView.view.rowWidth`). An existing list swaps the type, drops its attached scroll bar and sizes its rows by `rowWidth`. `KanteScrollBar`, the bar of `KanteScrollArea`, is now a component of its own.
- `KantePath` as a way: `connected` joins the bars of the nodes into one line; an entry can be a card with `badge`, `image` and `actions` (buttons, `actionTriggered(index, id)`); entries with `folded: true` hide behind one toggle row (`foldedText` while closed, `foldedOpenText` while open, `foldedOpen`) that stays in place, keeps focus and tells a screen reader that it expands and whether it is open (not on Qt 6.10). Without these it draws as before.
- `KanteBassStaff.alignTo` and `KanteTabStaff.alignTo`: notation over tablature on one grid. Each names the other; bar lines, notes and the position line then stand above each other instead of a few notes apart.
- `KanteTunerGauge`: the note name grows into the free room, up to four times (`maxNameGrow`), so it reads from where the player stands.
- `KanteLevelMeter` names the zone ("too loud") once, under the track, not in the read-out as well.

#### Improved
- Web: the colour bar of cards, notes, dialogs and link tiles runs on around the cut corner, and cards glow faintly in its colour. Section headings have a short bar under them, the head of a landing page fine 45° lines, and its title is cut open once at load.
- Apps: the bar of a `KanteCard` (dialogs, notes, toasts, status lights) runs on down the cut corner, as on the web, and the cyan stripe of a `KanteListRow` grows in under the pointer.
- Web: small answers. The copy button shows a tick, the table row under the pointer gets a cyan stripe, a progress bar glides to its value, a field with a new error nudges once, and charts draw themselves when they come into view.
- Apps: Kante's built-in texts (labels, placeholders, screen-reader words) are now English and translatable with `qsTr()`; German ships as `qml/Kante/i18n/kante_de.qm`. Without it loaded they appear in English: install a `QTranslator` for it (README, "Words and translations"), and copy `i18n/` with the module. Texts an app sets itself stay; a Plasma widget, which cannot load a translator, sets them with `i18n()`. `KanteBassStaff.pitchName` says B, ♯ and ♭ instead of H, is and es. New: `KanteDateField.previousMonthText` / `nextMonthText`, `spaceHint` of the talk buttons.
- `KanteHeatGrid` draws its cells in one canvas instead of about seven items per cell, and keeps one item for the focus and one for the hover tooltip; screen readers hear a row at a time (an item per row with the role `Row`, named with its cells), as in `KanteCalendarHeatmap`, plus the focused cell. A grid of 25 rows and 40 columns has 178 items instead of 7197, takes about 43 ms to create instead of 300 and about 12 ms for new `cells` instead of 80 (measured on a loaded machine). Look, keys, tooltips, clicks and accessible names stay. `cellAt` still gives every cell an item to hang a mark on; `cellRect`, `levelAt`, `lookOf` and `rowSummary` are new.
- `KanteShapeCanvas` draws and updates faster. The grid draws only the lines in view, and a new plan reuses the caption items instead of building them again. With 610 shapes and 272 captions a frame takes 9 ms instead of 15 ms while panning, 12 ms instead of 18 ms while zooming, 15 ms instead of 22 ms while a plan plays and 14 ms instead of 52 ms for a new plan (measured under Xvfb, before the scene graph entry below). A caption item that has no caption is hidden and kept for the next plan.
- `KanteScope` with `shallow` sweeps a disabled target only once it has stayed disabled for `disabledDelay` (400 ms), not at once: Kirigami disables a page while it slides in, and dressing every item of it held back the first frame. `KanteWindowScope.shallow` makes its content scope shallow too, for apps whose pages carry a `KanteScope` of their own. In Klappe Companion the first frame after a push comes after 0.62 s instead of 2.2 s on a Pixel 4 and 121 ms instead of 556 ms on the desktop. A disabled item inside an enabled page is then dressed only by a non-shallow scope above it.
- Web: endless animations (marching stripes on busy buttons, banners and progress bars, the skeleton shimmer, Kante Gold's sheen and the running light) now run on the graphics card instead of repainting in every frame: each cost up to a tenth of a processor core in the browser, now almost nothing. They look the same. `KanteHazard` and `KanteBanner` in apps move their stripes as one, which cuts their processor time by 35 to 60 percent. The README explains how an app compiles Kante ahead of time, so its first start after an install or update is faster.
- `KanteShapeCanvas` draws in Qt's scene graph and needs Qt 6.11: panning a plan of 610 shapes costs a tenth of before (19.5 → 1.5 ms a frame), a zoom 17 → 10 ms, a changed shape 21 → 5 ms. A changed shape must now be a new object; one changed in place and handed in again is not drawn anew. Edges are smoothed a little differently.
- `KanteDateField` and `KanteTimeField` build their popup when it first opens, not with the field: a form with date and time fields opens several times faster (a date field 10 ms → 1 ms). `KanteCalendarHeatmap` counts its days instead of creating a date object for each: half a year opens in 8 ms instead of 17, five years in 69 ms instead of 174. `KanteCalendarGrid` builds dots and bars only on the days that have them. All look and behave as before; the heatmap's `cells` entries hold `year`, `month` (0 to 11) and `day` instead of `date`.
- Pages with many `KanteTile` or `KanteProgressBar` open faster: warning stripes and focus brackets are made when they show, not with every tile and bar. A tile takes half the time to create, a wide progress bar about a tenth.
- Web: the chart read-out follows the pointer with a tenth of the work on long lines (1.4 ms a move → 0.1 ms with 9000 points), and pages with typewriter labels load without a layout per label.
- Web: pages load less. `shrippen.css` is served without its comments (57 KB → 37 KB gzipped; the commented sources stay in `css/` and `tokens/`), and the offline fonts come as WOFF2 (960 KB → 118 KB for the four files; the TTF files stay as the fallback; Rajdhani as WOFF2 has no Devanagari). The line under the navigation that shows the scroll position no longer costs a layout per frame.
- `KanteHeatGrid`, `KanteSongMap` and `KanteSearchCombo` scroll with Kante's bar instead of the platform style's: always in sight while there is more to see, the handle drags, a click on the track pages. A song map that scrolls is a few pixels higher; rows of the search list end before the bar.

#### Fixed
- Web: tabs that wrap into rows on a narrow screen mark only the selected tab; the yellow surface spanned every row.
- Web: on tablets and small laptops the last menu entries and the language switch of a landing page were cut off when the menu did not fit; it now scrolls in its row, and the switch stays in view. On phones long paths and addresses wrap instead of being cut.
- A disabled `KanteTile` and a disabled step of `KanteSteps` ignore the screen reader's press action. The badge of a `KantePath` node is read once. QML only.
- An unpicked field of `KanteLevelPicker`, the dots of `KanteLevelDots` and the rest of a `KanteProgressBar` have an edge that reads at 3:1 (`KanteStyle.controlFrameColor`); before, they stood out at 1.4:1 or less and were hard to see in daylight. In System the keyboard focus reads at 3:1 as well (Breeze Light had 2.2:1).
- A `KanteCard` in a `KanteScrollArea` no longer draws over what lies below the area when the renderer ignores the clip of a Shape: the card draws its Shape as a layer on the software renderer.
- `KanteDialog`: the buttons keep the dialog's padding below them also where the platform's button box sets a vertical padding of its own (Material, on Android); they stood on the lower edge.
- `KanteTile`: its height follows the width a grid gives it; before, the caption lay over the picture of a stretched tile. An app that added the missing part itself (`implicitHeight + (width - implicitWidth) / stageAspect`) must now use `implicitHeight` alone.
- `KanteUpdateCheck`: a failed request counts for the `interval` too. Before, the app asked again every hour and at every start while `versions.json` could not be reached. A newer version already known stays available meanwhile.
- The bar of a `KanteCard` without a cut corner (System) ends with the card; it stood out by 4 px on the right.
- Labels in capitals write "Größe" as "GRÖSSE", not "GRÖßE", which looked like "GRÖBE" in Kante's fonts. `KanteStyle.caps(text, font)` does it for section labels, buttons, tabs, headings, dialogs and the other components that draw capitals; screen readers keep the original text.
- `KanteSearchCombo` opens its list on the current entry, not the first (with `keepText: false`, as in `KanteTagPicker`, there is none: the first row). Enter right after opening no longer changes the value to the first entry. Typing still starts at the first match.
- `KanteListRow`: a marker or trailing item higher than the row stuck out over its neighbours; the row is now as high as the item. `KanteSwitch`: a label longer than its room was cut with "…"; now it wraps.
- `KanteScatterChart` loads on Qt 6.10 again: a name in it is a reserved word there. QML only.

#### Note
- `KanteLineChart.decimalsOf` and `niceStepBelow`, `axisOf`, `ticksOf`, `tickItems` of `KanteScatterChart` are gone; they were helpers of the charts and never described. `KanteAxisMath` has them.
- Apps that move to 1.86: built-in texts are English until the app loads `kante_de.qm`; `KanteShapeCanvas` needs Qt 6.11 and redraws a shape only when it is a new object; an app that corrected the height of a `KanteTile` itself uses `implicitHeight` alone; the entries of `KanteCalendarHeatmap.cells` hold `year`, `month` (0 to 11) and `day` instead of `date`.

![Two cards in dark Kante: a cyan and an orange bar along the top edge run on down the cut corner, above them a heading with a short yellow bar](https://shrippen.github.io/Kante/shots/release-1.86-card-bar.png)
![A start page of tiles in dark Kante: a large tile with bars of a week, a wide one with an orange bar and two small ones](https://shrippen.github.io/Kante/shots/release-1.86-bento.png)
![A card, a button, a text field and a segmented control, above with cut corners, below with stepped ones](https://shrippen.github.io/Kante/shots/release-1.86-corners.png)
![A song map and a heat grid in dark Kante, each with Kante's flat scroll bar below](https://shrippen.github.io/Kante/shots/release-1.86-scroll-bars.png)

### Deutsch

Kante bewegt sich: Aufklapper, Menüs, Dialoge, Themen und Seitenwechsel haben im Web kurze Übergänge, und die Farbleiste einer Karte läuft um ihre geschnittene Ecke. Apps bekommen eine Startseite aus Kacheln, Bausteine für einen Kamera-Monitor, Streifenfarben für Drehpläne, gestufte Ecken und eine Liste mit Kantes Scrollleiste. Heatmaps, Pläne und Formulare öffnen und aktualisieren in einem Bruchteil der Zeit, und Webseiten laden weniger.

#### Neu
- Web: Übergänge. Aufklapper öffnen ihren Platz, Menüs klappen aus, Dialoge heben sich herein und blenden aus, Reiterinhalte kommen von der Seite ihres Reiters, und zwischen den Seiten einer Website bleibt die Navigation stehen, während der Rest wechselt. `Kante.leave(el)` und `Kante.enter(el)` lassen Meldungen und Zeilen gehen und kommen, während die Nachbarn nachrücken; `Kante.wipe(change)` zieht ein neues Thema hinter einer 45°-Kante herein. Mit reduzierter Bewegung steht alles still.
- Web: Die Navigation zeigt den Abschnitt, der gerade gelesen wird, mit einem Strich, der von Link zu Link gleitet.
- `KanteStyle.corners`: Apps können Kantes geschnittene Flächen an allen vier Ecken als Pixeltreppe enden lassen (`Stepped`) statt als Schräge (`Cut`, Vorgabe, unverändert). Zwei Stufen von `KanteStyle.cornerStep`, auf niedrigen Flächen eine; Reiter nur oben. `KanteOutline` gibt die Kontur an eigene Formen der App. Nur QML.
- Die Pixeltreppe gilt jetzt auch für die Bedienelemente: Textfelder, Textbereich, Auswahl-, Zahlen-, Datums-, Zeit- und Suchfeld, Tag-Auswahl, Segmentschalter, Chip, `KanteMessage` und `KanteSteps`. `Cut` bleibt unverändert. Eine `KanteSpeechBubble` mit Treppen setzt den Zipfel deutlich hinter die Ecktreppe, eine sehr kleine wird dadurch etwas größer. Nur QML.
- `KanteTalkRound`: der Sprechknopf als runde Scheibe über einer Zeile Text, mit einem Zeichen eigener Form je Zustand (Mikrofon, Stoppquadrat mit Pegelring, Raute, drei Balken, Dreieck). Er teilt Zustände, Wörter (`titles`, `hints`, `hint`) und Logik mit `KanteTalkButton`; die Zeile unter der Scheibe ist, was ein Screenreader liest.
- `KanteSpeechBubble`: eine Karte mit Zipfel zum Sprecher (`side` Left, Right, Top oder Bottom), für beliebigen Inhalt, nie breiter als der Platz, den sie bekommt. Der Zipfel folgt `KanteStyle.corners`. `KanteRubyText.lineWidth()` nennt die Breite von Rubytext in einer Zeile, damit er mit dem Platz wieder wächst. Nur QML.
- `KantePictureTile`: eine wählbare Kachel aus gerahmtem Bild (2:1) mit Titel und kleiner Zeile darunter, auf Wunsch mit Marke, gedimmt für Geschlossenes. Der Rahmen folgt `KanteStyle.corners`. Nur QML.
- `KantePill`: schmaler als ihr Text endet sie mit „…“ statt überzulaufen; `decorative` verbirgt sie vor Screenreadern, wo ihr Text schon gesagt wird. Nur QML.
- `KantePixelSprite`: eine kleine Zeichnung aus quadratischen Punkten, aus einer Zeichenkette je Zeile und einer Farbe je Buchstabe, auf Wunsch mit Text für Screenreader. Nur QML.
- `KanteCalendarGrid.sweepable`: Ziehen über Tage wählt einen Zeitraum, solange getönt; `daysSwept(from, to)` kommt beim Loslassen, der frühere Tag zuerst. Ein Tipp bleibt ein Tipp, ein Finger scrollt weiter die Seite. Ohne Angabe aus.
- Streifenfarben für den Drehplan: INT/Tag Weiß, EXT/Tag Gelb, INT/Nacht Blau, EXT/Nacht Grün als Flächen mit zwei Tinten, als `KanteStyle.stripColor(name)`, `stripInk` und `stripInkDim`, im Web als `data-strip` und `--strip-*`. Beide Tinten haben auf allen vier in Dunkel und Hell mindestens 4,5:1. INT/EXT und Tag/Nacht stehen auf jedem Streifen.
- `KanteTabBar.signs`: eine optionale Liste mit einer Component je Tab (etwa `KanteGear`), die vor der Beschriftung wie ein Symbol in der Tinte des Tabs gezeichnet wird. Ein Tab-Symbol braucht ein Icon-Theme, das Android und Windows nicht haben müssen; ein gezeichnetes Zeichen nicht. Ein solcher Tab bekommt eine leere Beschriftung und seinen Namen in `names`.
- `KanteCommandPalette.also` und `fallback`: ein Befehl kann `also` tragen, zusätzliche Suchwörter, die die Suche findet, aber nie zeigt (der Name in einer anderen Sprache, Synonyme). `fallback` (`{ id, text }`) ist der einzige Eintrag, wenn eine Suche nichts findet; Enter oder Klick löst `triggered(fallback.id)` aus, und `query` behält den getippten Text, etwa für „Suche nach …“.
- `KanteTabBar.names`: eine optionale Liste barrierefreier Namen, einer je Tab. Ein Screenreader liest den Namen, und ein Tab nur mit Symbol (leere Beschriftung) zeigt ihn als Tooltip. Ohne sie heißt ein Tab wie bisher nach seiner Beschriftung, sonst nach seinem Symbol.
- Bausteine für Kontor (eine Weboberfläche für eine Musiksammlung), nur Web: ein Regal (`.shelf`, `.shelf-board`, `.spines` mit einem Link oder Knopf je Rücken, `--c`, `--w`, `--h`, `.shelf-tip`), eine Coverwand (`.cover-wall`, `.cover`, `.cover-cell`, `.strip-covers`), ein Albumkopf, der in jedem Theme dunkel bleibt und dessen Text mindestens 4,5:1 hält (`.hero-album`), Lyrics-Zeilen (`.lyrics`, je Zeile ein `button` oder ein `p`), Befunde (`.finds`), ein Bildvergleich (`.versus`), Pfadblöcke und ein Ordnerbaum (`.path-blocks`, `.dirtree`). Cover sind `.cover-art`.
- `KanteBento` und `KanteBentoTile`: eine Startseite aus Kacheln in bis zu drei Größen, zwei Spalten auf dem Handy, vier, wo Platz ist, jede Zelle so hoch wie die nächste. Eine Kachel zeigt ein Zeichen, eine Zahl, eigenen Inhalt, einen Zustand und einen eigenen Knopf. Mit `arrangeable` verschiebt man Kacheln durch langes Drücken und Ziehen oder mit Strg und einer Pfeiltaste; die App speichert die Reihenfolge. Kacheln in einem anderen Stil passen auch hinein.
- `KanteBento.picking` und `KanteBentoPanel`: eine Startseite mit einem Modus zum Anordnen. Ein Tipp wählt eine Kachel, der nächste setzt sie dorthin; die Leiste darunter gibt ihr eine andere Größe, blendet sie aus und holt ausgeblendete zurück. Die App speichert alles.
- `KanteThumbBar`: die ein bis drei häufigsten Aktionen einer Seite unten, unter dem Daumen, die Hauptaktion gelb, jede mindestens 56 px hoch.
- `KanteFalseColor`, `KanteFalseColorScale` und `KanteWaveform`: Falschfarbe über einem Kamerabild in Blenden, ihre Skala und eine Waveform mit Zielband, für Lichtmesser. Ein Tipp oder Hover auf ein Feld zeigt seinen Wert. Die Farben sind in jedem Thema gleich (`KanteStyle.falseColor`).
- Bausteine für einen Kamera-Monitor: `KanteVectorscope` (Raster mit den sechs 75-%-Zielen, Hautlinie, eigene Ziele, Verstärkung und Spur), `KanteWaveform.panes`, `traceSource` und `groundOpacity` (ein RGB-Parade, ein Bild als Spur, ein Grund, durch den das Bild scheint), `KantePageDots` (Seitenanzeige, 44 px große Tippflächen), `KanteFrameGuide` (Rahmenlinien für ein Seitenverhältnis über einem Bild), `KanteOverlayButton` (ein Schalter über einem Live-Bild) und `KanteFalseColorLayer` (Falschfarbe nach Helligkeitsbändern auf der Grafikkarte; ihre `.qsb`-Shaderdatei gehört zu den QML-Dateien).
- `KanteStyle.exposureColor(name)` und `exposureInk(name)`: die benannten Farben der Belichtungsskalen von Kameraherstellern (purple, blue, teal, green, darkGrey, lightGrey, pink, straw, yellow, orange, red), in jedem Theme gleich, und die Schriftfarbe, die darauf lesbar ist. `KanteFalseColorLayer` nimmt bis zu zehn Bänder (vorher sechs; REDs Videomodus braucht neun). `KanteFalseColorScale.entries` zeigt eine eigene Skala der App, etwa die Legende einer Kamera-Vorlage; `orientation: Qt.Horizontal` legt die Felder nebeneinander, für eine Zeile unter einem Bild. `KanteMonoLayer`: ein Live-Bild in Schwarzweiß aus `weights` (Rec.-709-Luma oder ein Kanal) auf der Grafikkarte; ihre `.qsb`-Shaderdatei gehört zu den QML-Dateien.
- `KanteLutLayer`: ein Livebild durch eine Farbkette auf der Grafikkarte: `decode` von sRGB oder linear, eine 3x3-`matrix`, `encode` nach ACEScct, LogC3 (EI 800), sRGB oder linear, dann eine 3D-LUT aus einem Streifenbild (`lutSource`, `lutSize`), über `strength` beigemischt. Für einen Kamera-Monitor: Kalibrierung auf den Log-Raum einer Kamera, dann der Look der Produktion. Seine `.qsb`-Shaderdatei gehört zu den QML-Dateien.
- `KantePageDots.touchSize` und `KanteOverlayButton.minHeight` lassen sich setzen, für Apps mit einer 48-dp-Regel (Standard max(44, unit(44)), unverändert; für eine 48-dp-Regel max(48, unit(48))).
- Bedienteile für einen Kamera-Monitor: `KanteDetentWheel` (ein Rad für wenige Optionen, stehend oder liegend, das an jeder haftet und einrastet: ziehen, antippen, Mausrad oder Tasten; `grip` stellt ein, wie fest; über `grain`, `detent` und `stopped` lässt die App das Gerät ticken), `KanteShutterButton` (der runde Knopf, der ein Bild aufnimmt) und `KanteGear` (ein gezeichnetes Zahnrad, für Einstellungen ohne Icon-Thema). `KanteOverlayButton.sign` zeigt ein solches Zeichen statt der Wörter; sie bleiben der Name für einen Screenreader.
- `KanteZoomWheel`: ein Rad, das sich zwischen zwei Werten frei dreht wie der Zoomring eines Objektivs, mit Zahlen an den Marken, die die App nennt; stehend oder liegend, mit Finger, Mausrad oder Tasten.
- `KanteComboBox`: Ist das Feld höher als üblich, etwa für den Finger, sind die Zeilen seiner Liste genauso hoch, höchstens max(48, unit(48)).
- `KanteTile.Tier.None`: eine Kachel für ein Bild ohne Urteil, mit schlichter Leiste und gedämpfter Figur. Jede `KanteTile` meldet sich beim Screenreader jetzt als Knopf mit Name und Figur.
- `KanteVectorscope.barsShown` (Standard `true`): `false` blendet die sechs 75-%-Ziele aus; eigene `targets` bleiben.
- `KanteOptionTile.barColor`: ein Balken an der Oberkante, etwa für einen Zustand. Standard: keiner.
- `KanteTableHeader` kann sortieren: `sortable` (und `sortable: false` je Spalte) macht die Titel zu Knöpfen mit Hover, Fokusrahmen, Tab, Enter und Leertaste; `sortColumn` und `sortOrder` zeigen einen Pfeil an der sortierten Spalte. Ein Klick oder eine Taste sendet `sortRequested(column)`; die App legt die Reihenfolge fest (etwa aufsteigend, absteigend, keine) und schreibt beides zurück. Screenreader hören Titel und Richtung. Ohne `sortable` sieht der Kopf aus und liest sich wie bisher; seine Titel nehmen jetzt Mausdrücke an, darunter liegende Flächen bekommen sie nicht mehr.
- `KanteStyle.opaqueSurfaces` (Standard: `false`): bei `true` hat der Grund von Dialogen, Toasts, Popups, Menüs und Schubladen (`dialogColor`) Alpha 1 bei gleicher Farbe, die Seite dahinter scheint nicht durch. Für Handy-Apps bei Tageslicht. Aus ändert sich nichts.
- `KanteShapeCanvas.captionHalo` umrandet jede Beschriftung in der Grundfarbe des Themes, damit Namen und Maße über Kegeln, Wänden und getönten Formen lesbar bleiben. Standard: aus.
- `KanteEdgeGrip`: ein senkrechter Streifen am Fensterrand, der für eine eingeklappte Spalte steht, mit einem Symbol über dem Namen, der entlang des Streifens gedreht ist. Ein Klick, Enter oder Leertaste bittet darum, die Spalte zu öffnen; den Zustand führt die App. Er hat einen Fokusrahmen, einen Tooltip und eine Beschreibung für Screenreader.
- `KanteScaleBar`: eine Leiste mit Endstrichen und ihrer Länge („0,5 m“) für einen Plan. Sie nimmt die Pixel je Meter, wählt die längste runde Länge, die in eine Zielbreite passt, und schreibt sie mit dem Dezimaltrennzeichen der Sprache.
- `KanteSteps.reached` und `celebrate(index, text, author)`: Schritte, die in beliebiger Reihenfolge erreicht werden, sehen erledigt aus, und ein Schritt kann einmal pulsieren, mit einem Wort einer Figur in einer kleinen Karte über dem, was unter ihnen liegt (sie braucht keinen Platz) (ohne Bewegung kein Puls). `KanteBanner.slim`: ein einzeiliges Banner ohne Streifen mit optionalem Link (`linkText`, `linkActivated`) für einen Zustand ohne Fehler, etwa eine Demo. Ohne diese Angaben ändert sich nichts.
- `KanteSteps.orientation: Qt.Vertical`: Schritte untereinander für eine schmale Spalte, mit dem Balken am linken Rand und jeder Beschriftung neben ihrem Zeichen, umbrochen. Waagerecht bleibt Standard und unverändert.
- `KanteHatch`: Schrägstriche auf einem einfarbigen Grund für einen Anteil, der keine Daten sind (der offene Rest, „unbekannt“, „nicht verfügbar“), wie das `i.rest` im Web. Farbe aus einer Rolle, Strich und Lücke aus dem neuen Linienwert `--line-hatch` (`KanteStyle.hatchStep`, 6 px). `KanteLegend` zeichnet es auch als Schlüssel.
- `KanteHoverTip`: ein Tooltip für jedes Element (eine Fläche in einem Diagramm, ein Punkt auf einer Karte, ein Wort), beim Darüberfahren und bei Tastaturfokus. Im Kante-Stil die Karte mit abgeschnittener Ecke und Fokusleiste, sonst der Tooltip der Plattform.
- `KanteCanvas`: ein `Canvas`, der sich neu zeichnet, wenn sich Art, Hell oder Dunkel oder eine Rollenfarbe ändert.
- `KanteStyle.stageLabelColor(name)`: die Farbetiketten des dunklen Themes für Flächen, die in jedem Theme dunkel sind (`stageColor`), wo `labelColor` des hellen Themes zu dunkel ist.
- `KanteChoiceText`: ein Satz mit Wörtern, die beim Antippen durch Optionen wechseln (ein Lückentext), mit Tab, Enter und Leertaste, unterstrichenen Auswahlwörtern, einem Tooltip mit den Optionen und Umbruch wie bei Text.
- `KanteLegend.marker`: `"fill"` (wie bisher), `"ring"`, `"line"` oder `"hatch"` je Legende oder je Eintrag, damit eine Legende einen Ring von einem gefüllten Punkt unterscheiden kann.
- `KanteBarChart.goalColor` und `goalLabel`: Die Ziellinie kann eine andere Farbe haben, etwa Grau, und trägt ihren Namen („Ziel 5 min“) über dem rechten Ende. Ohne beides ändert sich nichts.
- `KanteOptionTile.media`: ein Platz für zusätzliche Inhalte, etwa Vorschaubilder, über Name und Hinweis der Kachel. Die Kachel behält ihre Schrift und Gestaltung für Name und Hinweis; eine App muss dafür nicht mehr `contentItem` ersetzen. Ohne `media` bleibt die Kachel wie bisher.
- `KanteTrackTimeline` kann einen Marker wählen: ein Klick darauf oder Enter auf dem unter der Abspielposition wählt ihn; die App markiert ihn, er erscheint größer im Fokusrahmen. Links und Rechts rücken ihn dann (`markerStepped`, mit Umschalt), statt zu suchen; Escape oder ein Klick neben die Marker hebt die Wahl auf.
- `KanteListView`: eine `ListView` mit Kantes Scrollleiste am rechten Rand. Der Desktop-Stil legt seine eigene Leiste über den rechten Rand der Zeilen und verdeckt Rahmen, Zahlen und Elemente am Zeilenende; hier hat die Leiste eine Gasse, solange es etwas zu scrollen gibt, und `rowWidth` gibt den Delegates die verbleibende Breite (`width: ListView.view.rowWidth`). Eine bestehende Liste tauscht den Typ, entfernt ihre angehängte Scrollleiste und gibt ihren Zeilen die Breite `rowWidth`. `KanteScrollBar`, die Leiste von `KanteScrollArea`, ist nun eine eigene Komponente.
- `KantePath` als Weg: `connected` verbindet die Balken der Knoten zu einer Linie; ein Eintrag kann eine Karte sein mit `badge`, `image` und `actions` (Schaltflächen, `actionTriggered(index, id)`); Einträge mit `folded: true` verbergen sich hinter einer Umschaltzeile (`foldedText` zugeklappt, `foldedOpenText` aufgeklappt, `foldedOpen`), die an ihrer Stelle bleibt, den Fokus behält und einem Screenreader sagt, dass sie sich aufklappt und ob sie offen ist (nicht mit Qt 6.10). Ohne das zeichnet er wie bisher.
- `KanteBassStaff.alignTo` und `KanteTabStaff.alignTo`: Noten über Tabulatur im selben Raster. Jedes nennt das andere; Taktstriche, Noten und Positionslinie stehen dann übereinander statt versetzt.
- `KanteTunerGauge`: Der Tonname wächst in den freien Platz, bis zum Vierfachen (`maxNameGrow`), und ist auch mit dem Instrument in der Hand lesbar.
- `KanteLevelMeter` nennt den Bereich („zu laut“) einmal, unter der Skala, nicht auch noch neben dem Wert.

#### Verbessert
- Web: Die Farbleiste von Karten, Hinweisen, Dialogen und Linkkacheln läuft um die geschnittene Ecke weiter, und Karten schimmern schwach in ihrer Farbe. Abschnittsüberschriften haben einen kurzen Strich darunter, der Kopf einer Landing Page feine 45°-Linien, und ihr Titel wird beim Laden einmal aufgeschnitten.
- Apps: Die Leiste einer `KanteCard` (Dialoge, Hinweise, Meldungen, Statusanzeigen) läuft an der geschnittenen Ecke weiter, wie im Web, und der türkise Strich einer `KanteListRow` wächst unter dem Zeiger herein.
- Web: Kleine Rückmeldungen. Der Kopierknopf zeigt einen Haken, die Tabellenzeile unter dem Zeiger bekommt einen türkisen Strich, ein Fortschrittsbalken gleitet zu seinem Wert, ein Feld mit neuem Fehler ruckt einmal, und Diagramme zeichnen sich, wenn sie ins Bild kommen.
- Apps: Kantes eingebaute Texte (Beschriftungen, Platzhalter, Wörter für Screenreader) sind jetzt englisch und mit `qsTr()` übersetzbar; Deutsch liegt als `qml/Kante/i18n/kante_de.qm` bei. Ohne sie erscheinen sie englisch: die App lädt die Datei mit einem `QTranslator` (README, „Words and translations“) und kopiert `i18n/` mit dem Modul. Selbst gesetzte Texte bleiben; ein Plasma-Widget, das keinen Übersetzer laden kann, setzt sie mit `i18n()`. `KanteBassStaff.pitchName` sagt ohne Übersetzung B, ♯ und ♭ statt H, is und es. Neu: `KanteDateField.previousMonthText` / `nextMonthText`, `spaceHint` der Sprechknöpfe.
- `KanteHeatGrid` zeichnet seine Zellen in einem Canvas statt in rund sieben Items je Zelle und hält ein Item für den Fokus und eines für den Hover-Tooltip; Screenreader hören eine Zeile nach der anderen (ein Item je Zeile mit der Rolle `Row`, benannt mit den Namen ihrer Zellen), wie bei `KanteCalendarHeatmap`, dazu die fokussierte Zelle. Ein Raster aus 25 Zeilen und 40 Spalten hat 178 statt 7197 Items, braucht zum Anlegen etwa 43 statt 300 ms und für neue `cells` etwa 12 statt 80 ms (auf einem ausgelasteten Rechner gemessen). Aussehen, Tasten, Tooltips, Klicks und zugängliche Namen bleiben. `cellAt` liefert weiter für jede Zelle ein Item, an das sich eine Markierung hängen lässt; `cellRect`, `levelAt`, `lookOf` und `rowSummary` sind neu.
- `KanteShapeCanvas` zeichnet und aktualisiert schneller. Das Gitter zeichnet nur die Linien im Sichtbereich, und ein neuer Plan nimmt die Beschriftungs-Items wieder, statt sie neu zu bauen. Mit 610 Formen und 272 Beschriftungen braucht ein Frame beim Verschieben 9 ms statt 15 ms, beim Zoomen 12 ms statt 18 ms, während ein Plan abgespielt wird 15 ms statt 22 ms und für einen neuen Plan 14 ms statt 52 ms (gemessen unter Xvfb, vor dem Eintrag zum Scene Graph unten). Ein Beschriftungs-Item ohne Beschriftung wird versteckt und für den nächsten Plan behalten.
- `KanteScope` mit `shallow` geht ein deaktiviertes Ziel erst durch, wenn es `disabledDelay` (400 ms) lang deaktiviert blieb, nicht sofort: Kirigami deaktiviert eine Seite, solange sie hereingleitet, und jedes ihrer Items einzukleiden hielt das erste Bild auf. `KanteWindowScope.shallow` macht auch dessen Inhalts-Scope flach, für Apps, deren Seiten ein eigenes `KanteScope` tragen. In Klappe Companion erscheint das erste Bild nach einem Push nach 0,62 s statt 2,2 s auf einem Pixel 4 und nach 121 ms statt 556 ms auf dem Desktop. Ein deaktiviertes Item in einer aktivierten Seite kleidet dann nur noch ein nicht flacher Scope darüber ein.
- Web: Dauer-Animationen (laufende Streifen auf beschäftigten Buttons, Bannern und Fortschrittsbalken, der Schimmer des Skeletts, der Glanz von Kante Gold und das Lauflicht) laufen jetzt auf der Grafikkarte, statt jedes Bild neu zu malen: jede kostete im Browser bis zu einem Zehntel eines Prozessorkerns, jetzt fast nichts. Sie sehen gleich aus. `KanteHazard` und `KanteBanner` in Apps verschieben ihre Streifen als Ganzes, das spart 35 bis 60 Prozent Prozessorzeit. Die README erklärt, wie eine App Kante vorab kompiliert, damit der erste Start nach Installation oder Update schneller ist.
- `KanteShapeCanvas` zeichnet im Scene Graph von Qt und braucht Qt 6.11: ein Schwenk über einen Plan mit 610 Formen kostet ein Zehntel (19,5 → 1,5 ms je Bild), ein Zoom 17 → 10 ms, eine geänderte Form 21 → 5 ms. Eine geänderte Form muss jetzt ein neues Objekt sein; eine an Ort und Stelle geänderte und erneut übergebene wird nicht neu gezeichnet. Kanten sind etwas anders geglättet.
- `KanteDateField` und `KanteTimeField` bauen ihr Popup erst beim ersten Öffnen, nicht mit dem Feld: ein Formular mit Datums- und Zeitfeldern öffnet um ein Vielfaches schneller (ein Datumsfeld 10 ms → 1 ms). `KanteCalendarHeatmap` zählt seine Tage, statt für jeden ein Datumsobjekt anzulegen: ein halbes Jahr entsteht in 8 statt 17 ms, fünf Jahre in 69 statt 174 ms. `KanteCalendarGrid` baut Punkte und Balken nur an Tagen, die welche haben. Aussehen und Verhalten bleiben gleich; die Einträge von `cells` der Heatmap haben `year`, `month` (0 bis 11) und `day` statt `date`.
- Seiten mit vielen `KanteTile` oder `KanteProgressBar` öffnen schneller: Warnstreifen und Fokusklammern entstehen erst, wenn sie zu sehen sind, nicht mit jeder Kachel und jedem Balken. Eine Kachel entsteht in der halben Zeit, ein breiter Fortschrittsbalken in etwa einem Zehntel.
- Web: Die Ablesehilfe in Diagrammen folgt dem Zeiger bei langen Linien mit einem Zehntel der Arbeit (1,4 ms je Bewegung → 0,1 ms bei 9000 Punkten), und Seiten mit Schreibmaschinen-Beschriftungen laden ohne ein Layout je Beschriftung.
- Web: Seiten laden weniger. `shrippen.css` wird ohne seine Kommentare ausgeliefert (57 KB → 37 KB gepackt; die kommentierten Quellen bleiben in `css/` und `tokens/`), und die Schriften für den Betrieb ohne Netz kommen als WOFF2 (960 KB → 118 KB für die vier Dateien; die TTF-Dateien bleiben als Ersatz; Rajdhani als WOFF2 enthält kein Devanagari). Der Strich unter der Navigation, der die Leseposition zeigt, kostet kein Layout je Bild mehr.
- `KanteHeatGrid`, `KanteSongMap` und `KanteSearchCombo` scrollen mit Kantes Leiste statt mit der des Plattform-Stils: immer zu sehen, solange es mehr gibt, der Griff lässt sich ziehen, ein Klick auf die Bahn blättert. Eine Song-Übersicht, die scrollt, ist ein paar Pixel höher; die Zeilen der Suchliste enden vor der Leiste.

#### Behoben
- Web: Reiter, die auf schmalen Schirmen in mehrere Reihen umbrechen, markieren nur den gewählten; die gelbe Fläche ging über alle Reihen.
- Web: Auf Tablets und kleinen Laptops waren die letzten Menüpunkte und der Sprachumschalter einer Landing Page abgeschnitten, wenn das Menü nicht passte; jetzt scrollt es in seiner Zeile, und der Umschalter bleibt sichtbar. Auf Handys brechen lange Pfade und Adressen um, statt abgeschnitten zu werden.
- Eine deaktivierte `KanteTile` und ein deaktivierter Schritt von `KanteSteps` ignorieren die Drück-Aktion des Screenreaders. Die Marke eines `KantePath`-Knotens wird nur einmal vorgelesen. Nur QML.
- Ein nicht gewähltes Feld von `KanteLevelPicker`, die Punkte von `KanteLevelDots` und der Rest eines `KanteProgressBar` haben eine Kante mit 3:1 Kontrast (`KanteStyle.controlFrameColor`); vorher hoben sie sich mit höchstens 1,4:1 ab und waren bei Tageslicht kaum zu sehen. In System ist auch der Tastaturfokus mit 3:1 zu sehen (Breeze hell hatte 2,2:1).
- Eine `KanteCard` in einer `KanteScrollArea` zeichnet nicht mehr über das, was unter dem Bereich liegt, wenn der Renderer den Zuschnitt einer Shape ignoriert: die Karte zeichnet ihre Shape beim Software-Renderer als Ebene.
- `KanteDialog`: Unter den Schaltflächen bleibt der Abstand des Dialogs auch dort, wo die Schaltflächenleiste der Plattform einen eigenen senkrechten Abstand setzt (Material, auf Android); sie standen auf der unteren Kante.
- `KanteTile`: Die Höhe folgt der Breite, die ein Raster ihr gibt; vorher lag die Beschriftung einer gestreckten Kachel über dem Bild. Eine App, die den fehlenden Teil selbst dazurechnet (`implicitHeight + (width - implicitWidth) / stageAspect`), nimmt jetzt nur noch `implicitHeight`.
- `KanteUpdateCheck`: Auch eine gescheiterte Anfrage zählt für das `interval`. Bisher fragte die App stündlich und bei jedem Start erneut, solange `versions.json` nicht erreichbar war. Eine schon bekannte neue Version bleibt dabei verfügbar.
- Der Balken einer `KanteCard` ohne geschnittene Ecke (System) endet mit der Karte; er ragte rechts 4 px hinaus.
- Beschriftungen in Großbuchstaben schreiben „Größe“ als „GRÖSSE“, nicht „GRÖßE“, das in den Schriften von Kante wie „GRÖBE“ aussah. `KanteStyle.caps(text, font)` erledigt das für Abschnittsüberschriften, Schaltflächen, Reiter, Überschriften, Dialoge und die übrigen Komponenten, die Großbuchstaben zeichnen; Screenreader behalten den Originaltext.
- `KanteSearchCombo` öffnet die Liste auf dem aktuellen Eintrag statt auf dem ersten (mit `keepText: false`, wie im `KanteTagPicker`, gibt es keinen: die erste Zeile). Enter direkt nach dem Öffnen ändert den Wert nicht mehr auf den ersten Eintrag. Beim Tippen steht die Markierung weiter auf dem ersten Treffer.
- `KanteListRow`: Ein Marker oder Trailing-Element, höher als die Zeile, ragte über die Nachbarn; jetzt ist die Zeile so hoch wie das Element. `KanteSwitch`: Eine Beschriftung, länger als ihr Platz, war mit „…“ abgeschnitten; jetzt bricht sie um.
- `KanteScatterChart` lädt wieder mit Qt 6.10: ein Name darin ist dort ein reserviertes Wort. Nur QML.

#### Hinweis
- `KanteLineChart.decimalsOf` sowie `niceStepBelow`, `axisOf`, `ticksOf`, `tickItems` von `KanteScatterChart` entfallen; sie waren Helfer der Diagramme und nie beschrieben. `KanteAxisMath` hat sie.
- Apps, die auf 1.86 wechseln: Eingebaute Texte sind englisch, bis die App `kante_de.qm` lädt; `KanteShapeCanvas` braucht Qt 6.11 und zeichnet eine Form nur neu, wenn sie ein neues Objekt ist; eine App, die die Höhe einer `KanteTile` selbst korrigiert hat, nimmt nur noch `implicitHeight`; die Einträge von `KanteCalendarHeatmap.cells` haben `year`, `month` (0 bis 11) und `day` statt `date`.

![Two cards in dark Kante: a cyan and an orange bar along the top edge run on down the cut corner, above them a heading with a short yellow bar](https://shrippen.github.io/Kante/shots/release-1.86-card-bar.png)
![A start page of tiles in dark Kante: a large tile with bars of a week, a wide one with an orange bar and two small ones](https://shrippen.github.io/Kante/shots/release-1.86-bento.png)
![A card, a button, a text field and a segmented control, above with cut corners, below with stepped ones](https://shrippen.github.io/Kante/shots/release-1.86-corners.png)
![A song map and a heat grid in dark Kante, each with Kante's flat scroll bar below](https://shrippen.github.io/Kante/shots/release-1.86-scroll-bars.png)

## [1.85.0] — 2026-11-27

### English

A multi-line text field, revision colours for screenplays, a floating card without a head line, a plan view that draws its captions faster, scatter charts with their own axis ticks, and line charts for small values.

#### New
- `KanteTextArea`: a multi-line text field with `KanteTextField`'s look (sunken box, cyan bottom edge on focus, `invalid`, placeholder inside the box). It grows with its text up to `maxLines` (default 6) and then scrolls. Enter starts a new line; Tab leaves the field instead of typing a tab character.
- Revision colours: the nine page colours of screenplay revisions in their fixed order (white, blue, pink, yellow, green, goldenrod, buff, salmon, cherry) as `KanteStyle.revisions` and `revisionColor(name)`, and on the web as `data-revision` and `--rev-*`. Each reads at 3:1 or more on ground, card and selection in dark and light; white is a grey in the light theme.
- `KanteScatterChart.xTickMarks` and `yTickMarks` (`[{ value, label }]`) draw an axis with the app's own ticks and labels, such as dioptres labelled in metres ("∞", "5", "2"), `yFormatter` words the y value in the tooltip in the same unit, and `yInverted` puts larger y at the bottom, so "∞" can sit at the top.
- `KanteFloatingCard`: a card with a hard shadow that floats over content, such as a search card over a floor plan, for the places where `KanteFloatingPanel` is too much because it needs no head line to fold. Its size follows its content plus a padding. The panel is drawn with it, so both look the same.

#### Improved
- `KanteLineChart` fits a series below 1: `minSpan: 0` sizes the scale to the data instead of a span of at least 1, so values such as 0.1 to 0.4 fill the plot instead of sitting at its bottom. The default stays 1.
- `KanteLineChart` labels read right: an axis label carries the decimals its step needs (a step of 0.25 shows 0.25, not 0.3), and the read-out writes its value in the app's locale, never as an exponent. `locale` sets another one.
- `KanteShapeCanvas` draws its captions as text items over the plan instead of into the canvas. A plan of 610 shapes with 272 captions paints in 5 ms instead of 20 ms, and a frame while panning takes about 28 ms instead of 45 ms. Position, size, colour, fade and turn are the same; only the glyph edges differ a little. A frame that changes the number of captions keeps the existing ones and takes about 19 ms instead of 38 ms.

#### Fixed
- `KanteChip` at its natural width no longer elides its name ("ILVA" showed "IL…"): the width counts the name as the label measures it and the cross rounded up.
- A hidden `KanteMenuItem` (`visible: false`) no longer leaves an empty row in its menu.

![Nine revision colours as facts in dark Kante, white to cherry, each with its name and number](https://shrippen.github.io/Kante/shots/release-1.85-revisions-dark.png)
![The same revision colours in Leinen, darker readings, white as a grey](https://shrippen.github.io/Kante/shots/release-1.85-revisions-leinen.png)
![Two KanteTextArea fields in dark Kante: one focused with three lines of notes and a cyan bottom edge, one empty with its placeholder](https://shrippen.github.io/Kante/shots/release-1.85-textarea-dark.png)

All changes: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-185

### Deutsch

Ein mehrzeiliges Textfeld, Revisionsfarben für Drehbücher, eine schwebende Karte ohne Kopfzeile, eine Planansicht, die ihre Beschriftungen schneller zeichnet, Streudiagramme mit eigenen Achsenteilstrichen und Liniendiagramme für kleine Werte.

#### Neu
- `KanteTextArea`: ein mehrzeiliges Textfeld mit dem Aussehen von `KanteTextField` (vertiefter Kasten, cyanfarbene Unterkante bei Fokus, `invalid`, Platzhalter im Feld). Es wächst mit dem Text bis `maxLines` (Standard 6) und scrollt dann. Enter beginnt eine neue Zeile; Tab verlässt das Feld, statt ein Tabulatorzeichen zu schreiben.
- Revisionsfarben: die neun Seitenfarben der Drehbuchrevisionen in ihrer festen Reihenfolge (Weiß, Blau, Rosa, Gelb, Grün, Goldgelb, Chamois, Lachs, Kirsche) als `KanteStyle.revisions` und `revisionColor(name)`, im Web als `data-revision` und `--rev-*`. Jede hat auf Grund, Karte und Auswahl in Dunkel und Hell mindestens 3:1; Weiß ist im hellen Thema ein Grau.
- `KanteScatterChart.xTickMarks` und `yTickMarks` (`[{ value, label }]`) beschriften eine Achse mit eigenen Teilstrichen, etwa Dioptrien in Metern ("∞", "5", "2"); `yFormatter` formuliert den y-Wert im Tooltip in derselben Einheit; `yInverted` legt größere y nach unten, damit "∞" oben stehen kann.
- `KanteFloatingCard`: eine Karte mit hartem Schatten, die über dem Inhalt schwebt, etwa eine Suchkarte über einem Grundriss, für Stellen, an denen `KanteFloatingPanel` zu viel ist, weil keine Kopfzeile zum Einklappen nötig ist. Ihre Größe folgt dem Inhalt plus einem Innenabstand. Das Panel wird damit gezeichnet, beide sehen also gleich aus.

#### Verbessert
- `KanteLineChart` passt eine Reihe unter 1 ein: `minSpan: 0` richtet die Skala nach den Daten statt nach einer Spanne von mindestens 1, so füllen Werte wie 0,1 bis 0,4 das Diagramm, statt unten zu liegen. Standard bleibt 1.
- `KanteLineChart` beschriftet richtig: Eine Achsenbeschriftung hat so viele Nachkommastellen, wie ihr Schritt braucht (0,25 statt "0,3"), und die Anzeige schreibt ihren Wert im Gebietsschema der App, nie als Exponent. `locale` wählt ein anderes.
- `KanteShapeCanvas` zeichnet seine Beschriftungen als Textelemente über dem Plan statt in die Leinwand. Ein Plan mit 610 Formen und 272 Beschriftungen malt in 5 ms statt 20 ms, ein Bild beim Verschieben dauert etwa 28 ms statt 45 ms. Lage, Größe, Farbe, Ausblendung und Drehung bleiben gleich; nur die Glyphenränder weichen etwas ab. Ein Bild, in dem sich die Zahl der Beschriftungen ändert, behält die vorhandenen und dauert etwa 19 ms statt 38 ms.

#### Behoben
- `KanteChip` in natürlicher Breite kürzt seinen Namen nicht mehr ("ILVA" zeigte "IL…"): die Breite zählt den Namen so, wie das Label ihn misst, und das Kreuz aufgerundet.
- Ein verstecktes `KanteMenuItem` (`visible: false`) lässt in seinem Menü keine leere Zeile mehr.

![Neun Revisionsfarben als Kennzahlen in dunklem Kante, Weiß bis Kirsche, jede mit Name und Nummer](https://shrippen.github.io/Kante/shots/release-1.85-revisions-dark.png)
![Dieselben Revisionsfarben in Leinen, dunklere Töne, Weiß als Grau](https://shrippen.github.io/Kante/shots/release-1.85-revisions-leinen.png)
![Zwei KanteTextArea-Felder in dunklem Kante: eins mit Fokus, drei Zeilen Notizen und cyanfarbener Unterkante, eins leer mit Platzhalter](https://shrippen.github.io/Kante/shots/release-1.85-textarea-dark.png)

Alle Änderungen: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-185

## [1.83.0] — 2026-11-19

### English

A side panel can scroll, and its scroll bar can be seen.

#### New
- `KanteScrollArea`: a vertical scroll container for content that is taller than its space, such as a side panel. Its bar stays visible while there is something to scroll, not only while it moves; drag the handle or click the track to page. One wheel notch scrolls three lines (Qt's own step is slow on Linux), a touchpad scrolls 1:1, Page Up, Page Down, Home and End work when it has focus, and a list inside it keeps its own wheel until it reaches its end. Made for the desktop: no touch drag.

![A side panel of switches in dark Kante, scrolled down a little, the scroll bar on the right with its handle in the middle](https://shrippen.github.io/Kante/shots/release-1.83-scroll-area-dark.png)
![The same side panel in Leinen](https://shrippen.github.io/Kante/shots/release-1.83-scroll-area-leinen.png)

All changes: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-183

### Deutsch

Ein Seitenpanel kann scrollen, und seine Scrollleiste ist zu sehen.

#### Neu
- `KanteScrollArea`: ein senkrechter Scrollbereich für Inhalt, der höher ist als sein Platz, etwa ein Seitenpanel. Die Leiste bleibt sichtbar, solange es etwas zu scrollen gibt, nicht nur in Bewegung; den Griff ziehen oder die Bahn anklicken blättert. Eine Rasterstufe des Mausrads scrollt drei Zeilen (Qts eigene Schrittweite ist unter Linux langsam), ein Touchpad scrollt 1:1, Bild auf, Bild ab, Pos1 und Ende gehen mit Fokus, und eine Liste darin behält ihr Rad, bis sie am Ende ist. Für den Desktop gemacht: kein Ziehen per Touch.

![Ein Seitenpanel mit Schaltern in dunklem Kante, ein Stück nach unten gescrollt, rechts die Scrollleiste mit dem Griff in der Mitte](https://shrippen.github.io/Kante/shots/release-1.83-scroll-area-dark.png)
![Dasselbe Seitenpanel in Leinen](https://shrippen.github.io/Kante/shots/release-1.83-scroll-area-leinen.png)

Alle Änderungen: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-183

## [1.82.0] — 2026-11-17

### English

A caption on a plan can be turned, so a note card turned on the plan carries its text with it.

#### New
- `KanteShapeCanvas`: a shape's `textRotation` (degrees, clockwise, like an image's `rotation`) draws its caption, all lines, turned about its anchor. A polygon with `textAnchor: "topLeft"` turns its caption about its first point, the card's top left corner when the corners are listed from there clockwise; give the card's points and the caption the same angle and the text stays inside the card. Without it (or 0) nothing changes, not a pixel, not a millisecond.

![Three note cards on a plan in dark Kante, turned 0, 30 and 90 degrees, each with its two-line caption turned the same way inside the card](https://shrippen.github.io/Kante/shots/release-1.82-text-rotation.png)

All changes: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-182

### Deutsch

Eine Beschriftung auf dem Plan lässt sich drehen, so trägt eine gedrehte Notizkarte ihren Text mit.

#### Neu
- `KanteShapeCanvas`: `textRotation` einer Form (Grad, im Uhrzeigersinn, wie `rotation` eines Bilds) zeichnet ihre Beschriftung, alle Zeilen, um ihren Ankerpunkt gedreht. Ein Polygon mit `textAnchor: "topLeft"` dreht sie um seinen ersten Punkt, die obere linke Ecke der Karte, wenn die Ecken von dort im Uhrzeigersinn stehen; mit demselben Winkel für Punkte und Beschriftung bleibt der Text in der Karte. Ohne Angabe (oder 0) ändert sich nichts, kein Pixel und keine Millisekunde.

![Drei Notizkarten auf einem Plan in dunklem Kante, um 0, 30 und 90 Grad gedreht, jede mit ihrer zweizeiligen Beschriftung im gleichen Winkel in der Karte](https://shrippen.github.io/Kante/shots/release-1.82-text-rotation.png)

Alle Änderungen: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-182

## [1.81.1] — 2026-11-17

### English

Buttons are built faster while Kante is off.

#### Improved
- `KanteToolButton` built Kante's ground, layout, icon and label in every style and hid them in System, so each tool button cost about twice a plain one. In Kurrent's task list that is three tool buttons per row. They are now built in Kante only. It looks the same.
- `KanteButton` and `KantePlasmaButton` did the same with their cut-corner shape, the ground of a quiet button and their own label. These are now built only where Kante draws the button. A button in System takes about a third less time to create. It looks the same.

All changes: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#fixed-in-kante-1811

### Deutsch

Knöpfe entstehen bei ausgeschaltetem Kante schneller.

#### Verbessert
- `KanteToolButton` baute Grund, Anordnung, Symbol und Beschriftung von Kante in jedem Stil und versteckte sie im System-Stil. So kostete jeder Werkzeugknopf etwa doppelt so viel wie ein gewöhnlicher. In Kurrents Aufgabenliste sind das drei Werkzeugknöpfe pro Zeile. Sie entstehen jetzt nur noch in Kante. Es sieht gleich aus.
- `KanteButton` und `KantePlasmaButton` machten dasselbe mit ihrer Form mit abgeschnittener Ecke, dem Grund eines stillen Knopfs und ihrer eigenen Beschriftung. Diese entstehen jetzt nur, wo Kante den Knopf zeichnet. Ein Knopf im System-Stil braucht etwa ein Drittel weniger Zeit, bis er entsteht. Es sieht gleich aus.

Alle Änderungen: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#fixed-in-kante-1811

## [1.81.0] — 2026-11-17

### English

Kante 1.81 collects what Klecks, Kontra, Klappe and Mitori built locally: a plan view with a command palette and floating panels, a sticky settings header over a glass panel, a scatter chart, steps that can fail or be clicked, and staffs that stay fast and move.

#### New
- `KanteShapeCanvas`: a pannable, zoomable vector view for a plan drawn from data (lines, polylines, polygons, circles, images as background, captions of several lines, opacity per shape, a `ground` label colour). With `editing` it reports left drags and the app moves figures or draws walls; `shapeDoubleClicked` joins `shapeClicked`.
- `KantePopover.openAtPoint` and `openAtRect` open a card beside a point or an element, on the side with room, kept inside the window or a `bounds` item, with a pointer. `closeOnOutside: false` keeps it open while one works; `rectSlot` tells where it would stand.
- `KanteCommandPalette` (Ctrl+K style): a card with a search field over the matching commands, grouped, with key caps, disabled entries and keyboard control. `KanteFloatingPanel`: a card that floats over content and folds to its head.
- `KanteTrackTimeline`: tracks over time with a ruler, segments, markers, a playhead, hide buttons and keyboard seeking. `KanteTransportBar.markersVisible` adds jumps to the previous and next marker, `timeFormat` shows tenths of a second. `KanteSplitHandle.collapsible` folds a side column; `KanteTile.stageAspect` sets the stage ratio, e.g. 2.39.
- `KanteScatterChart`: points on an x / y plane in one Canvas (20 000 stay cheap), shapes dot, triangle (with direction) and cross, colour by series or value, `equalAspect` for maps. `KanteLineChart.thresholds` draws dashed limit lines; `xStart`, `xEnd`, `xTitle` and `yTitle` caption the axes. `KanteHeatGrid` reserves room for labels and columns that may come, so a grid that switches data keeps its cells in place.
- A settings page in the style of Kontra: `KanteStickyHeader` (title and tabs that shrink on scroll, with a scrollspy), `KanteGlassPanel` (a blurred layer over content), `KanteSettingGroup` (a card per group with a count), `KanteTabBar.look: Underline` and `activation: Manual`, `KanteFocusFollow.topInset` to keep focus below the header.
- `KanteFileDrop`: a drop area for files and folders with a choose button and keyboard support. `KanteSteps.clickable` and `activated(index)` make steps clickable; `KanteSteps.errors` marks failed steps by shape and word, not by colour alone; `KanteSteps.minStepWidth` lets more steps keep their names (eight in 848 px).
- `KanteTile.source` shows an image (with `sourceSize` for big photos) and a placeholder while none is on screen; a tile without name and figure is only as high as its stage plus the bar. `KanteListRow.overflow: Wrap` lets long names take several lines. `KanteTabStaff.fill` fills the height with lines and grows the spacing up to `maxGrow`.

#### Improved
- `KanteTabStaff` and `KanteBassStaff` stay fast: a page turn builds only the line that comes in, a resize lays out once, and `settleMs` waits for a dragged window. A page turn took 57 ms and a resize step up to 550 ms before. `KanteShapeCanvas` paints a plan with 610 shapes in 15 ms instead of 20 ms, zoomed in in 6 ms instead of 16 ms, with the same picture.
- With `KanteStyle.animate` the staffs turn pages by moving lines, `KanteNoteMark` pulses on a hit and shakes on a wrong or missed note, and `KanteDialog` fades and scales in. Without it everything jumps as before.
- `KanteToolButton` shows its `text` when its icon is not found, so an app needs no own fallback. `KanteComboBox` keeps letters, digits and arrows to itself, so a window `Shortcut` on "l" or "1" no longer fires while the box has focus.

#### Fixed
- `KanteHeading` titles in Kante follow `horizontalAlignment` (section labels stay left, beside their rule).
- A `KanteScope` held as a property or with its own content finds its window through its target and no longer writes themes after the target left the window or a part below was taken apart.
- `KanteSettingRow.resetText` is `qsTr("Reset")`, before German: an app without its own text or translation now shows "Reset".
- Screen readers press segments of `KanteSegmented`, tabs of `KanteTabBar` and `KantePageBar` and the cross of `KanteCallout`; before, only a tap did.
- `KanteButton` builds its shadow, focus ring and icon only when they show (about a tenth less time to create a button).

#### Note
- `KanteNoteState` and `KanteStaffFrame` (non-visual) hold the code that the bass and tab views and lanes kept four times. No change for apps.

![The command palette over a plan in dark Kante: search field, commands grouped by Datei, Ansicht and Werkzeuge with key caps, one dimmed](https://shrippen.github.io/Kante/shots/release-1.81-command-palette.png)

![A floor plan in dark Kante: walls, a table, two figures with a dashed path, a floating tool panel at the top left](https://shrippen.github.io/Kante/shots/release-1.81-plan-canvas.png)

![Eight steps in 848 px in dark Kante: compact with the default 110, with names at 96](https://shrippen.github.io/Kante/shots/release-1.81-steps-min-width.png)

All changes: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-181

### Deutsch

Kante 1.81 sammelt, was Klecks, Kontra, Klappe und Mitori lokal gebaut haben: eine Planansicht mit Befehlspalette und schwebenden Panels, ein fester Einstellungs-Kopf über einem Glas-Panel, ein Streudiagramm, Schritte, die fehlschlagen oder angeklickt werden können, und Notenzeilen, die schnell bleiben und sich bewegen.

#### Neu
- `KanteShapeCanvas`: eine verschieb- und zoombare Vektoransicht für einen Plan aus Daten (Linien, Linienzüge, Polygone, Kreise, Bilder als Hintergrund, mehrzeilige Beschriftungen, Deckkraft je Form, die Beschriftungsfarbe `ground`). Mit `editing` meldet sie Ziehen mit der linken Taste, die App verschiebt Figuren oder zeichnet Wände; `shapeDoubleClicked` ergänzt `shapeClicked`.
- `KantePopover.openAtPoint` und `openAtRect` öffnen eine Karte neben einem Punkt oder Element, auf der Seite mit Platz, im Fenster oder in einem `bounds`-Item gehalten, mit Zeiger. `closeOnOutside: false` hält sie offen, solange man arbeitet; `rectSlot` sagt, wo sie stünde.
- `KanteCommandPalette` (wie Strg+K): eine Karte mit Suchfeld über den passenden Befehlen, gruppiert, mit Tastenkappen, abgeblendeten Einträgen und Tastaturbedienung. `KanteFloatingPanel`: eine Karte, die über Inhalt schwebt und sich auf ihren Kopf zusammenfalten lässt.
- `KanteTrackTimeline`: Spuren über der Zeit mit Lineal, Abschnitten, Markern, Abspielposition, Ausblende-Knöpfen und Suchen per Tastatur. `KanteTransportBar.markersVisible` fügt Sprünge zum vorigen und nächsten Marker hinzu, `timeFormat` zeigt Zehntelsekunden. `KanteSplitHandle.collapsible` faltet eine Seitenspalte ein; `KanteTile.stageAspect` stellt das Seitenverhältnis der Bühne ein, z. B. 2,39.
- `KanteScatterChart`: Punkte auf einer x-/y-Ebene in einem Canvas (20 000 bleiben günstig), Formen Punkt, Dreieck (mit Richtung) und Kreuz, Farbe nach Serie oder Wert, `equalAspect` für Karten. `KanteLineChart.thresholds` zeichnet gestrichelte Grenzlinien; `xStart`, `xEnd`, `xTitle` und `yTitle` beschriften die Achsen. `KanteHeatGrid` hält Platz für Beschriftungen und Spalten, die noch kommen können, damit ein Raster beim Datenwechsel seine Zellen nicht verschiebt.
- Eine Einstellungsseite im Stil von Kontra: `KanteStickyHeader` (Titel und Tabs, die beim Scrollen schrumpfen, mit Scrollspy), `KanteGlassPanel` (eine unscharfe Ebene über Inhalt), `KanteSettingGroup` (eine Karte je Gruppe mit Anzahl), `KanteTabBar.look: Underline` und `activation: Manual`, `KanteFocusFollow.topInset`, damit der Fokus unter dem Kopf bleibt.
- `KanteFileDrop`: eine Ablagefläche für Dateien und Ordner mit Auswahlknopf und Tastaturbedienung. `KanteSteps.clickable` und `activated(index)` machen Schritte anklickbar; `KanteSteps.errors` markiert fehlgeschlagene Schritte durch Form und Wort, nicht nur durch Farbe; `KanteSteps.minStepWidth` lässt mehr Schritte ihre Namen behalten (acht in 848 px).
- `KanteTile.source` zeigt ein Bild (mit `sourceSize` für große Fotos) und einen Platzhalter, solange keins zu sehen ist; eine Kachel ohne Namen und Figur ist nur so hoch wie ihre Bühne und die Leiste. `KanteListRow.overflow: Wrap` lässt lange Namen mehrere Zeilen brauchen. `KanteTabStaff.fill` füllt die Höhe mit Zeilen und vergrößert den Abstand bis `maxGrow`.

#### Verbessert
- `KanteTabStaff` und `KanteBassStaff` bleiben schnell: ein Umblättern baut nur die neue Zeile, eine Größenänderung legt einmal aus, und `settleMs` wartet auf ein gezogenes Fenster. Ein Umblättern brauchte vorher 57 ms, ein Schritt der Größenänderung bis zu 550 ms. `KanteShapeCanvas` zeichnet einen Plan mit 610 Formen in 15 statt 20 ms, vergrößert in 6 statt 16 ms, mit demselben Bild.
- Mit `KanteStyle.animate` blättern die Notenzeilen durch Bewegung um, `KanteNoteMark` pulsiert bei einem Treffer und wackelt bei einer falschen oder verpassten Note, und `KanteDialog` blendet ein und skaliert. Ohne bleibt alles bei Sprüngen wie bisher.
- `KanteToolButton` zeigt seinen `text`, wenn sein Symbol nicht gefunden wird; die App braucht keinen eigenen Ersatz. `KanteComboBox` behält Buchstaben, Ziffern und Pfeile für sich, ein `Shortcut` des Fensters auf "l" oder "1" löst bei fokussierter Box nicht mehr aus.

#### Behoben
- Titel von `KanteHeading` in Kante folgen `horizontalAlignment` (Abschnittsbeschriftungen bleiben links, neben ihrer Linie).
- Ein `KanteScope` als Property oder mit eigenem Inhalt findet sein Fenster über sein Ziel und schreibt keine Themes mehr, wenn das Ziel das Fenster verlassen hat oder ein Teil darunter abgebaut wurde.
- `KanteSettingRow.resetText` ist `qsTr("Reset")`, vorher deutsch: eine App ohne eigenen Text oder Übersetzung zeigt jetzt "Reset".
- Bildschirmleser drücken Segmente von `KanteSegmented`, Tabs von `KanteTabBar` und `KantePageBar` und das Kreuz von `KanteCallout`; vorher ging das nur per Tippen.
- `KanteButton` baut Schatten, Fokusring und Symbol nur, wenn sie zu sehen sind (etwa ein Zehntel weniger Zeit für einen Knopf).

#### Hinweis
- `KanteNoteState` und `KanteStaffFrame` (nicht sichtbar) halten den Code, den Bass- und Tabulatur-Ansichten und -Lanes vierfach hatten. Für Apps ändert sich nichts.

![Die Befehlspalette über einem Plan in dunklem Kante: Suchfeld, Befehle gruppiert nach Datei, Ansicht und Werkzeuge mit Tastenkappen, einer abgeblendet](https://shrippen.github.io/Kante/shots/release-1.81-command-palette.png)

![Ein Grundriss in dunklem Kante: Wände, ein Tisch, zwei Figuren mit gestricheltem Weg, links oben ein schwebendes Werkzeug-Panel](https://shrippen.github.io/Kante/shots/release-1.81-plan-canvas.png)

![Acht Schritte in 848 px in dunklem Kante: kompakt mit der Vorgabe 110, mit Namen bei 96](https://shrippen.github.io/Kante/shots/release-1.81-steps-min-width.png)

Alle Änderungen: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-181

## [1.80.0] — 2026-11-11

### English

The state of a run shows in shape, sign and word, not by colour alone: pills, a strip of the last runs and a lane chart of runs over a day.

#### New
- `.pill[data-state="ok|warn|bad|run|off"]`: a sign (✓ ! ✕ ▶ –) before the word, in the state's colour. Colour-blind readers and monochrome prints tell a failed run from a good one. Existing `ok`, `warn` and `off` pills get the sign too. `.status[data-state="run"]` is the matching status light.
- `svg.ticks`: the last runs as a strip, oldest left. Ok is a short column, failed a full one, warn and running hollow, a run that did not come dotted. Hover shows a read-out per run.
- Lane chart marks `.ev`: circle for ok, square for failed, hollow for planned, dashed for a window without a run. The bars of a duration chart (`rect.ev.is-bar`) differ by width: ok narrow, failed wide. A linked mark shows keyboard focus as a 4 px stroke in the focus colour on the mark itself, also on a stretched chart; on a hollow mark it replaces the stroke. Legends `.legend.is-ticks` and `.legend.is-bars` show the same shapes.

#### Improved
- `.stage` sets `--danger`, `--warn` and `--info` for dark ground, so marks and strips read there too.

![Pills, result strip, lane chart with a focused mark and duration bars with legends in dark Kante](https://shrippen.github.io/Kante/shots/release-1.80-run-states.png)

All changes: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-180

### Deutsch

Der Zustand eines Laufs zeigt sich in Form, Zeichen und Wort, nicht nur in der Farbe: Pills, ein Streifen der letzten Läufe und ein Lane-Diagramm der Läufe über einen Tag.

#### Neu
- `.pill[data-state="ok|warn|bad|run|off"]`: ein Zeichen (✓ ! ✕ ▶ –) vor dem Wort, in der Farbe des Zustands. Auch bei Farbenblindheit und im Schwarzweißdruck ist ein fehlgeschlagener Lauf zu erkennen. Vorhandene Pills `ok`, `warn` und `off` bekommen das Zeichen auch. `.status[data-state="run"]` ist die passende Statusleuchte.
- `svg.ticks`: die letzten Läufe als Streifen, der älteste links. Ok ist eine kurze Säule, fehlgeschlagen eine volle, warn und laufend hohl, ein ausgebliebener Lauf gepunktet. Beim Überfahren zeigt eine Anzeige den Lauf.
- Lane-Chart-Marken `.ev`: Kreis für ok, Quadrat für fehlgeschlagen, hohl für geplant, gestrichelt für ein Fenster ohne Lauf. Die Balken eines Dauer-Diagramms (`rect.ev.is-bar`) unterscheiden sich in der Breite: ok schmal, fehlgeschlagen breit. Eine verlinkte Marke zeigt den Tastaturfokus als 4-px-Strich in der Fokusfarbe an der Marke selbst, auch in einem gestreckten Diagramm; bei einer hohlen Marke ersetzt er deren Strich. Die Legenden `.legend.is-ticks` und `.legend.is-bars` zeigen dieselben Formen.

#### Verbessert
- `.stage` setzt `--danger`, `--warn` und `--info` für dunklen Grund, damit Marken und Streifen auch dort lesbar sind.

![Pills, Ergebnisstreifen, Lane-Diagramm mit fokussierter Marke und Dauer-Balken mit Legenden in dunklem Kante](https://shrippen.github.io/Kante/shots/release-1.80-run-states.png)

Alle Änderungen: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-180

## [1.79.0] — 2026-11-11

### English

A dialog's reject button can be named after what it does: "Keep going" instead of Cancel; Kirigami's toolbars cost less on a change of style.

#### New
- `KanteDialog.rejectText`: names the reject button (Cancel, No, Close or Abort) like `acceptText` names the accept button, e.g. "Keep going" under "Discard the round?", where Cancel could mean aborting the round or the question. Every style, also after a switch at run time and a language change; "" gives the standard text back. `rejectButton()` returns the button.

#### Improved
- The scopes of Kirigami's toolbars (`KanteWindowScope`, 1.78) no longer watch the items of an enabled bar: a change of style in Mitori takes about 100 ms less CPU. New `KanteScope.shallow` for such a scope.

![A dialog in dark Kante: "Discard the round?" with the buttons Keep going and Discard](https://shrippen.github.io/Kante/shots/release-1.79-reject-text.png)

All changes: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-179

### Deutsch

Der Ablehnen-Knopf eines Dialogs lässt sich nach dem benennen, was er tut: „Weitermachen“ statt Abbrechen; Kirigamis Werkzeugleisten kosten beim Stilwechsel weniger.

#### Neu
- `KanteDialog.rejectText`: benennt den Ablehnen-Knopf (Cancel, No, Close oder Abort) wie `acceptText` den Annehmen-Knopf, z. B. „Weitermachen“ unter „Runde verwerfen?“, wo „Abbrechen“ die Runde oder die Frage meinen könnte. Jeder Stil, auch nach einem Wechsel zur Laufzeit und nach einem Sprachwechsel; "" gibt den Standardtext zurück. `rejectButton()` gibt den Knopf zurück.

#### Verbessert
- Die Scopes der Kirigami-Werkzeugleisten (`KanteWindowScope`, 1.78) beobachten die Elemente einer aktiven Leiste nicht mehr: ein Stilwechsel in Mitori braucht rund 100 ms weniger CPU. Neu `KanteScope.shallow` für einen solchen Scope.

![Ein Dialog in dunklem Kante: „Discard the round?“ mit den Knöpfen Keep going und Discard](https://shrippen.github.io/Kante/shots/release-1.79-reject-text.png)

Alle Änderungen: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-179

## [1.78.0] — 2026-11-10

### English

A list row and a path node fit a window 533 px wide; Kirigami's toolbars take Kante's colours.

#### New
- `KanteListRow`: when the texts would get less than `minTextWidth` (opt-in, default 0 = never), the meta figure and the trailing items move to a second line under the texts and title and subtitle wrap. Before, the buttons were pushed out of a narrow row. Wide rows look the same; `stacked` tells the state.
- `KantePath`: an entry may carry `text`, a sentence under title and meta that wraps and is never cut.
- `KanteWindowScope { window: root }`: put into a `Kirigami.ApplicationWindow` in place of `KanteScope` on its `contentItem`.

#### Fixed
- The global toolbars of a `Kirigami.ApplicationWindow` (page bars, the page stack's bar, every bar style, pages on `layers` too) showed the platform's colours with Kante on, e.g. Material's `#fffbfe` on Android. `KanteWindowScope` themes them; with Kante off they get the platform's colours back.

![A narrow list row: title and wrapped subtitle, the time and two buttons in a line below](https://shrippen.github.io/Kante/shots/release-1.78-narrow-row.png)
![A path node with a sentence under its title and meta line](https://shrippen.github.io/Kante/shots/release-1.78-path-text.png)
![A Kirigami window in dark Kante: the toolbar with page title and an action on the page ground, a rule below it](https://shrippen.github.io/Kante/shots/release-1.78-window-bar.png)

All changes: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-178

### Deutsch

Eine Listenzeile und ein Pfad-Knoten passen in ein 533 px schmales Fenster; Kirigamis Werkzeugleisten nehmen Kantes Farben an.

#### Neu
- `KanteListRow`: bekäme der Text weniger als `minTextWidth` (opt-in, Standard 0 = nie), rücken Meta-Angabe und Trailing-Elemente in eine zweite Zeile unter den Text, und Titel und Untertitel umbrechen. Vorher wurden die Knöpfe aus einer schmalen Zeile geschoben. Breite Zeilen sehen gleich aus; `stacked` nennt den Zustand.
- `KantePath`: ein Eintrag kann `text` tragen, einen Satz unter Titel und Meta, der umbricht und nie abgeschnitten wird.
- `KanteWindowScope { window: root }`: in ein `Kirigami.ApplicationWindow` statt `KanteScope` auf dessen `contentItem`.

#### Behoben
- Die globalen Werkzeugleisten eines `Kirigami.ApplicationWindow` (Seitenleisten, die Leiste des Seitenstapels, jeder Leistenstil, auch Seiten auf `layers`) zeigten mit Kante die Farben der Plattform, z. B. Materials `#fffbfe` unter Android. `KanteWindowScope` färbt sie; ist Kante aus, bekommen sie die Farben der Plattform zurück.

![Eine schmale Listenzeile: Titel und umbrochener Untertitel, darunter in einer Zeile die Zeit und zwei Knöpfe](https://shrippen.github.io/Kante/shots/release-1.78-narrow-row.png)
![Ein Pfad-Knoten mit einem Satz unter Titel und Meta-Zeile](https://shrippen.github.io/Kante/shots/release-1.78-path-text.png)
![Ein Kirigami-Fenster in dunklem Kante: die Werkzeugleiste mit Seitentitel und einer Aktion auf dem Seitengrund, darunter eine Linie](https://shrippen.github.io/Kante/shots/release-1.78-window-bar.png)

Alle Änderungen: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-178

## [1.77.0] — 2026-11-10

### English

A busy indicator that has stopped no longer keeps the window drawing.

#### New
- `KanteBusyIndicator`: the platform's busy indicator, there only while it runs; stop it to hide it. With the Android style (Material) an indicator fades out when it stops, but a hidden one never finishes that fade, and the window then drew 90 frames a second for as long as it was open. In the Plasmai app on a phone that was half a processor core spent while nothing happened.

#### Fixed
- `KantePullToRefresh` uses it, so it no longer carries a stopped indicator before and after each refresh.

![Diagram: a hidden stopped indicator kept the window drawing 90 frames a second; the new one is absent while stopped, so nothing draws](https://shrippen.github.io/Kante/shots/release-1.77-busy-frames.svg)

All changes: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-177

### Deutsch

Eine Ladeanzeige, die angehalten hat, lässt das Fenster nicht mehr weiterzeichnen.

#### Neu
- `KanteBusyIndicator`: die Ladeanzeige der Plattform, nur da, solange sie läuft; anhalten blendet sie aus. Im Android-Stil (Material) blendet eine Anzeige beim Anhalten aus, aber eine versteckte beendet dieses Ausblenden nie, und das Fenster zeichnete dann 90 Bilder in der Sekunde, solange es offen war. In der Plasmai-App auf dem Handy war das ein halber Prozessorkern, während nichts geschah.

#### Behoben
- `KantePullToRefresh` nutzt sie und trägt vor und nach jedem Aktualisieren keine angehaltene Anzeige mehr mit sich.

![Diagramm: eine versteckte, angehaltene Anzeige hielt das Fenster bei 90 Bildern in der Sekunde; die neue fehlt beim Anhalten, nichts wird gezeichnet](https://shrippen.github.io/Kante/shots/release-1.77-busy-frames.svg)

Alle Änderungen: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-177

## [1.76.3] — 2026-11-10

### English

Buttons, fields and pickers with icons are built up to ten times faster on Plasma.

#### Improved
- `KanteButton` and `KantePlasmaButton`: every button carried its three hopping squares hidden, though at most a few are busy at a time. They are now built while `busy` only. In the Plasmai widget they were 2860 of the 20650 objects created at its start. It looks the same.
- `KanteIcon`: before its size was known, and on every new width or height, the icon had no name and no file. Qt then looks up an empty name in the icon theme, uncached, about 6.5 ms each on Plasma, and a layout changes the size several times. Buttons took 9 ms each to create instead of 1 ms as before 1.73, pages of the Plasmai app with date and time fields opened five to eight times slower. A transparent placeholder stands in until the icon is picked, and a new size picks once, after width and height. It looks the same.

All changes: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#fixed-in-kante-1763

### Deutsch

Knöpfe, Felder und Auswahllisten mit Symbolen entstehen auf Plasma bis zu zehnmal schneller.

#### Verbessert
- `KanteButton` und `KantePlasmaButton`: Jeder Knopf trug seine drei hüpfenden Quadrate versteckt mit sich, obwohl höchstens wenige gleichzeitig beschäftigt sind. Sie entstehen jetzt nur während `busy`. Im Plasmai-Widget waren das 2860 der 20650 Objekte beim Start. Es sieht gleich aus.
- `KanteIcon`: Bevor seine Größe feststand und bei jeder neuen Breite oder Höhe hatte das Symbol weder Namen noch Datei. Qt sucht dann einen leeren Namen im Symbolthema, ohne Cache, auf Plasma etwa 6,5 ms je Mal, und ein Layout ändert die Größe mehrmals. Ein Knopf brauchte 9 ms statt 1 ms wie vor 1.73, Seiten der Plasmai-App mit Datums- und Zeitfeldern öffneten fünf- bis achtmal langsamer. Ein durchsichtiger Platzhalter steht da, bis das Symbol gewählt ist, und eine neue Größe wählt einmal, nach Breite und Höhe. Es sieht gleich aus.

Alle Änderungen: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#fixed-in-kante-1763

## [1.76.2] — 2026-11-09

### English

Apps with many items under a KanteScope no longer stand still when a view fills.

#### Improved
- `KanteScope` looked at an item once for every child it got. When a list or a staff made hundreds of items at once, it went through all of them hundreds of times. Kontra's notation view stood still for 2.7 s when it opened and for up to a second on the next line while playing. Now each item is looked at once: opening takes 17 ms and the next line 10 ms.

All changes: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#fixed-in-kante-1762

### Deutsch

Apps mit vielen Elementen unter einem KanteScope stehen nicht mehr still, wenn sich eine Ansicht füllt.

#### Verbessert
- `KanteScope` sah sich ein Element für jedes Kind, das es bekam, einmal an. Legte eine Liste oder ein Notensystem Hunderte Elemente auf einmal an, ging es alle Hunderte Male durch. Kontras Notenansicht stand beim Öffnen 2,7 s still und beim Spielen in der nächsten Zeile bis zu einer Sekunde. Jetzt wird jedes Element einmal angesehen: Das Öffnen dauert 17 ms, die nächste Zeile 10 ms.

Alle Änderungen: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#fixed-in-kante-1762

## [1.76.1] — 2026-11-09

### English

A long song map starts at bar 1 in right-to-left layouts, and a shorter song keeps a fitting range.

#### Fixed
- `KanteSongMap`, right to left and too long for its width: the view started at the end of the piece, so the last bars showed. It now starts at bar 1, also when the number of bars changes; a new width keeps the view where it was, counted from bar 1.
- `KanteSongMap`: when the piece got shorter, the chosen range stayed, for example bars 6 to 8 of a piece with two bars, and a loop bound to it named bars that do not exist. The range now ends at the last bar, or is cleared when none of its bars is left.

All changes: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#fixed-in-kante-1761

### Deutsch

Eine lange Liedkarte beginnt auch bei Schrift von rechts nach links bei Takt 1, und ein kürzeres Lied behält einen passenden Bereich.

#### Behoben
- `KanteSongMap`, von rechts nach links und zu lang für seine Breite: Die Ansicht begann am Ende des Stücks, man sah die letzten Takte. Sie beginnt jetzt bei Takt 1, auch wenn sich die Zahl der Takte ändert; eine neue Breite lässt die Ansicht, wo sie war, gezählt von Takt 1.
- `KanteSongMap`: Wurde das Stück kürzer, blieb der gewählte Bereich, etwa Takt 6 bis 8 bei einem Stück mit zwei Takten, und eine daran gebundene Schleife nannte Takte, die es nicht gibt. Der Bereich endet jetzt am letzten Takt oder wird geleert, wenn keiner seiner Takte bleibt.

Alle Änderungen: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#fixed-in-kante-1761

## [1.76.0] — 2026-11-09

### English

A strip over a whole song shows where it goes well and where to practise.

#### New
- `KanteSongMap`: one column per bar of a piece, its height the bar's value, for example the hit rate over the last runs, so weak bars stand out as low columns. The tooltip and screen readers say the number ("Takt 5: 82 %"); a bar not played yet is a dashed mark, not a zero. Dragging over bars, or Shift with the arrows and then Enter, chooses a range, for example the loop to practise; the range is tinted and underlined. A long piece scrolls sideways. Made for Kontra's song map.

![A song map: sixteen bars as columns of different heights, bars 5 to 8 chosen as the loop, one bar not played yet](https://shrippen.github.io/Kante/shots/release-1.76-song-map.png)

All changes: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-176

### Deutsch

Ein Streifen über ein ganzes Lied zeigt, wo es gut läuft und wo Übung fehlt.

#### Neu
- `KanteSongMap`: eine Säule je Takt eines Stücks, ihre Höhe der Wert des Takts, etwa die Trefferquote der letzten Durchläufe, so fallen schwache Takte als niedrige Säulen auf. Tooltip und Screenreader nennen die Zahl („Takt 5: 82 %“); ein Takt, der noch nicht gespielt wurde, ist eine gestrichelte Marke, keine Null. Ziehen über Takte, oder Umschalt mit den Pfeilen und dann Enter, wählt einen Bereich, etwa die Schleife zum Üben; der Bereich ist getönt und unterstrichen. Ein langes Stück scrollt seitwärts. Gemacht für Kontras Liedkarte.

![Eine Liedkarte: sechzehn Takte als Säulen verschiedener Höhe, Takte 5 bis 8 als Schleife gewählt, ein Takt noch nicht gespielt](https://shrippen.github.io/Kante/shots/release-1.76-song-map.png)

Alle Änderungen: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-176

## [1.75.1] — 2026-11-07

### English

Calendars with many days open faster and follow a new width at once.

#### Improved
- `KanteCalendarHeatmap`: each day was an item of its own with its name for screen readers, 1800 of them on Mitori's page of five years. The days are now drawn as one shape, and a screen reader hears a week at a time, every day of it with its date and tip. The page opened in 744 ms, now in about 525 ms with this alone; a new width moves no items any more, which made a calendar that fits its weeks to the width slow. It looks the same.

All changes: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#fixed-in-kante-1751

### Deutsch

Kalender mit vielen Tagen öffnen schneller und folgen einer neuen Breite sofort.

#### Verbessert
- `KanteCalendarHeatmap`: Jeder Tag war ein eigenes Element mit eigenem Namen für Screenreader, 1800 davon auf Mitoris Seite mit fünf Jahren. Die Tage werden jetzt als eine Form gezeichnet, und ein Screenreader hört eine Woche auf einmal, jeden Tag darin mit Datum und Tooltip-Text. Die Seite öffnete in 744 ms, jetzt allein dadurch in etwa 525 ms; eine neue Breite verschiebt keine Elemente mehr, das machte einen Kalender langsam, der seine Wochen an die Breite anpasst. Er sieht gleich aus.

Alle Änderungen: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#fixed-in-kante-1751

## [1.75.0] — 2026-11-06

### English

A document can show where the fields' values stand.

#### New
- `.doc-reader`, `.doc-pages`, `.doc-page`: the page a `.doc-view` frame shows, a bar and the pages to scroll, for apps that draw a document themselves.
- `.doc-mark`: a mark on a page in the theme's primary colour, so what a field holds can be found in the document at a glance.

![A receipt in its frame with a bar on top, amount and date marked](https://shrippen.github.io/Kante/shots/release-1.75-doc-mark.png)

All changes: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-175

### Deutsch

Ein Dokument kann zeigen, wo die Werte der Felder stehen.

#### Neu
- `.doc-reader`, `.doc-pages`, `.doc-page`: die Seite, die ein `.doc-view`-Rahmen zeigt, eine Leiste und die Seiten zum Scrollen, für Apps, die ein Dokument selbst zeichnen.
- `.doc-mark`: eine Markierung auf einer Seite in der Primärfarbe des Themes, damit sich der Wert eines Felds im Dokument auf einen Blick findet.

![Ein Beleg im Rahmen mit Leiste oben, Betrag und Datum markiert](https://shrippen.github.io/Kante/shots/release-1.75-doc-mark.png)

Alle Änderungen: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-175

## [1.74.3] — 2026-11-05

### English

Tiles answer to Enter, and long hints stay readable.

#### Fixed
- `KanteOptionTile`: Return and Enter did nothing, only Space chose a tile. `KanteTile` also takes the keypad's Enter now.
- `KanteOptionTile`: title and hint were cut after one line. They now show in up to two lines.

All changes: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#fixed-in-kante-1743

### Deutsch

Kacheln reagieren auf Enter, lange Hinweise bleiben lesbar.

#### Behoben
- `KanteOptionTile`: Return und Enter taten nichts, nur die Leertaste wählte eine Kachel. `KanteTile` nimmt jetzt auch Enter vom Ziffernblock.
- `KanteOptionTile`: Titel und Hinweis wurden nach einer Zeile abgeschnitten. Sie zeigen jetzt bis zu zwei Zeilen.

Alle Änderungen: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#fixed-in-kante-1743

## [1.74.2] — 2026-11-05

### English

Calendars with many days open twice as fast.

#### Improved
- `KanteCalendarHeatmap`: a year of days took about 95 ms to create, each day with its own handlers, tooltip and date calculations. The days now share one tooltip and one pair of handlers and read their dates from one list: about 47 ms. A page with several years opens noticeably sooner on a phone. It looks and behaves as before, and screen readers still hear each day.

All changes: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#fixed-in-kante-1742

### Deutsch

Kalender mit vielen Tagen öffnen doppelt so schnell.

#### Verbessert
- `KanteCalendarHeatmap`: Ein Jahr Tage brauchte beim Erstellen etwa 95 ms, jeder Tag mit eigenen Handlern, eigenem Tooltip und eigenen Datumsrechnungen. Die Tage teilen sich jetzt einen Tooltip und ein Paar Handler und lesen ihr Datum aus einer Liste: etwa 47 ms. Eine Seite mit mehreren Jahren öffnet auf dem Telefon spürbar früher. Aussehen und Verhalten bleiben gleich, Screenreader hören weiter jeden Tag.

Alle Änderungen: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#fixed-in-kante-1742

## [1.74.1] — 2026-11-05

### English

Symbols sharp again on Plasma, and buttons with a margin under the desktop style.

#### Fixed
- Icons drawn by `KanteIcon` came out grey and soft in a layout on Plasma: 1.73.0 asked the theme for the file before the size was known and scaled the wrong one. It now picks after the size is set, and again at a new size.
- `KanteButton`: icon and label ran to the edge under the desktop style (Plasma, plasmoids), whose padding is 0. A button with a label now keeps at least 8 px on each side, a lone symbol stays in the middle even on a narrow button; styles with at least that much padding look as before, Fusion (4 px) gets a little wider.

![Buttons with an icon and label, the upper row with 1.73.0: a grey, soft floppy disk and text against the edge; the lower row with 1.74.1: sharp symbols and a margin](https://shrippen.github.io/Kante/shots/release-1.74.1-symbole.png)

All changes: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#fixed-in-kante-1741

### Deutsch

Symbole auf Plasma wieder scharf, und Knöpfe mit Rand unter dem Desktop-Stil.

#### Behoben
- Symbole aus `KanteIcon` wurden in einem Layout auf Plasma grau und weich: 1.73.0 fragte das Thema nach der Datei, bevor die Größe feststand, und skalierte die falsche. Es wählt jetzt, nachdem die Größe gesetzt ist, und bei einer neuen Größe erneut.
- `KanteButton`: Symbol und Text liefen unter dem Desktop-Stil (Plasma, Plasmoids), dessen Polster 0 ist, bis an den Rand. Ein Knopf mit Text behält jetzt mindestens 8 px je Seite, ein einzelnes Symbol bleibt auch im schmalen Knopf mittig; Stile mit mindestens so viel Polster sehen aus wie vorher, Fusion (4 px) wird etwas breiter.

![Knöpfe mit Symbol und Text, obere Reihe mit 1.73.0: graue, weiche Diskette und Text am Rand; untere Reihe mit 1.74.1: scharfe Symbole und ein Rand](https://shrippen.github.io/Kante/shots/release-1.74.1-symbole.png)

Alle Änderungen: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#fixed-in-kante-1741

## [1.74.0] — 2026-11-05

### English

A workbench that keeps the receipt in view, with each field's sources side by side.

#### New
- The workbench's desk can hold a document beside its fields. The document stays in view while the fields scroll, so the fields can be checked against the paper at any time.
- A comparison table shows one row per field: what each source says, then the value it will hold. A click on a value takes it, and a source that differs from the others stands out.

![A workbench with a list, a comparison of date and category from bank, receipt and suggestion, and a document area on the right](https://shrippen.github.io/Kante/shots/release-1.74-bench-doc.png)

All changes: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-174

### Deutsch

Eine Werkbank, die den Beleg im Blick behält, mit den Quellen jedes Felds nebeneinander.

#### Neu
- Der Arbeitsbereich der Werkbank kann ein Dokument neben seinen Feldern zeigen. Es bleibt stehen, während die Felder scrollen, sodass sich jedes Feld jederzeit am Papier prüfen lässt.
- Eine Vergleichstabelle zeigt je Feld eine Zeile: was jede Quelle sagt, dann den Wert, den das Feld bekommt. Ein Klick auf einen Wert übernimmt ihn, und eine abweichende Quelle fällt auf.

![Eine Werkbank mit Liste, einem Vergleich von Datum und Kategorie aus Bank, Beleg und Vorschlag und einem Dokumentbereich rechts](https://shrippen.github.io/Kante/shots/release-1.74-bench-doc.png)

Alle Änderungen: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-174

## [1.73.0] — 2026-11-05

### English

Everything sits where it should: buttons centred, icons in their colour on every platform, placeholders inside the field.

#### New
- `KanteSliderSkin.trackColor`: the colour of the track, for a slider on a dark stage where the sunken default does not show.

#### Fixed
- `KanteButton`: icon and label sat 2 px too low under the Material controls (Android, AppImage), because the content followed the style's uneven padding. They now stand in the middle.
- Icons in buttons, chips, tabs, menus and tiles stayed dark on the dark ground on Android and in an AppImage: `Kirigami.Icon` colours a mask only with the Plasma theme. The new `KanteIcon` colours them on every platform.
- `KanteTextField`: Material floated the placeholder above a focused field, across the frame and cut off at the edge of a bar. It now stays inside the box, and a long one is shortened. This also holds for `KanteDateField`.

![Controls in Leinen: transport bar with centred symbols and label, a note line with its placeholder in the field, a search field](https://shrippen.github.io/Kante/shots/release-1.73-mittig.png)

All changes: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-173

### Deutsch

Alles sitzt, wo es soll: Knöpfe mittig, Symbole auf jeder Plattform in ihrer Farbe, Platzhalter im Feld.

#### Neu
- `KanteSliderSkin.trackColor`: die Farbe der Spur, für einen Schieber auf einer dunklen Bühne, auf der die vertiefte Vorgabe nicht zu sehen ist.

#### Behoben
- `KanteButton`: Symbol und Text saßen unter den Material-Controls (Android, AppImage) 2 px zu tief, weil der Inhalt dem ungleichen Polster des Stils folgte. Sie stehen jetzt in der Mitte.
- Symbole in Knöpfen, Chips, Tabs, Menüs und Kacheln blieben auf Android und im AppImage dunkel auf dem dunklen Grund: `Kirigami.Icon` färbt eine Maske nur mit dem Plasma-Thema. Das neue `KanteIcon` färbt sie auf jeder Plattform.
- `KanteTextField`: Material ließ den Platzhalter im fokussierten Feld über den Rahmen schweben, am Rand einer Leiste abgeschnitten. Er bleibt jetzt im Feld, ein langer wird gekürzt. Das gilt auch für `KanteDateField`.

![Bedienelemente in Leinen: Transportleiste mit mittigen Symbolen und Text, Notizzeile mit dem Platzhalter im Feld, ein Suchfeld](https://shrippen.github.io/Kante/shots/release-1.73-mittig.png)

Alle Änderungen: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-173

## [1.72.0] — 2026-11-03

### English

A suggestion under a field: the app offers values, the user picks one with a click.

#### New
- A field can show a second line with suggestions, small below it (“Vorschlag: Hosting, Software”), as Paperless-ngx does. A click on a value puts it into the field, and the app hears it as if the user had chosen it. Nothing is filled in on its own: what a learned model guesses stays a suggestion until the user takes it. Built for Andon's VAT check.

![Three fields with a suggestion line below each: Kategorie with Hosting, EÜR-Zeile with Arbeitsmittel taken and two more values, Lieferant with two suppliers](https://shrippen.github.io/Kante/shots/release-1.72-field-suggest.png)

All changes: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-172

### Deutsch

Ein Vorschlag unter einem Feld: Die App bietet Werte an, der Nutzer nimmt einen mit einem Klick.

#### Neu
- Ein Feld kann eine zweite Zeile mit Vorschlägen zeigen, klein darunter („Vorschlag: Hosting, Software“), wie Paperless-ngx. Ein Klick auf einen Wert setzt ihn ins Feld, und die App erfährt es, als hätte der Nutzer ihn gewählt. Nichts wird von selbst ausgefüllt: Was ein gelerntes Modell rät, bleibt ein Vorschlag, bis der Nutzer ihn nimmt. Gebaut für Andons USt-Prüfung.

![Drei Felder mit je einer Vorschlagszeile darunter: Kategorie mit Hosting, EÜR-Zeile mit übernommenem Arbeitsmittel und zwei weiteren Werten, Lieferant mit zwei Lieferanten](https://shrippen.github.io/Kante/shots/release-1.72-field-suggest.png)

Alle Änderungen: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-172

## [1.71.0] — 2026-11-03

### English

A dialog with a wrapping text no longer reports a binding loop while it is built.

#### Fixed
- `KanteDialog` (1.70 measured its content): the content height follows once the dialog is built. While Qt built it, Kante's header and colours arrived and a wrapping text changed its height inside the dialog's own height: Mitori's question before deleting a notebook reported a binding loop.

![Diagram: before, a wrapping text changed its height inside the dialog's own height, a binding loop; now the height follows after the build](https://shrippen.github.io/Kante/shots/release-1.71-content-height.svg)

All changes: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#fixed-in-kante-171

### Deutsch

Ein Dialog mit umbrechendem Text meldet beim Aufbau keine Bindungsschleife mehr.

#### Behoben
- `KanteDialog` (1.70 misst seinen Inhalt): Die Inhaltshöhe folgt, sobald der Dialog aufgebaut ist. Während Qt ihn aufbaute, kamen Kantes Kopf und Farben an, und ein umbrechender Text änderte seine Höhe mitten in der Höhe des Dialogs: Mitoris Frage vor dem Löschen eines Notizbuchs meldete eine Bindungsschleife.

![Diagramm: bisher änderte ein umbrechender Text seine Höhe in der Höhe des Dialogs selbst, eine Bindungsschleife; jetzt folgt die Höhe nach dem Aufbau](https://shrippen.github.io/Kante/shots/release-1.71-content-height.svg)

Alle Änderungen: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#fixed-in-kante-171

## [1.70.0] — 2026-11-03

### English

A dialog of its content's size measures its content.

#### Fixed
- `KanteDialog` with size Fit: the dialog takes its content's width and height. Its colour scope is a second child of the content, and Qt measures a popup's content only from a single child: the dialog was 0 wide, and a text without `contentHeight` ran into the buttons. The dialog now takes the size from the app's item; the scope stays where it is (it themes disabled items, 1.51). Found in Mitori (its own Shinki dialog had the same pattern).

![A KanteDialog of size Fit in dark Kante: the dialog is as wide and tall as its text and buttons](https://shrippen.github.io/Kante/shots/release-1.70-dialog-fit.png)

All changes: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#fixed-in-kante-170

### Deutsch

Ein Dialog in der Größe seines Inhalts misst seinen Inhalt.

#### Behoben
- `KanteDialog` mit Größe Fit: Der Dialog nimmt Breite und Höhe seines Inhalts. Sein Farb-Scope ist ein zweites Kind im Inhalt, und Qt misst den Inhalt eines Popups nur bei einem einzigen Kind: Der Dialog war 0 breit, und ein Text ohne `contentHeight` lief in die Knöpfe. Jetzt nimmt der Dialog die Größe vom Element der App; der Scope bleibt, wo er ist (er färbt deaktivierte Elemente, 1.51). Gefunden in Mitori (dessen Shinki-Dialog hatte dasselbe Muster).

![Ein KanteDialog der Größe Fit in dunklem Kante: Der Dialog ist so breit und hoch wie Text und Knöpfe](https://shrippen.github.io/Kante/shots/release-1.70-dialog-fit.png)

Alle Änderungen: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#fixed-in-kante-170

## [1.69.0] — 2026-11-03

### English

A chip that is one choice of a set keeps the app's choice.

#### Fixed
- `KanteChip` with `choice`: a tap only reports (`clicked`), `checked` stays the app's binding. Before, a tap toggled the chip itself and broke the binding: an old choice stayed marked, and a second tap on the chosen chip cleared it. Found in Mitori (grade chips).

![Four grade chips with choice in dark Kante, the second one chosen](https://shrippen.github.io/Kante/shots/release-1.69-chip-choice.png)

All changes: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#fixed-in-kante-169

### Deutsch

Ein Chip, der eine Wahl aus einer Reihe ist, behält die Wahl der App.

#### Behoben
- `KanteChip` mit `choice`: Ein Tipp meldet nur (`clicked`), `checked` bleibt die Bindung der App. Bisher schaltete ein Tipp den Chip selbst um und brach die Bindung: Eine alte Wahl blieb markiert, und ein zweiter Tipp auf den gewählten Chip hob sie auf. Gefunden in Mitori (Grad-Chips).

![Vier Grad-Chips mit choice in dunklem Kante, der zweite gewählt](https://shrippen.github.io/Kante/shots/release-1.69-chip-choice.png)

Alle Änderungen: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#fixed-in-kante-169

## [1.68.0] — 2026-11-03

### English

A heading that may wrap shows its whole text in Kante too.

#### Fixed
- `KanteHeading` with `wrapMode` breaks a long title into lines in Kante and Kante Light; before, Kante drew it on one line and cut it off with “…”. Found in Mitori (long comment titles).

![A long KanteHeading title broken into two lines in dark Kante](https://shrippen.github.io/Kante/shots/release-1.68-heading-wrap.png)

All changes: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#fixed-in-kante-168

### Deutsch

Eine Überschrift, die umbrechen darf, zeigt auch in Kante ihren ganzen Text.

#### Behoben
- `KanteHeading` mit `wrapMode` bricht einen langen Titel in Kante und Kante Light in Zeilen um; bisher zeichnete Kante ihn einzeilig und schnitt ihn mit „…“ ab. Gefunden in Mitori (lange Titel der Kommentare).

![Ein langer Titel einer KanteHeading in dunklem Kante, in zwei Zeilen umbrochen](https://shrippen.github.io/Kante/shots/release-1.68-heading-wrap.png)

Alle Änderungen: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#fixed-in-kante-168

## [1.67.0] — 2026-11-03

### English

An app can offer Leinen as a choice of its own: Kante's light palette no longer depends on a light platform theme.

#### New
- `KanteStyle.preferLight` forces Leinen whatever the platform theme says, as `preferDark` forces dark (`preferDark` wins when both are set). For Mitori's style setting, which offers Kante and Leinen side by side.

![Heading, text, two buttons and a chip in Leinen, the light palette, with KanteStyle.preferLight set](https://shrippen.github.io/Kante/shots/release-1.67-prefer-light.png)

All changes: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-167

### Deutsch

Eine App kann Leinen als eigene Wahl anbieten: Kantes helle Palette hängt nicht mehr am hellen Plattform-Thema.

#### Neu
- `KanteStyle.preferLight` erzwingt Leinen, gleich was das Plattform-Thema sagt, so wie `preferDark` dunkel erzwingt (`preferDark` gewinnt, wenn beide gesetzt sind). Für Mitoris Stilwahl, die Kante und Leinen nebeneinander anbietet.

![Überschrift, Text, zwei Knöpfe und ein Chip in Leinen, der hellen Palette, mit gesetztem KanteStyle.preferLight](https://shrippen.github.io/Kante/shots/release-1.67-prefer-light.png)

Alle Änderungen: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-167

## [1.66.0] — 2026-11-02

### English

A window with a Kante dialog or page scope that the garbage collector takes leaves no errors in the log.

#### Fixed
- When the garbage collector took a window, a pending step of `KanteScope` or `KanteDialog` ran on it and wrote a `TypeError` to the log, up to 14 times in a test. Found in Mitori.

![Diagram: a pending step fires after the garbage collector took its function and writes a TypeError; now it checks and is skipped](https://shrippen.github.io/Kante/shots/release-1.66-pending-step.svg)

All changes: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#fixed-in-kante-166

### Deutsch

Ein Fenster mit einem Kante-Dialog oder Seiten-Scope, das der Garbage Collector nimmt, hinterlässt keine Fehler im Log.

#### Behoben
- Nahm der Garbage Collector ein Fenster, lief ein ausstehender Schritt von `KanteScope` oder `KanteDialog` darauf und schrieb einen `TypeError` ins Log, im Test bis zu 14-mal. Gefunden in Mitori.

![Diagramm: ein ausstehender Schritt läuft, nachdem der Garbage Collector seine Funktion nahm, und schreibt einen TypeError; jetzt prüft er und wird übersprungen](https://shrippen.github.io/Kante/shots/release-1.66-pending-step.svg)

Alle Änderungen: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#fixed-in-kante-166

## [1.65.0] — 2026-11-02

### English

A window that holds a Kante dialog goes down without a crash.

#### Fixed
- An app crashed when a window with a `KanteDialog`, or a dialog with `KanteDialogSkin`, in it went down and the garbage collector took it: the dialog gave its old background back while Qt was already deleting it. lmix had to take its page windows down by hand for it.

![Diagram: before, the dialog's bindings give the old background back to a popup Qt is deleting, a crash; now they give nothing back](https://shrippen.github.io/Kante/shots/release-1.65-teardown.svg)

All changes: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#fixed-in-kante-165

### Deutsch

Ein Fenster mit einem Kante-Dialog darin geht ohne Absturz zu.

#### Behoben
- Eine App stürzte ab, wenn ein Fenster mit einem `KanteDialog` oder einem Dialog mit `KanteDialogSkin` darin abgebaut wurde und der Garbage Collector es nahm: Der Dialog gab seinen alten Hintergrund zurück, während Qt ihn schon löschte. lmix musste seine Seitenfenster dafür von Hand abbauen.

![Diagramm: bisher geben die Bindings des Dialogs den alten Hintergrund an ein Popup zurück, das Qt gerade löscht, ein Absturz; jetzt geben sie nichts zurück](https://shrippen.github.io/Kante/shots/release-1.65-teardown.svg)

Alle Änderungen: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#fixed-in-kante-165

## [1.64.0] — 2026-11-02

### English

The heat grid keeps the focus where it was and fills a width; bar charts can start their scale above zero.

#### New
- Heat grids can fill their width: a fixed number of columns shares the room, with square cells as large as it allows. Built for Mitori's forms, eight a row on a phone and eleven on a tablet.
- Bar charts can start their scale above zero, so an average from 1 to 4 has an axis from 1 to 4. A bar on the lowest value can keep a small height, so it still shows; the read-out says its real value. Built for Mitori's exam mode.
- The row names of a heat grid can take another font, so long technique names stay readable on a phone.

#### Improved
- Level 0 of a heat grid and its legend key have the same, clearer frame, so level 0 stands apart from the page and from a blank place.

#### Fixed
- When the focused cell of a heat grid turned into a blank place, the focus jumped to the first cell and the view to the start; now it moves to the nearest cell.
- When all cells turned blank while one had the focus, Tab went backwards and the app logged a warning; now Tab goes on.
- A cell the app chose in two steps (first the row, then the column) was moved to the first cell in between when the grid did not have the focus; now it stays.

![Techniques by attack with readable names, level 0 in the legend with its word, a focused cell](https://shrippen.github.io/Kante/shots/release-1.64-technique-map.png)

![Twelve forms filling the width, eight a row; beside them the average per round on an axis from 1 to 4](https://shrippen.github.io/Kante/shots/release-1.64-forms-exam.png)

All changes: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-164

### Deutsch

Das Wärmeraster behält den Fokus, wo er war, und füllt eine Breite; Balkendiagramme können ihre Skala über null beginnen.

#### Neu
- Wärmeraster können ihre Breite füllen: Eine feste Zahl von Spalten teilt sich den Platz, mit quadratischen Zellen, so groß er es erlaubt. Gebaut für Mitoris Formen, acht je Reihe auf dem Handy und elf auf dem Tablet.
- Balkendiagramme können ihre Skala über null beginnen, so hat ein Schnitt von 1 bis 4 eine Achse von 1 bis 4. Ein Balken auf dem kleinsten Wert kann eine kleine Höhe behalten und bleibt so sichtbar; die Ablesung nennt seinen echten Wert. Gebaut für Mitoris Prüfungsmodus.
- Die Zeilennamen eines Wärmerasters können eine andere Schrift nehmen, so bleiben lange Technik-Namen auf dem Handy lesbar.

#### Verbessert
- Stufe 0 eines Wärmerasters und ihr Legenden-Schlüssel haben denselben, deutlicheren Rahmen, so hebt sich Stufe 0 von der Seite und von einem leeren Platz ab.

#### Behoben
- Wurde die Zelle mit dem Fokus zu einem leeren Platz, sprang der Fokus auf die erste Zelle und die Ansicht an den Anfang; jetzt geht er zur nächstgelegenen Zelle.
- Wurden alle Zellen leer, während eine den Fokus hatte, ging Tab rückwärts und die App schrieb eine Warnung; jetzt geht Tab weiter.
- Eine Zelle, die die App in zwei Schritten wählte (erst die Zeile, dann die Spalte), wurde dazwischen auf die erste Zelle gesetzt, wenn das Raster keinen Fokus hatte; jetzt bleibt sie.

![Techniken je Angriff mit lesbaren Namen, Stufe 0 mit ihrem Wort in der Legende, eine Zelle mit Fokus](https://shrippen.github.io/Kante/shots/release-1.64-technique-map.png)

![Zwölf Formen, die die Breite füllen, acht je Reihe; daneben der Schnitt je Runde auf einer Achse von 1 bis 4](https://shrippen.github.io/Kante/shots/release-1.64-forms-exam.png)

Alle Änderungen: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-164

## [1.63.0] — 2026-11-02

### English

A heat grid with labels: rows, columns, a number in every cell and a legend, also for wide grids on a phone.

#### New
- `KanteHeatGrid`: rows × columns on the heat scale, with row and column labels, the value as a number in each cell, a legend with the value of each level, a tooltip per cell and keyboard focus (arrows, Enter). Screen readers hear each cell by name. Built for Kontra's fretboard quiz (hits per string and fret); `KanteHeatmap` stays the unlabelled grid of days.
- Wide grids fit a phone: the cells scroll sideways while the row names stay, with a scroll bar, and the focused cell stays in sight. Column names can stand upright, so long names allow narrow columns; long row names are cut to a width with the full name as a tooltip. Built for Mitori's technique map (techniques × attacks).
- Levels 0 to 4 as steps, with a word per level in the legend, and blank places where there is nothing to show; level 0 keeps a fine frame, so it stays apart from a blank place. The focus ring stands out on every level, also on the strongest, which is filled with the focus colour.

![Hits per string and fret, a number in every cell, the legend below](https://shrippen.github.io/Kante/shots/release-1.63-heatgrid.png)

![Techniques by attack with upright attack names, levels 1 to 4, blank places, a scroll bar and a focused cell](https://shrippen.github.io/Kante/shots/release-1.63-technique-map.png)

All changes: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-163

### Deutsch

Ein Wärmeraster mit Beschriftung: Zeilen, Spalten, eine Zahl in jeder Zelle und eine Legende, auch für breite Raster auf dem Handy.

#### Neu
- `KanteHeatGrid`: Zeilen × Spalten auf der Wärmeskala, mit Zeilen- und Spaltenbeschriftung, dem Wert als Zahl in jeder Zelle, einer Legende mit dem Wert jeder Stufe, einem Tooltip je Zelle und Tastaturfokus (Pfeile, Enter). Screenreader lesen jede Zelle mit Namen vor. Gebaut für Kontras Griffbrett-Quiz (Treffer je Saite und Bund); `KanteHeatmap` bleibt das unbeschriftete Raster der Tage.
- Breite Raster passen aufs Handy: Die Zellen scrollen waagerecht, die Zeilennamen bleiben stehen, eine Scrollleiste zeigt die Stelle, und die Zelle mit dem Fokus bleibt im Blick. Spaltennamen können hochkant stehen, so erlauben lange Namen schmale Spalten; lange Zeilennamen werden auf eine Breite gekürzt, der ganze Name steht im Tooltip. Gebaut für Mitoris Technik-Landkarte (Techniken × Angriffe).
- Stufen 0 bis 4 als Schritte, mit einem Wort je Stufe in der Legende, und leere Plätze, wo es nichts zu zeigen gibt; Stufe 0 behält einen feinen Rahmen und bleibt so von einem leeren Platz zu unterscheiden. Der Fokusrahmen ist auf jeder Stufe zu sehen, auch auf der stärksten, die in der Fokusfarbe gefüllt ist.

![Treffer je Saite und Bund, eine Zahl in jeder Zelle, darunter die Legende](https://shrippen.github.io/Kante/shots/release-1.63-heatgrid.png)

![Techniken je Angriff mit hochkanten Angriffsnamen, Stufen 1 bis 4, leeren Plätzen, einer Scrollleiste und einer Zelle mit Fokus](https://shrippen.github.io/Kante/shots/release-1.63-technique-map.png)

Alle Änderungen: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-163

## [1.62.1] — 2026-11-02

### English

The practice calendar sits right also in a wide layout, and a single week names its own month.

#### Fixed
- Right to left, `KanteCalendarHeatmap` stayed at the left edge when a layout gave it more width than it needs.
- A calendar of one week ending on 30 November was labelled December.

All changes: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#fixed-in-kante-1621

### Deutsch

Der Übungskalender steht auch in einem breiten Layout richtig, und eine einzelne Woche nennt ihren eigenen Monat.

#### Behoben
- Von rechts nach links blieb `KanteCalendarHeatmap` am linken Rand, wenn ein Layout ihr mehr Breite gab, als sie braucht.
- Ein Kalender von einer Woche, die am 30. November endet, war mit Dezember beschriftet.

Alle Änderungen: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#fixed-in-kante-1621

## [1.62.0] — 2026-11-02

### English

Practice days on a calendar, with weekdays, months and a tooltip per day.

#### New
- `KanteCalendarHeatmap` shows days on a calendar grid: a column per week, weekday names at the side, the month's name above the week it begins in. Each day is coloured by its level like the heatmap; hovering or tapping it shows the date and a text, screen readers hear the date in full. Right to left, the newest week is on the left.

![Twenty-six weeks of practice days in four shades of teal, weekdays at the left, months above, below a legend from 1–2 techniques to 10 and more](https://shrippen.github.io/Kante/shots/release-1.62-calendar.png)

All changes: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-162

### Deutsch

Übungstage auf einem Kalender, mit Wochentagen, Monaten und einem Tooltip je Tag.

#### Neu
- `KanteCalendarHeatmap` zeigt Tage auf einem Kalenderraster: eine Spalte je Woche, Wochentage an der Seite, der Monatsname über der Woche, in der er beginnt. Jeder Tag hat die Farbe seiner Stufe wie in der Heatmap; beim Darüberfahren oder Antippen zeigt er Datum und Text, Bildschirmleser hören das volle Datum. Von rechts nach links steht die neueste Woche links.

![Sechsundzwanzig Wochen Übungstage in vier Abstufungen von Petrol, links die Wochentage, oben die Monate, darunter eine Legende von 1–2 Techniken bis 10 und mehr](https://shrippen.github.io/Kante/shots/release-1.62-calendar.png)

Alle Änderungen: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-162

## [1.61.1] — 2026-11-02

### English

A tap in a sheet stays in the sheet.

#### Fixed
- A `KanteListRow` under a modal sheet or dialog took taps meant for it, when the tap landed on a `TapHandler` such as the buttons of `KanteLevelPicker`. In Mitori a rating in the technique sheet also opened the row underneath.

All changes: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#fixed-in-kante-1611

### Deutsch

Ein Tipp in einem Blatt bleibt im Blatt.

#### Behoben
- Eine `KanteListRow` unter einem modalen Blatt oder Dialog nahm Tipps an, die ihm galten, wenn der Tipp auf einem `TapHandler` landete, etwa den Knöpfen von `KanteLevelPicker`. In Mitori öffnete eine Einschätzung im Technik-Blatt zugleich die Zeile darunter.

Alle Änderungen: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#fixed-in-kante-1611

## [1.61.0] — 2026-11-02

### English

Shares by level get colours from one scale and a legend that explains them.

#### New
- `KanteLegend` explains a chart: a key and a word per item, wrapping when narrow.
- `KanteStyle.levelColor` gives the colour of a level on a scale, the same as the heatmap's, for shares by level.
- Parts of a stacked `KanteProgressBar` show their `text` as a tooltip and name it for screen readers.

![A bar of shares by level in four steps of the focus colour, below it the legend with counts](https://shrippen.github.io/Kante/shots/release-1.61-legend.png)

All changes: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-161

### Deutsch

Anteile je Stufe bekommen Farben aus einer Skala und eine Legende, die sie erklärt.

#### Neu
- `KanteLegend` erklärt ein Diagramm: ein Farbfeld und ein Wort je Eintrag, bei wenig Platz umbrochen.
- `KanteStyle.levelColor` liefert die Farbe einer Stufe auf einer Skala, dieselbe wie in der Heatmap, für Anteile je Stufe.
- Teile einer gestapelten `KanteProgressBar` zeigen ihren `text` als Tooltip und nennen ihn Bildschirmlesern.

![Eine Leiste mit Anteilen je Stufe in vier Stufen der Fokusfarbe, darunter die Legende mit Anzahlen](https://shrippen.github.io/Kante/shots/release-1.61-legend.png)

Alle Änderungen: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-161

## [1.60.0] — 2026-11-02

### English

Kante can show and pick a level of four, for ratings such as how well a technique sits.

#### New
- `KanteLevelDots` shows a level as dots, such as how well a technique sits (3 of 4), small enough for a list row.
- `KanteLevelPicker` picks a level 1 to 4 with large buttons, number and word; a tap on the chosen level counts again. Mitori rates its techniques with it.

![A list with dots per technique, below four buttons 1 to 4 with 3 chosen](https://shrippen.github.io/Kante/shots/release-1.60-levels.png)

All changes: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-160

### Deutsch

Kante kann eine Stufe von vier zeigen und wählen lassen, für Einschätzungen wie die, wie sicher eine Technik sitzt.

#### Neu
- `KanteLevelDots` zeigt eine Stufe als Punkte, etwa wie sicher eine Technik sitzt (3 von 4), klein genug für eine Listenzeile.
- `KanteLevelPicker` wählt eine Stufe von 1 bis 4 mit großen Knöpfen, Zahl und Wort; ein Tipp auf die gewählte Stufe zählt erneut. Mitori schätzt damit seine Techniken ein.

![Eine Liste mit Punkten je Technik, darunter vier Knöpfe 1 bis 4, 3 gewählt](https://shrippen.github.io/Kante/shots/release-1.60-levels.png)

Alle Änderungen: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-160

## [1.59.0] — 2026-11-01

### English

Kante gets the pieces for a video player and a start menu of tiles.

#### New
- `KanteTransportBar` for video: fixed tempi as segments (25, 50, 75, 100 %), buttons for single frames back and on (keys , and .), and the metronome and count-in can be hidden. Mitori's player uses it for the exam videos.
- `KanteOptionTile` as a launch tile: with `checkable: false` it opens something and is never chosen; `glyph` shows a character such as a kanji in place of the icon.

#### Improved
- Right to left, the transport bar keeps its order: it runs along time like a timeline, and its marks point the right way.

![Three launch tiles with kanji, below a transport bar with single frames and four tempi](https://shrippen.github.io/Kante/shots/release-1.59-video.png)

All changes: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-159

### Deutsch

Kante bekommt die Bausteine für einen Videoplayer und ein Startmenü aus Kacheln.

#### Neu
- `KanteTransportBar` für Video: feste Tempi als Segmente (25, 50, 75, 100 %), Knöpfe für einzelne Bilder zurück und vor (Tasten , und .), Metronom und Einzählen lassen sich ausblenden. Der Player von Mitori nutzt sie für die Prüfungsvideos.
- `KanteOptionTile` als Startkachel: mit `checkable: false` öffnet sie etwas und wird nie gewählt; `glyph` zeigt statt des Symbols ein Zeichen, etwa ein Kanji.

#### Verbessert
- Von rechts nach links behält die Transportleiste ihre Reihenfolge: Sie folgt der Zeit wie eine Zeitleiste, und ihre Marken zeigen in die richtige Richtung.

![Drei Startkacheln mit Kanji, darunter eine Transportleiste mit Einzelbildern und vier Tempi](https://shrippen.github.io/Kante/shots/release-1.59-video.png)

Alle Änderungen: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-159

## [1.58.0] — 2026-10-30

### English

A dialog can have buttons of its own at the start of its footer.

#### New
- `KanteDialog` gets `footerStart`: the app's own buttons at the start of the footer, before Close or Ok and apart from them, in every style; right to left they stand at the right. lmix puts "Shortcuts…" there in its keys overview; before, it had to rename the Help button.

![An own button at the start of the footer, Close at its end](https://shrippen.github.io/Kante/shots/release-1.58-footer.png)

All changes: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-158

### Deutsch

Ein Dialog kann eigene Knöpfe am Anfang seines Fußes haben.

#### Neu
- `KanteDialog` bekommt `footerStart`: die eigenen Knöpfe der App am Anfang des Fußes, vor Schließen oder Ok und abgesetzt davon, in jedem Stil; von rechts nach links stehen sie rechts. lmix setzt dort „Belegungen…“ in seine Tastenübersicht; vorher musste es den Hilfe-Knopf umbenennen.

![Ein eigener Knopf am Anfang des Fußes, Schließen am Ende](https://shrippen.github.io/Kante/shots/release-1.58-footer.png)

Alle Änderungen: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-158

## [1.57.0] — 2026-10-30

### English

A menu row gets room at its end.

#### New
- `KanteMenuItem` gets `trailing`: items after the value, such as ◀ ▶ of a direction or the lengths as segments; they take their own clicks.

![An effect menu: the direction as ◀ ▶ and the lengths as segments at the row's end](https://shrippen.github.io/Kante/shots/release-1.57-menu.png)

All changes: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-157

### Deutsch

Eine Menüzeile bekommt Platz an ihrem Ende.

#### Neu
- `KanteMenuItem` bekommt `trailing`: Inhalt hinter dem Wert, etwa ◀ ▶ einer Richtung oder die Dauern als Segmente; er nimmt seine Klicks selbst an.

![Ein Effektmenü: die Richtung als ◀ ▶ und die Dauern als Segmente am Zeilenende](https://shrippen.github.io/Kante/shots/release-1.57-menu.png)

Alle Änderungen: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-157

## [1.56.0] — 2026-10-30

### English

Line weights, markers, tint levels and the sizes of an hour grid are Kante roles now, so an app that draws a timeline or a board by hand needs no sizes of its own.

#### New
- `KanteStyle` gets line weights for borders (1), marking lines (2) and the colour edge of an entry (3), in every style.
- Markers, meters and swatches have a size: day dots and legend keys square in the Kante style, a thin meter for a day's load, a colour key for a legend.
- Four tint levels (wash, fill, strong fill, edge) for a colour that is data, such as a project's, and opacities for something done or out of range.
- An hour grid and a month cell get their sizes: the height of a minute and of an entry line.
- The web gets the same weights and levels as tokens (`--line-*`, `--level-*`).

#### Fixed
- A combo box in the Kante style no longer cuts its value short when the platform style sizes it („Erledigu…“ in Kurrent's heatmap): it is as wide as its widest entry, at least `KanteStyle.comboMinimumWidth`, and follows the font.

![An hour grid drawn from the roles: grid lines, free time, a planned block with its colour edge, the now line, day dots, a load meter and the four tint levels](https://shrippen.github.io/Kante/shots/release-1.56-lines.png)

All changes: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-156

### Deutsch

Linienstärken, Marker, Tönungsstufen und die Maße eines Stundenrasters sind jetzt Rollen von Kante, damit eine App, die eine Zeitleiste oder ein Brett selbst zeichnet, keine eigenen Größen braucht.

#### Neu
- `KanteStyle` bekommt Linienstärken für Ränder (1), markierende Linien (2) und die Farbkante eines Eintrags (3), in jedem Stil.
- Marker, Messbalken und Farbfelder haben eine Größe: Tagespunkte und Legendenzeichen im Stil Kante eckig, ein schmaler Balken für die Auslastung eines Tages, ein Farbfeld für eine Legende.
- Vier Tönungsstufen (Hauch, Fläche, starke Fläche, Rand) für eine Farbe, die Daten zeigt, etwa die eines Projekts, und Deckkräfte für Erledigtes und für das, was außerhalb liegt.
- Stundenraster und Monatszelle bekommen ihre Maße: die Höhe einer Minute und einer Eintragszeile.
- Das Web bekommt dieselben Stärken und Stufen als Tokens (`--line-*`, `--level-*`).

#### Behoben
- Ein Auswahlfeld im Stil Kante schneidet seinen Wert nicht mehr ab, wenn der Plattformstil seine Breite bestimmt („Erledigu…“ in Kurrents Heatmap): Es ist so breit wie sein längster Eintrag, mindestens `KanteStyle.comboMinimumWidth`, und folgt der Schrift.

![Ein Stundenraster aus den Rollen: Rasterlinien, freie Zeit, ein geplanter Block mit Farbkante, die Jetzt-Linie, Tagespunkte, ein Auslastungsbalken und die vier Tönungsstufen](https://shrippen.github.io/Kante/shots/release-1.56-lines.png)

Alle Änderungen: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-156

## [1.55.0] — 2026-10-30

### English

Dialogs come in three widths, and a destructive question is red.

#### New
- `KanteDialog` gets `size`: Small, Medium and Large, at most 90 % of the window.
- `KanteDialog` gets `destructive`: the bar and the accept button (Ok, or Yes of a yes/no question) in the negative colour, Cancel before it.
- `KanteButton` gets `destructive`: a Normal or Quiet button with red text in the Kante style, for a removal that should not outweigh the actions beside it.

#### Fixed
- `KanteDialog`'s `acceptText` holds in every language: in German the button read „OK“, because the button box sets its standard texts again once the translations are in.

![A destructive question: red bar, the button names what goes, Cancel first](https://shrippen.github.io/Kante/shots/release-1.55-dialog.png)

All changes: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-155

### Deutsch

Dialoge gibt es in drei Breiten, und eine destruktive Frage ist rot.

#### Neu
- `KanteDialog` bekommt `size`: Small, Medium und Large, höchstens 90 % des Fensters.
- `KanteDialog` bekommt `destructive`: Balken und Bestätigungsknopf (Ok, oder Ja einer Ja/Nein-Frage) in der Warnfarbe, Abbrechen davor.
- `KanteButton` bekommt `destructive`: ein Normal- oder Quiet-Knopf mit roter Schrift im Stil Kante, für ein Entfernen, das die Aktionen daneben nicht überragen soll.

#### Behoben
- `acceptText` von `KanteDialog` hält in jeder Sprache: Auf Deutsch hieß der Knopf „OK“, weil die Knopfleiste ihre Standardtexte neu setzt, sobald die Übersetzungen geladen sind.

![Eine destruktive Frage: roter Balken, der Knopf nennt, was geht, Abbrechen zuerst](https://shrippen.github.io/Kante/shots/release-1.55-dialog.png)

Alle Änderungen: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-155

## [1.54.0] — 2026-10-30

### English

The page bar can be lower, down to a coloured strip, and the month grid marks its days.

#### New
- `KantePageBar` gets `density`: Compact (lower, smaller labels; it grows for a small button at its end) and Band (one segment per page, the others half as high; the name as tooltip). lmix's operators want the room for their inputs.
- `KanteCalendarGrid` marks days with up to three dots (`dots`) and tints a range of days (`rangeFrom`, `rangeTo`), as Kurrent's Agenda needs for appointments, tasks and the days a view shows.

![The page bar in Normal, Compact and Band](https://shrippen.github.io/Kante/shots/release-1.54-pagebar.png)

![Day dots and a range in the month grid](https://shrippen.github.io/Kante/shots/release-1.54-calendar.png)

All changes: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-154

### Deutsch

Die Seitenleiste kann niedriger sein, bis hin zu einem Farbband, und das Monatsraster markiert seine Tage.

#### Neu
- `KantePageBar` bekommt `density`: Compact (niedriger, kleinere Schrift; wächst für einen kleinen Knopf am Ende) und Band (ein Abschnitt je Seite, die übrigen halb so hoch; der Name als Tooltip). Wer lmix bedient, braucht den Platz für die Inputs.
- `KanteCalendarGrid` markiert Tage mit bis zu drei Punkten (`dots`) und tönt einen Zeitraum (`rangeFrom`, `rangeTo`), wie ihn Kurrents Agenda für Termine, Aufgaben und die gezeigten Tage braucht.

![Die Seitenleiste in Normal, Compact und Band](https://shrippen.github.io/Kante/shots/release-1.54-pagebar.png)

![Tagespunkte und ein Zeitraum im Monatsraster](https://shrippen.github.io/Kante/shots/release-1.54-calendar.png)

Alle Änderungen: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-154

## [1.53.0] — 2026-10-29

### English

Every row of a list takes a click again.

#### Fixed
- `KanteListRow` in a scrolling list reacted only on its first row; a click on any other row did nothing (Qt 6.11).
- `KanteScope` no longer logs a script error when a page or dialog closes right after its content changed.

All changes: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-153

### Deutsch

Jede Zeile einer Liste nimmt wieder einen Klick an.

#### Behoben
- `KanteListRow` in einer scrollbaren Liste reagierte nur in der ersten Zeile; ein Klick auf jede andere Zeile blieb ohne Wirkung (Qt 6.11).
- `KanteScope` meldet keinen Skriptfehler mehr, wenn eine Seite oder ein Dialog gleich nach einer Änderung ihres Inhalts schließt.

Alle Änderungen: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-153

## [1.52.0] — 2026-10-28

### English

The workbench desk stays in view beside a long list.

#### Fixed
- `.bench-desk` moves along while the list scrolls. Before, a click on an entry far down showed its desk at the top of the page, out of view. A desk taller than the window scrolls itself; on a phone nothing changes.

All changes: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-152

### Deutsch

Die Arbeitsfläche der Werkbank bleibt neben einer langen Liste im Blick.

#### Behoben
- `.bench-desk` wandert mit, während die Liste scrollt. Vorher stand die Arbeitsfläche nach einem Klick auf einen Eintrag weit unten oben auf der Seite, außer Sicht. Ist sie höher als das Fenster, scrollt sie selbst; am Telefon ändert sich nichts.

Alle Änderungen: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-152

## [1.51.0] — 2026-10-28

### English

Kontra's QA of 28 October: a sidebar that stays dark in Kante on a light system, sheets that keep the keyboard, string colours that read at the beamer and tell apart with deuteranopia, and histogram bars a screen reader can read. For players at 200 % with a keyboard and a screen reader, for the teacher at the beamer and for beginners on a light desktop.

#### New
- `KanteFocusTrap`: while a sheet in the page is open, Tab and Shift+Tab stay inside it and the page behind takes no focus (or is hidden from screen readers too); closed, the focus goes back to the control the app names. Kontra's run summary let Tab run on into the sidebar.
- `KanteScope.popup`: a drawer's ground takes the Kante colours with its entries. A Kirigami sidebar was white below its entries, "close sidebar" at 1.4:1.

#### Improved
- String colours on a light ground (Leinen and Kante Light): raspberry, blue, ochre and strong text for the four bass strings, at least 4.5:1 and apart from each other with deuteranopia. The A string was 1.7:1 at the beamer, purple and cyan looked alike with deuteranopia. The tab draws its string lines in full colour there. Dark Kante keeps its colours; Kante Light on a dark system now takes the dark palette's string colours instead of the platform's.
- Screen readers hear every bar of the timing histogram with its range and count: "−20 bis −10 ms: 3 Noten" (`binText`, translatable). Before they heard only "early" and "late".

#### Fixed
- `KanteScope` reaches disabled items: Kirigami gave them the platform's colours, so in Kante on a light system a disabled sidebar entry stood at 1.7:1 and separators white. Kante Light and System keep the platform's look, and an item with colours of its own keeps them.
- `KanteCallout` with a title only draws no empty line under it (it was about 40 px too tall).
- `KanteListRow` with a "?" at its end: Tab reaches the row and then the "?", Shift+Tab from the "?" goes to its row. Once the "?" had the focus, the row was skipped both ways.

#### Note
- Apps that theme a drawer pass it as `popup`: `KanteScope { target: drawer.contentItem; popup: drawer }`. Leinen's string colours change for every app that shows strings.

![Before (left) and after (right): sidebar in Kante on a light system, callout with a title only, string colours in Kante Light](https://shrippen.github.io/Kante/shots/release-1.51-qa.png)

All changes: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-151

### Deutsch

Kontras QA vom 28. Oktober: eine Seitenleiste, die in Kante auf hellem System dunkel bleibt, Blätter, die die Tastatur behalten, Saitenfarben, die am Beamer lesbar und mit Deuteranopie unterscheidbar sind, und Histogramm-Balken, die ein Screenreader vorliest. Für alle, die bei 200 % mit Tastatur und Screenreader spielen, für die Lehrkraft am Beamer und für Einsteiger auf einem hellen Desktop.

#### Neu
- `KanteFocusTrap`: Solange ein Blatt in der Seite offen ist, bleiben Tab und Umschalt+Tab darin, und die Seite dahinter nimmt keinen Fokus (oder ist auch für Screenreader ausgeblendet); geschlossen, geht der Fokus zu dem Bedienelement, das die App nennt. In Kontras Auswertung lief Tab weiter in die Seitenleiste.
- `KanteScope.popup`: Der Grund einer Seitenleiste nimmt mit ihren Einträgen die Kante-Farben. Eine Kirigami-Seitenleiste war unter den Einträgen weiß, „Seitenleiste schließen“ stand bei 1,4:1.

#### Verbessert
- Saitenfarben auf hellem Grund (Leinen und Kante Light): Himbeere, Blau, Ocker und starke Schrift für die vier Basssaiten, mindestens 4,5:1 und auch mit Deuteranopie voneinander unterscheidbar. Die A-Saite stand am Beamer bei 1,7:1, Lila und Cyan sahen mit Deuteranopie gleich aus. Die Tabulatur zeichnet ihre Saitenlinien dort in voller Farbe. Dunkles Kante behält seine Farben; Kante Light auf dunklem System nimmt jetzt die Saitenfarben der dunklen Palette statt der Plattform.
- Screenreader nennen jeden Balken des Timing-Histogramms mit Bereich und Anzahl: „−20 bis −10 ms: 3 Noten“ (`binText`, übersetzbar). Vorher hörten sie nur „früh“ und „spät“.

#### Behoben
- `KanteScope` erreicht gesperrte Elemente: Kirigami gab ihnen die Farben der Plattform, so stand in Kante auf hellem System ein gesperrter Eintrag der Seitenleiste bei 1,7:1 und Trennlinien weiß. Kante Light und System behalten das Aussehen der Plattform, und ein Element mit eigenen Farben behält sie.
- `KanteCallout` mit nur einem Titel zeichnet keine leere Zeile darunter (er war etwa 40 px zu hoch).
- `KanteListRow` mit einem „?“ am Ende: Tab erreicht die Zeile und dann das „?“, Umschalt+Tab vom „?“ geht zu seiner Zeile. Hatte das „?“ einmal den Fokus, wurde die Zeile in beide Richtungen übersprungen.

#### Hinweis
- Apps, die eine Seitenleiste einfärben, geben sie als `popup` mit: `KanteScope { target: drawer.contentItem; popup: drawer }`. Die Saitenfarben in Leinen ändern sich für jede App, die Saiten zeigt.

Alle Änderungen: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-151

## [1.50.0] — 2026-10-28

### English

Rehearsal marks: tab, notation and the lanes show where Intro, verse, chorus or part B begin, in a framed box over the first bar of each part. For players who find their way in a song by its parts, and for a teacher at the beamer saying "from the chorus".

#### New
- `KanteRehearsalMark`: the name of a part in a framed box, with the small cut in Kante and Kante Light, square in System. A long name is cut short with "…" instead of running into the next mark; screen readers hear all of it ("Teil Refrain · B").
- A bar's `section` in `KanteTabStaff`, `KanteBassStaff`, `KanteTabLane` and `KanteKeyLane` puts the mark over that bar. Several names of one bar are joined: "Refrain · B" (`KanteStyle.rehearsalText`).
- Screen readers hear the part being played along with the bar.

#### Note
- Only songs with sections change: tab, notation and the tab lane move down by the row of the marks (in the key lane the mark sits right of the bar number, nothing moves). Without `section` the layout stays as it was.

![Rehearsal marks in tab, notation and lane, in Kante and Leinen](https://shrippen.github.io/Kante/shots/release-1.50-probenzeichen.png)

All changes: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-150

### Deutsch

Probenzeichen: Tabulatur, Noten und die Lanes zeigen, wo Intro, Strophe, Refrain oder Teil B beginnen, in einem gerahmten Kasten über dem ersten Takt jedes Teils. Für alle, die sich in einem Stück an seinen Teilen orientieren, und für die Lehrkraft am Beamer, die „ab dem Refrain“ sagt.

#### Neu
- `KanteRehearsalMark`: der Name eines Teils in einem gerahmten Kasten, mit der kleinen Schnittecke in Kante und Kante Light, eckig in System. Ein langer Name wird mit „…“ gekürzt, statt in das nächste Zeichen zu laufen; Screenreader hören ihn ganz („Teil Refrain · B“).
- Das Feld `section` eines Takts in `KanteTabStaff`, `KanteBassStaff`, `KanteTabLane` und `KanteKeyLane` setzt das Zeichen über diesen Takt. Mehrere Namen eines Takts werden zusammengefasst: „Refrain · B“ (`KanteStyle.rehearsalText`).
- Screenreader nennen mit dem Takt den Teil, der gerade läuft.

#### Hinweis
- Nur Stücke mit Teilen ändern sich: Tabulatur, Noten und die Tab-Lane rücken um die Zeile der Zeichen nach unten (in der Tasten-Lane steht das Zeichen rechts neben der Taktnummer, dort rückt nichts). Ohne `section` bleibt das Layout, wie es war.

Alle Änderungen: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-150

## [1.49.0] — 2026-10-28

### English

For players on the keyboard alone, at 200 % and with deuteranopia: Return presses buttons, the focus stays in view, a wrong note has a frame.

#### New
- `KanteFocusFollow` scrolls a long page so the focused control is in view.
- `KanteSteps.skipped`: a skipped step shows a dash, not the done check. Bar charts and the timing histogram name their value axis.

#### Fixed
- Return and Enter press a focused `KanteButton` or `KanteToolButton`; before, only Space did.
- A wrong note in the tab and key lanes is framed; with deuteranopia its red looked like the D string's ochre.

![Skipped step, framed wrong note, axis title, in Kante and Leinen](https://shrippen.github.io/Kante/shots/release-1.49-qa.png)

All changes: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-149

### Deutsch

Für alle, die nur mit der Tastatur arbeiten, bei 200 % und mit Deuteranopie: Return drückt Knöpfe, der Fokus bleibt sichtbar, ein falscher Ton hat einen Rahmen.

#### Neu
- `KanteFocusFollow` scrollt eine lange Seite, sodass das fokussierte Element sichtbar ist.
- `KanteSteps.skipped`: Ein übersprungener Schritt zeigt einen Strich statt des Hakens. Balkendiagramme und das Timing-Histogramm beschriften ihre Werteachse.

#### Behoben
- Return und Enter drücken einen fokussierten `KanteButton` oder `KanteToolButton`; vorher ging nur die Leertaste.
- Ein falscher Ton in Tab- und Tasten-Lane hat einen Rahmen; mit Deuteranopie sah sein Rot wie das Ocker der D-Saite aus.

Alle Änderungen: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-149

## [1.48.0] — 2026-10-27

### English

A workbench: a list to scan beside a desk for one entry, receipts to pick, and a bar that shows what is left of an amount.

#### New
- `.bench` with `.bench-list` and `.bench-desk`. Each entry shows in two lines and a bar how complete it is; the current one is cyan. On a phone the desk goes under the list.
- `.pick`: a receipt card with a preview, a radio or check box and a score. `.field-origin` says where a value came from, `dl.kv` lists what was read.
- `.sumbar`: parts of an amount in their colours, the rest hatched, the rest in red or green.

![List and desk](https://shrippen.github.io/Kante/shots/release-1.48-bench.png)

![Pick and sum bar, in Kante and Leinen](https://shrippen.github.io/Kante/shots/release-1.48-parts.png)

All changes: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-148

### Deutsch

Eine Werkbank: eine Liste zum Überfliegen neben einer Arbeitsfläche für einen Eintrag, Belege zum Auswählen und ein Balken, der zeigt, was von einem Betrag übrig ist.

#### Neu
- `.bench` mit `.bench-list` und `.bench-desk`. Jeder Eintrag zeigt in zwei Zeilen und einem Balken, wie vollständig er ist; der aktuelle ist cyan. Am Telefon steht die Arbeitsfläche unter der Liste.
- `.pick`: eine Belegkarte mit Vorschau, Radio oder Häkchen und Wertung. `.field-origin` sagt, woher ein Wert kommt, `dl.kv` listet, was gelesen wurde.
- `.sumbar`: die Teile eines Betrags in ihren Farben, der Rest schraffiert, der Rest in Rot oder Grün.

Alle Änderungen: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-148

## [1.47.0] — 2026-10-27

### English

Waiting gets one look: a bar on top, the clicked link runs a light, old content dims.

#### New
- `.page-load`, `.is-pending` and `aria-busy` regions. They show only after 150 ms, so fast answers stay calm.
- `.loading` (squares plus a word), `.btn-status` (a reserved line under buttons) and `.step-time` for live steps.

![Page load bar and pending link, in Kante and Leinen](https://shrippen.github.io/Kante/shots/release-1.47-page.png)

![Busy region, loading word, button status and step time](https://shrippen.github.io/Kante/shots/release-1.47-busy.png)

All changes: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-147

### Deutsch

Warten sieht überall gleich aus: ein Balken oben, ein Lauflicht um den geklickten Link, alter Inhalt wird blass.

#### Neu
- `.page-load`, `.is-pending` und Bereiche mit `aria-busy`. Sie erscheinen erst nach 150 ms, schnelle Antworten bleiben ruhig.
- `.loading` (Quadrate und ein Wort), `.btn-status` (eine freigehaltene Zeile unter Knöpfen) und `.step-time` für laufende Schritte.

Alle Änderungen: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-147

## [1.46.0] — 2026-10-27

### English

Status cards can be a choice: a period picked by its state.

#### New
- `a.status` with `aria-current`: the chosen card is tinted with a yellow bar at the bottom; its state keeps the bar on top. `.status-row` lines the cards up and wraps them on a phone.

#### Fixed
- A busy outlined button showed its stripes in one small tile that jumped back; they now fill the whole button and march through it.

![Status cards as a choice, in Kante and Leinen](https://shrippen.github.io/Kante/shots/release-1.46-status-choice.png)

![Busy buttons: stripes across the whole button](https://shrippen.github.io/Kante/shots/release-1.46-busy.png)

All changes: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-146

### Deutsch

Statuskarten können eine Auswahl sein: ein Zeitraum, gewählt nach seinem Stand.

#### Neu
- `a.status` mit `aria-current`: Die gewählte Karte ist getönt und hat unten einen gelben Balken; ihr Stand behält den Balken oben. `.status-row` reiht die Karten auf und bricht sie am Telefon um.

#### Behoben
- Ein beschäftigter umrandeter Knopf zeigte seine Streifen in einer kleinen Kachel, die zurücksprang; jetzt füllen sie den ganzen Knopf und wandern durch.

Alle Änderungen: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-146

## [1.45.0] — 2026-10-25

### English

The audio meter no longer hides its size factor.

#### Breaking
- `KanteAudioMeter`: the labels' switch is `showScale`; `scale` is the item's size factor again, as on every `Item`. Old code: a literal `scale: true` or `scale: false` no longer loads (number expected), nor does the page that holds it; a binding loads and goes wrong silently, at 0 the meter shrinks to nothing. Search for `scale:` on every `KanteAudioMeter`.

All changes: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#changed-in-kante-145

### Deutsch

Der Pegelmesser verdeckt seinen Größenfaktor nicht mehr.

#### Inkompatibel
- `KanteAudioMeter`: Die Beschriftung schaltet jetzt `showScale`; `scale` ist wieder der Größenfaktor, wie bei jedem `Item`. Alter Code: Ein Literal `scale: true` oder `scale: false` lädt nicht mehr (Zahl erwartet), und mit ihm die ganze Seite; eine Bindung lädt und läuft still falsch, bei 0 schrumpft der Messer auf nichts. Nach `scale:` an jedem `KanteAudioMeter` suchen.

Alle Änderungen: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#changed-in-kante-145

## [1.44.0] — 2026-10-25

### English

The timing histogram shows the target band.

#### New
- `KanteTimingHistogram`: a target band (for example laid-back, +10 to +30 ms) as a shaded range with dashed edges and a label, so you see where your notes sit against the aim.
- `KanteBarChart`: `ranges` shade any span behind the bars.

![Laid-back aim: the band from +10 to +30 ms (demo data)](https://shrippen.github.io/Kante/shots/release-1.44-band.png)

All changes: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#changed-in-kante-144

### Deutsch

Das Timing-Histogramm zeigt das Ziel-Band.

#### Neu
- `KanteTimingHistogram`: ein Ziel-Band (etwa laid-back, +10 bis +30 ms) als getönter Bereich mit gestrichelten Rändern und Beschriftung; so siehst du, wo deine Töne gegenüber dem Ziel liegen.
- `KanteBarChart`: `ranges` tönen beliebige Bereiche hinter den Balken.

Alle Änderungen: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#changed-in-kante-144

## [1.43.0] — 2026-10-25

### English

Parts for a mixing desk: drag a pane's size, menus with sections and shortcuts, a popover, swatches, option tiles.

#### New
- `KanteSplitHandle`: the grip between two panes; drag, arrows or a double click to the default.
- `KanteMenuItem` and `KanteMenuSection`: menu items with icon, value and shortcut as `KanteKeycap`; headings that group them.
- `KantePopover`: a card at a button for settings that apply at once.
- `KanteSwatchPicker`, `KanteTableHeader`, `KanteOptionTile`; `KanteToast` gets an action (Undo); `KanteDialog` names its accept button (`acceptText`).

#### Fixed
- `KanteSheetSkin`, `KanteMessageSkin`: after leaving Kante a sheet or inline message kept a hidden platform background, as menus did before 1.42.
- `KanteToast` stays while the pointer is over it, then gets its full time again.

![The new parts in Kante (top) and Kante Light](https://shrippen.github.io/Kante/shots/release-1.43-lmix.png)

All changes: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-143

### Deutsch

Bausteine für ein Mischpult: Größen ziehen, Menüs mit Abschnitten und Kürzeln, ein Popover, Farbfelder, Auswahlkacheln.

#### Neu
- `KanteSplitHandle`: der Griff zwischen zwei Bereichen; ziehen, Pfeiltasten oder Doppelklick zurück zum Standard.
- `KanteMenuItem` und `KanteMenuSection`: Menüeinträge mit Icon, Wert und Kürzel als `KanteKeycap`; Überschriften, die sie gruppieren.
- `KantePopover`: eine Karte am Knopf für Einstellungen, die sofort gelten.
- `KanteSwatchPicker`, `KanteTableHeader`, `KanteOptionTile`; `KanteToast` bekommt eine Aktion (Rückgängig); `KanteDialog` benennt seinen Bestätigen-Knopf (`acceptText`).

#### Behoben
- `KanteSheetSkin`, `KanteMessageSkin`: Nach dem Verlassen von Kante blieb der Plattform-Hintergrund eines Sheets oder einer Meldung verborgen, wie bei Menüs vor 1.42.
- `KanteToast` bleibt stehen, solange der Zeiger darauf liegt, und bekommt danach wieder seine volle Zeit.

Alle Änderungen: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-143

## [1.42.0] — 2026-10-25

### English

Menus stay opaque after leaving Kante.

#### Fixed
- `KantePopupSkin`: switching from Kante to Kante Light or System left menus see-through, their items straight over what lay below. The skin now keeps the platform background and draws its card behind the content; a popup without a background gets the card too.

#### Breaking
- `KantePopupSkin`: the property `kanteBackground` is gone, and in Kante `popup.background` is the hidden platform background; the card is `kanteCard`.

![The same menu after leaving Kante, before and after](https://shrippen.github.io/Kante/shots/release-1.42-menu.png)

All changes: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#changed-in-kante-142

### Deutsch

Menüs bleiben deckend, nachdem Kante verlassen wurde.

#### Behoben
- `KantePopupSkin`: Nach dem Wechsel von Kante zu Kante Light oder System waren Menüs durchsichtig, die Einträge lagen direkt über dem Inhalt darunter. Der Skin behält jetzt den Plattform-Hintergrund und zeichnet seine Karte hinter den Inhalt; auch ein Popup ohne Hintergrund bekommt sie.

#### Inkompatibel
- `KantePopupSkin`: Die Property `kanteBackground` entfällt, und in Kante ist `popup.background` der ausgeblendete Plattform-Hintergrund; die Karte heißt `kanteCard`.

Alle Änderungen: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#changed-in-kante-142

## [1.40.0] — 2026-10-24

### English

Staves without notes stay quiet.

#### Fixed
- `KanteTabStaff`, `KanteBassStaff`: emptying the notes during playback logged a `TypeError`; the description for screen readers now waits for the current note.

All changes: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#changed-in-kante-140

### Deutsch

Notenzeilen ohne Noten bleiben still.

#### Behoben
- `KanteTabStaff`, `KanteBassStaff`: Wurden die Noten während der Wiedergabe geleert, meldete die Konsole einen `TypeError`; die Beschreibung für Screenreader wartet jetzt auf den aktuellen Ton.

Alle Änderungen: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#changed-in-kante-140

## [1.39.0] — 2026-10-23

### English

Wizard steps fit narrow windows.

#### Improved
- `KanteSteps`: when the labels no longer fit, only the current step keeps its label; the others show their number or check. Screen readers still hear every step by name.

#### Note
- `KanteSteps` is now an `Item` with the steps in a `Row` (it was the `Row` itself); `model`, `current` and `spacing` stay. Its own width is always the width with every label, also when it is created asynchronously (a `Loader`), so it turns compact only under a width set by a layout.

![The same steps wide and narrow (demo data)](https://shrippen.github.io/Kante/shots/release-1.39-steps.png)

All changes: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#changed-in-kante-139

### Deutsch

Schritte eines Assistenten passen auch in schmale Fenster.

#### Verbessert
- `KanteSteps`: passen die Beschriftungen nicht mehr, behält nur der aktuelle Schritt seine; die anderen zeigen Nummer oder Haken. Screenreader hören weiter jeden Schritt mit Namen.

#### Hinweis
- `KanteSteps` ist jetzt ein `Item` mit den Schritten in einer `Row` (bisher die `Row` selbst); `model`, `current` und `spacing` bleiben. Seine eigene Breite ist immer die mit allen Beschriftungen, auch wenn es asynchron entsteht (ein `Loader`); kompakt wird es nur unter einer Breite, die ein Layout setzt.

Alle Änderungen: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#changed-in-kante-139

## [1.38.0] — 2026-10-23

### English

One main button in the transport: play.

#### Improved
- `KanteTransportBar`: loop, metronome and count-in show on or off by the square before the word alone, no longer as filled buttons next to play. Screen readers hear them as check boxes.

![Metronome and count-in on, loop off: the lamp tells the state (Kante and Leinen)](https://shrippen.github.io/Kante/shots/release-1.38-transport.png)

All changes: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#changed-in-kante-138

### Deutsch

Ein Hauptknopf in der Wiedergabe: Abspielen.

#### Verbessert
- `KanteTransportBar`: Schleife, Metronom und Einzähler zeigen an oder aus nur noch am Kästchen vor dem Wort, nicht mehr als gefüllte Knöpfe neben „Abspielen“. Screenreader lesen sie als Kontrollkästchen.

Alle Änderungen: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#changed-in-kante-138

## [1.37.0] — 2026-10-23

### English

Ghost notes in tab as printed: the fret in parentheses, nothing more.

#### Improved
- `KanteTabLane` and `KanteTabStaff` no longer draw "( )" above a ghost note's parenthesized fret; in sixteenths the two ran together. A technique result frames the fret instead.

![Ghost notes in lane and tab: the fret in parentheses; a result frames it (demo data)](https://shrippen.github.io/Kante/shots/release-1.37-ghost.png)

All changes: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#changed-in-kante-137

### Deutsch

Ghost Notes in der Tabulatur wie gedruckt: der Bund in Klammern, sonst nichts.

#### Verbessert
- `KanteTabLane` und `KanteTabStaff` zeichnen über dem geklammerten Bund einer Ghost Note kein „( )“ mehr; bei Sechzehnteln lief beides ineinander. Ein Technik-Ergebnis rahmt stattdessen den Bund.

Alle Änderungen: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#changed-in-kante-137

## [1.36.0] — 2026-10-23

### English

Key figures read as one: screen readers hear "Practised: 7 min".

#### Fixed
- `KanteKpi` has one accessible name of label and value, the change as description. Before, figure and label were read as two loose texts.

All changes: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-136

### Deutsch

Kennzahlen am Stück: Screenreader hören „Geübt: 7 min“.

#### Behoben
- `KanteKpi` hat einen Namen aus Beschriftung und Wert, die Änderung als Beschreibung. Bisher wurden Zahl und Beschriftung als zwei lose Texte vorgelesen.

Alle Änderungen: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-136

## [1.35.0] — 2026-10-23

### English

Loops in tab and notes: tablature and bass staff show the loop range the tab lane already showed. From lmix: a page bar, dark picture areas and vertical sliders.

#### New
- `KanteTabStaff` and `KanteBassStaff`: `loopStart` and `loopEnd` as on the tab lane, a tint with bracket edges, so a looped passage is visible in every view, not only by colour.
- A loop across a line break continues on the next line; brackets only where it really starts and ends.
- `KantePageBar`: the bar at the foot of an app window that switches between a few large pages. The current page is raised with a marker line; a dot on a tab says something runs there, Warning and Error as a diamond, so the kind is not colour alone. Keyboard and screen readers included.
- `KanteStyle.stageColor` and `stageTextColor`: the ground of monitors and video previews, dark in every kind and in Leinen too, as the web `.stage`.
- `KanteSliderSkin` draws vertical sliders (faders): the track runs along the height, filled from the bottom.

#### Note
- Additions only: existing calls keep working; without a loop nothing changes, horizontal sliders look as before.

![Bars 3 and 4 looped in lane, tab and staff (demo data)](https://shrippen.github.io/Kante/shots/release-1.35-loop.png)

![Page bar, picture area and vertical sliders, in Kante and Leinen](https://shrippen.github.io/Kante/shots/release-1.35-pagebar.png)

All changes: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-135

### Deutsch

Schleifen in Tab und Noten: Tabulatur und Bassnoten zeigen den Loop-Bereich, den bisher nur die Tab-Lane zeigte. Aus lmix: eine Seitenleiste, dunkle Bildflächen und senkrechte Schieberegler.

#### Neu
- `KanteTabStaff` und `KanteBassStaff`: `loopStart` und `loopEnd` wie in der Tab-Lane, eine Tönung mit Klammerkanten, damit eine Schleife in jeder Ansicht zu sehen ist, nicht nur an der Farbe.
- Eine Schleife über einen Zeilenumbruch geht in der nächsten Zeile weiter; Klammern nur, wo sie wirklich beginnt und endet.
- `KantePageBar`: die Leiste am Fuß eines App-Fensters, die zwischen wenigen großen Seiten umschaltet. Die aktuelle Seite ist hervorgehoben und hat eine Markierungslinie; ein Punkt auf einem Reiter zeigt, dass dort etwas läuft, Warnung und Fehler als Raute, damit die Art nicht nur an der Farbe hängt. Mit Tastatur und Screenreader.
- `KanteStyle.stageColor` und `stageTextColor`: der Grund von Monitoren und Videovorschauen, dunkel in jeder Art und auch in Leinen, wie `.stage` im Web.
- `KanteSliderSkin` zeichnet senkrechte Schieberegler (Fader): Die Spur läuft entlang der Höhe und füllt sich von unten.

#### Hinweis
- Nur Ergänzungen: bestehende Aufrufe funktionieren weiter; ohne Schleife ändert sich nichts, waagerechte Schieberegler sehen aus wie bisher.

Alle Änderungen: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-135

## [1.34.1] — 2026-10-13

### English

A date field with a two-digit year keeps the year it shows.

#### Fixed
- `KanteDateField` with a short format such as `dd.MM.yy` or `M/d/yy`: the field shows "26" and read it back as 1926 when it was entered and left. Two-digit years now lie in the century around today, at most 20 years ahead. In Plasmai a running entry started 100 years back, and Kimai refused a stopped one as too long.

#### Note
- Fields with a four-digit year (the default `dd.MM.yyyy`) were not affected.

![What the field reads back from its own text, German and US format](https://shrippen.github.io/Kante/shots/release-1.34.1-years.png)

All changes: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#fixed-in-kante-1341

### Deutsch

Ein Datumsfeld mit zweistelliger Jahreszahl behält das Jahr, das es zeigt.

#### Behoben
- `KanteDateField` mit einem Kurzformat wie `dd.MM.yy` oder `M/d/yy`: Das Feld zeigt „26“ und las das beim Betreten und Verlassen als 1926 zurück. Zweistellige Jahre liegen jetzt im Jahrhundert um heute, höchstens 20 Jahre voraus. In Plasmai begann ein laufender Eintrag 100 Jahre früher, und Kimai lehnte einen beendeten als zu lang ab.

#### Hinweis
- Felder mit vierstelligem Jahr (der Standard `dd.MM.yyyy`) waren nicht betroffen.

Alle Änderungen: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#fixed-in-kante-1341

## [1.34.0] — 2026-10-13

### English

Japanese in pieces gets a Japanese face, not a Chinese one.

#### New
- `KanteStyle.japaneseFamily` and `japaneseFont()`: the first installed Japanese face of a preference list.

#### Fixed
- Ruby text, pitch curve and correction diff draw Japanese in a Japanese face. Under a German or English locale single kanji fell back to a Chinese face: other glyph forms, a lower baseline, a centred 。.

All changes: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-134

### Deutsch

Japanisch in Stücken bekommt eine japanische Schrift statt einer chinesischen.

#### Neu
- `KanteStyle.japaneseFamily` und `japaneseFont()`: die erste installierte japanische Schrift einer Vorzugsliste.

#### Behoben
- Ruby-Text, Pitch-Kurve und Korrektur-Diff zeigen Japanisch in einer japanischen Schrift. Unter deutscher oder englischer Locale fielen einzelne Kanji auf eine chinesische Schrift zurück: andere Zeichenformen, tiefere Grundlinie, mittiges 。.

Alle Änderungen: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-134

## [1.33.0] — 2026-10-13

### English

Words to look up in Japanese text: a click on a word, for Kaiwa's dictionary.

#### New
- `KanteRubyText`: segments form words; with `interactive` a word underlines on hover and opens with a click, or with Tab, the arrow keys and Enter. Screen readers hear the focused word.

#### Note
- Additions only: existing calls keep working.

All changes: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-133

### Deutsch

Wörter zum Nachschlagen in japanischem Text: ein Klick auf ein Wort, für Kaiwas Wörterbuch.

#### Neu
- `KanteRubyText`: Segmente bilden Wörter; mit `interactive` unterstreicht sich ein Wort beim Darüberfahren und öffnet sich per Klick oder mit Tab, Pfeiltasten und Eingabe. Screenreader lesen das gewählte Wort vor.

#### Hinweis
- Nur Ergänzungen: bestehende Aufrufe funktionieren weiter.

Alle Änderungen: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-133

## [1.32.0] — 2026-10-12

### English

Dead notes for Kontra: a note muted without pitch gets its own sign.

#### New
- `KanteTechniqueMark`: the dead note "x", with played, another technique or not heard as for every technique.
- Tab lane and tablature write a dead note's fret as x, as in printed tab.

#### Note
- Additions only: existing calls keep working.

All changes: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-132

### Deutsch

Dead Notes für Kontra: ein gedämpfter Ton ohne Tonhöhe bekommt ein eigenes Zeichen.

#### Neu
- `KanteTechniqueMark`: die Dead Note „x“, mit gespielt, andere Technik oder nicht gehört wie bei jeder Technik.
- Tab-Lane und Tabulatur schreiben den Bund einer Dead Note als x, wie in gedruckter Tabulatur.

#### Hinweis
- Nur Ergänzungen: bestehende Aufrufe funktionieren weiter.

Alle Änderungen: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-132

## [1.31.0] — 2026-10-11

### English

Technique marks for Kontra: tab, lane and staff show how a note is to be played, and whether it was.

#### New
- `KanteTechniqueMark`: the tab signs for slide, hammer-on, pull-off, slap, pop and ghost note; played, another technique or not heard show by frame and strike, not by colour alone.
- Tab lane, tablature and bass staff take a technique and its result per note; a ghost note's fret reads in parentheses.

#### Note
- Additions only: existing calls keep working.

![Technique signs in lane, tab and staff (demo data)](https://shrippen.github.io/Kante/shots/release-1.31-techniques.png)

All changes: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-131

### Deutsch

Technik-Zeichen für Kontra: Tab, Lane und Noten zeigen, wie eine Note zu spielen ist und ob sie so gespielt wurde.

#### Neu
- `KanteTechniqueMark`: die Tab-Zeichen für Slide, Hammer-on, Pull-off, Slap, Pop und Ghost Note; gespielt, andere Technik oder nicht gehört zeigen Rahmen und Durchstreichung, nicht nur die Farbe.
- Tab-Lane, Tabulatur und Bassnoten nehmen je Note eine Technik und ihr Ergebnis; der Bund einer Ghost Note steht in Klammern.

#### Hinweis
- Nur Ergänzungen: bestehende Aufrufe funktionieren weiter.

Alle Änderungen: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-131

## [1.30.0] — 2026-10-11

### English

A keyboard for Kontra's bass over MIDI: players who play bass lines on keys see the notes fall onto the keys they play.

#### New
- `KanteKeyboard`: piano keys for a MIDI range with markers by shape (current, next, root, scale) and the note state signs; key names from the app; optionally usable by keyboard and click.
- `KanteKeyLane`: falling notes over the keys, with the tab lane's notes, timing and state signs, so an app feeds both the same data.
- `KanteKeyLayout`: the key geometry both share, with piano proportions.

#### Note
- Additions only: existing calls keep working.

![Key lane over the keyboard (demo data)](https://shrippen.github.io/Kante/shots/release-1.30-keyboard.png)

All changes: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-130

### Deutsch

Eine Klaviatur für Kontras Bass über MIDI: wer Basslinien auf Tasten spielt, sieht die Noten auf die Tasten fallen, die zu spielen sind.

#### Neu
- `KanteKeyboard`: Klaviertasten für einen MIDI-Bereich mit Markierungen nach Form (aktuell, nächste, Grundton, Tonleiter) und den Zeichen der Notenzustände; Tastennamen von der App; auf Wunsch mit Tastatur und Klick bedienbar.
- `KanteKeyLane`: fallende Noten über den Tasten, mit Noten, Zeitachse und Zustandszeichen der Tab-Lane, so dass eine App beiden dieselben Daten gibt.
- `KanteKeyLayout`: die gemeinsame Tastengeometrie, in Klavierproportionen.

#### Hinweis
- Nur Ergänzungen: bestehende Aufrufe funktionieren weiter.

Alle Änderungen: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-130

## [1.29.0] — 2026-10-11

### English

Colour labels in apps and an audio meter for mixers, for lmix's Qt Console.

#### New
- Seven colour labels, the same on the web and in apps: red, orange, yellow, green, cyan, blue, purple. A label keeps its colour in every theme; its name stands beside it.
- `KanteAudioMeter`: a level in dBFS with three zones, peak hold and a scale, also vertical.

#### Note
- Web: `data-label` also takes `orange` and `cyan`. `KanteLevelMeter` stays the input check with zones in words.

All changes: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-129

### Deutsch

Farblabels in Apps und ein Audio-Meter für Mischpulte, für die Qt-Konsole von lmix.

#### Neu
- Sieben Farblabels, im Web und in Apps gleich: Rot, Orange, Gelb, Grün, Cyan, Blau, Lila. Ein Label behält seine Farbe in jedem Theme; sein Name steht daneben.
- `KanteAudioMeter`: ein Pegel in dBFS mit drei Zonen, Spitzenwert-Halten und Skala, auch senkrecht.

#### Hinweis
- Web: `data-label` kennt auch `orange` und `cyan`. `KanteLevelMeter` bleibt die Eingangsprüfung mit Zonen in Worten.

Alle Änderungen: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-129

## [1.28.0] — 2026-10-11

### English

More wishes from Kontra, the bass trainer: choices that are not available yet, help next to a term, a Kante number field and alternate endings in the tablature.

#### New
- `KanteInfoTip`: a “?” next to a term that explains it on hover, focus or click; its name for screen readers is plain text the app sets.
- `KanteSpinBox`: a spin box in Kante, with the same API as the Qt one (units via `textFromValue`, typing, keys).
- `KanteTabStaff`: volta brackets over the bars of an ending (“1.”, “2.”), from `endings` in the bar data; also across a line break.

#### Improved
- `KanteSegmented` and `.seg`: single segments can be disabled. They are faded and struck through, take no click, arrow keys skip them, and their tooltip can say why.
- `KanteFieldSkin`: on a spin box, + or − fades when the value is at its limit.
- `KanteTabStaff`, `KanteBassStaff`, `KanteTabLane`: bars show the number the app sends (`bars[i].number`), so repeats played out read 5, 6, 5, 6 as in the score.
- String colours: the palette moves into `KanteStyle` with the presets “kante”, “mono” and “bright”; lane, tablature and fretboard share it (`stringColors`). Strings keep their names, so colour is never the only sign.

#### Note
- Additions only: existing calls keep working. A tablature without `endings` keeps its layout. Tablature and fretboard now draw their strings in the string palette instead of muted; `stringPalette: "mono"` comes closest to the old look.

![Disabled segments, info tip and spin boxes (demo data)](https://shrippen.github.io/Kante/shots/release-1.28-wishes2-controls.png)

![String palettes kante, mono, bright (demo data)](https://shrippen.github.io/Kante/shots/release-1.28-strings.png)

![Volta brackets in the tablature (demo data)](https://shrippen.github.io/Kante/shots/release-1.28-volta.png)

All changes: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-128

### Deutsch

Weitere Wünsche aus Kontra, dem Basstrainer: Auswahlen, die es noch nicht gibt, Hilfe neben einem Begriff, ein Zahlenfeld in Kante und Wiederholungsklammern in der Tabulatur.

#### Neu
- `KanteInfoTip`: ein „?“ neben einem Begriff, das ihn bei Zeigen, Fokus oder Klick erklärt; seinen Namen für Screenreader setzt die App als einfachen Text.
- `KanteSpinBox`: ein Zahlenfeld in Kante, mit derselben API wie das von Qt (Einheiten über `textFromValue`, Eintippen, Tasten).
- `KanteTabStaff`: Wiederholungsklammern (Volta) über den Takten eines Schlusses („1.“, „2.“), aus `endings` in den Taktdaten; auch über einen Zeilenumbruch.

#### Verbessert
- `KanteSegmented` und `.seg`: einzelne Segmente lassen sich abschalten. Sie sind blass und durchgestrichen, nehmen keinen Klick an, die Pfeiltasten überspringen sie, und ihr Tooltip kann sagen, warum.
- `KanteFieldSkin`: an einem Zahlenfeld wird + oder − blass, wenn der Wert an seiner Grenze ist.
- `KanteTabStaff`, `KanteBassStaff`, `KanteTabLane`: Takte zeigen die Nummer, die die App schickt (`bars[i].number`), ausgespielte Wiederholungen lesen sich so wie in den Noten: 5, 6, 5, 6.
- Saitenfarben: die Palette zieht nach `KanteStyle`, mit den Vorgaben „kante“, „mono“ (einfarbig) und „bright“ (kräftig); Spur, Tabulatur und Griffbrett teilen sie (`stringColors`). Saiten behalten ihre Namen, die Farbe ist nie das einzige Zeichen.

#### Hinweis
- Nur Ergänzungen: bestehende Aufrufe funktionieren weiter. Eine Tabulatur ohne `endings` behält ihr Layout. Tabulatur und Griffbrett zeichnen ihre Saiten jetzt in der Saitenpalette statt gedämpft; `stringPalette: "mono"` kommt dem alten Bild am nächsten.

Alle Änderungen: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-128

## [1.27.0] — 2026-10-09

### English

Wishes from a QA round of Kontra, the bass trainer: Kante controls instead of light platform ones, a primary action that stands out in Kante Light, steps that differ by shape, and more for the bass staff.

#### New
- `KanteSwitch` and `KanteComboBox`: a switch and a combo box in Kante, the combo box's open list included.
- Note state `offpitch`: the right note, its pitch off by more than the app's limit. A wave as its sign, the deviation beside it (“+32 ct”).
- `KanteBassStaff`: chord symbols per bar or at a time, and a key per bar (naturals only when the key returns to C).

#### Improved
- `KanteSteps`: done shows a check, the current step a filled number and an outline, upcoming steps a hollow number, so colour is never the only difference (WCAG 1.4.1).

#### Fixed
- Kante Light: the primary button looked like any other. It is now filled in the platform highlight, darkened until its label reads at 4.5:1.
- `KanteFieldSkin`: the combo box arrow is drawn, so it shows without an icon theme.

#### Note
- Additions only: existing calls keep working. A plain combo box with `KanteFieldSkin` keeps the style's list; use `KanteComboBox` for a Kante list.

![Primary action, steps, switch and combo box (demo data)](https://shrippen.github.io/Kante/shots/release-1.27-wishes-controls.png)

![The offpitch state with cents (demo data)](https://shrippen.github.io/Kante/shots/release-1.27-offpitch.png)

![Chord symbols and key changes (demo data)](https://shrippen.github.io/Kante/shots/release-1.27-chords-keys.png)

All changes: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-127

### Deutsch

Wünsche aus einer QA-Runde von Kontra, dem Basstrainer: Kante-Bedienelemente statt heller Plattform-Elemente, eine Hauptaktion, die in Kante Light heraussticht, Schritte, die sich in der Form unterscheiden, und mehr für das Bass-Notensystem.

#### Neu
- `KanteSwitch` und `KanteComboBox`: Schalter und Auswahlfeld in Kante, die offene Liste des Auswahlfelds eingeschlossen.
- Notenzustand `offpitch` („unsauber“): der richtige Ton, aber mehr als die Grenze der App verstimmt. Eine Welle als Zeichen, die Abweichung daneben („+32 ct“).
- `KanteBassStaff`: Akkordsymbole pro Takt oder an einer Zeit und eine Tonart pro Takt, Auflösungszeichen nur bei der Rückkehr nach C.

#### Verbessert
- `KanteSteps`: erledigt zeigt einen Haken, der aktuelle Schritt eine gefüllte Nummer und einen Rahmen, kommende eine hohle Nummer; die Farbe ist nie der einzige Unterschied (WCAG 1.4.1).

#### Behoben
- Kante Light: der Hauptknopf sah aus wie jeder andere. Er ist jetzt in der Hervorhebungsfarbe der Plattform gefüllt, abgedunkelt, bis seine Beschriftung 4,5:1 erreicht.
- `KanteFieldSkin`: der Pfeil des Auswahlfelds wird gezeichnet und erscheint so auch ohne Symbolthema.

#### Hinweis
- Nur Ergänzungen: bestehende Aufrufe funktionieren weiter. Ein einfaches Auswahlfeld mit `KanteFieldSkin` behält die Liste des Stils; für eine Kante-Liste `KanteComboBox` nehmen.

Alle Änderungen: https://github.com/shrippen/Kante/blob/0330db6b10648d07bbf35bca25e0c0c4646cf051/README.md#added-in-kante-127
