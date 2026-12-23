# Code-Audit Kante, 23.12.2026, Stand 5b76641

Zwei Agenten haben geprüft: einer den App-Teil (`qml/`), einer alles andere. Funde 1 bis 9
gehören zum App-Teil, 10 bis 19 zum Rest.

## Urteil

**App-Teil.** Der App-Teil von Kante ist wartbar und steht besser da als beim letzten Audit. Der zentrale Stilbaustein ist von 793 auf 703 Zeilen geschrumpft. Takt, Achsenrechnung, Sprechknopf und Notenwörter stehen jetzt je an einer Stelle, und kein Baustein ist neu über eine Grenze gekommen. Von den acht Funden, die diesen Teil allein oder überwiegend betreffen, halten sechs am Code stand. Zwei sind nur teilweise behoben: Tests und Galerie sind weiter nach Versionen geordnet, und das Wärmeraster ist noch deutlich zu groß. Was bleibt, sind vor allem die beiden Notensysteme und wiederholte Rahmen um Eingabefelder und Diagramme.

**Web, Werkzeuge, Kimai.** Dieser Teil von Kante ist wartbar und steht besser da als beim letzten Audit. Farbfamilien kommen jetzt aus einer Quelle, veraltete erzeugte Dateien fallen in der automatischen Prüfung auf, und das README ist nach Bausteinen geordnet. Zwei Dinge bleiben unfertig: Mehrere Prüfungen laufen weiter nur auf dem eigenen Rechner, und das README beschreibt Landing Pages an mehreren Stellen anders, als sie aussehen. Das Stylesheet wächst weiter, ohne dass eine Grenze greift.

## Kennzahlen

| | letztes Audit | jetzt |
|---|---|---|
| Quelldateien | 355 | 393 |
| Einträge in der Bestandsliste | 19 | 18 |
| größte Datei (Zeilen) | 1805 (Galerie); Stylesheet 2388 | 1809 (Galerie); Stylesheet 2503 (die Prüfung liest kein CSS) |
| längste Funktion (Zeilen) | 665 (Hülle um das Skript des Kimai-Kits); die längste echte Funktion hat 72 | 666 (dieselbe Hülle); die längste echte Funktion hat 72 |

Nur der App-Teil:

| | letztes Audit | jetzt |
|---|---|---|
| Quelldateien (`.qml` unter `qml/`) | 306 | 332 |
| davon Bausteine in `qml/Kante/` | 166 | 176 |
| Einträge in der Bestandsliste (nur `qml/`) | 14 | 13 |
| größte Datei (Zeilen) | 1805 (`qml/demo/Gallery.qml`) | 1809 (dieselbe) |
| größter Baustein (Zeilen) | 1141 (`KanteHeatGrid.qml`) | 1090 (derselbe) |
| längste Funktion in `qml/Kante/` (Zeilen) | 62 (`normalizeBars` in `KanteBassStaff.qml`) | 62 (unverändert) |
| Testdateien, davon nach Version benannt | 123, davon 52 | 134, davon 52 |

## Funde

### 1. Beide Notensysteme berechnen ihre Seite ein zweites Mal, und viele Tests prüfen nur diese zweite Fassung
Behoben: #339

Gezeichnet wird seit dem Umbau auf einzelne Zeilen aus einem Zwischenspeicher je Zeile. Die alte Berechnung der ganzen Seite blieb daneben stehen, ebenso die alte Berechnung der Schleifenteile. Kein Baustein liest sie mehr, sie läuft trotzdem bei jeder Änderung mit. Acht Testdateien fragen an 42 Stellen diese alten Werte ab. Ein Fehler, der nur in den gezeichneten Zeilen steckt, fällt dort also nicht auf. Wer die Anordnung der Noten ändert, muss außerdem den Fall „mehrere Zeilen auf einmal“ mitdenken, den nur noch diese Reste brauchen. Vorschlag: die Tests auf die gezeichneten Zeilen umstellen, danach die alte Seitenberechnung und den Mehrzeilen-Fall entfernen. Das README nennt `loopParts` als Eigenschaft; vor dem Entfernen ist zu prüfen, ob eine App `layout` oder `loopParts` liest. Aufwand mittel (erst Tests, dann Code). Risiko gering bis mittel: Es gibt viele Tests, aber gerade sie müssen umgestellt werden. Beleg: `qml/Kante/KanteTabStaff.qml:213`, `qml/Kante/KanteTabStaff.qml:216`, `qml/Kante/KanteTabStaff.qml:268`, `qml/Kante/KanteTabStaff.qml:485`, `qml/Kante/KanteBassStaff.qml:181`, `qml/Kante/KanteBassStaff.qml:183`, `qml/Kante/KanteBassStaff.qml:234`, `qml/Kante/KanteBassStaff.qml:572`, `qml/tests/tst_kante123.qml:175`, `qml/tests/tst_kante128.qml:251`, `README.md:738`.

### 2. Datumsfeld, Zeitfeld und Suchfeld bauen denselben Rahmen dreimal
Behoben: #335

Alle drei bestehen aus einem Textfeld, einem Knopf am rechten Rand und einem Fenster, das darunter oder darüber aufklappt. Größe und Lage des Knopfs, der freigehaltene Platz im Text und die Lage des Fensters stehen in jeder der drei Dateien. Bei Datum und Zeit kommen das Öffnen mit Pfeil nach unten und das Schließen mit Escape wortgleich dazu. Wo ein aufklappendes Fenster Platz findet, rechnet außerdem das Einstellfenster (`KantePopover`) selbst aus, mit denselben Abständen wie die gemeinsame Funktion im Stilbaustein. Soll der Knopf größer werden oder ein Fenster anders ausweichen, sind drei bis vier Dateien gleich zu ändern. Vorschlag: ein Baustein „Feld mit Aufklappfenster“, den die drei Felder füllen; `KantePopover.openAt` benutzt die vorhandene Platzrechnung. Aufwand mittel. Risiko gering: Alle vier Bausteine haben Tests. Beleg: `qml/Kante/KanteDateField.qml:130`, `qml/Kante/KanteDateField.qml:155`, `qml/Kante/KanteDateField.qml:191`, `qml/Kante/KanteTimeField.qml:146`, `qml/Kante/KanteTimeField.qml:171`, `qml/Kante/KanteTimeField.qml:237`, `qml/Kante/KanteSearchCombo.qml:200`, `qml/Kante/KanteSearchCombo.qml:264`, `qml/Kante/KanteSearchCombo.qml:135`, `qml/Kante/KantePopover.qml:129`, `qml/Kante/KanteStyle.qml:505`.

### 3. Das Ablesekästchen der Diagramme gibt es dreimal
Behoben: #329

Liniendiagramm, Balkendiagramm und Wochenansicht zeigen unter dem Mauszeiger ein Kästchen mit Farbquadrat und Wert. Grund, Rahmen, Innenabstand, Farbquadrat und Schriften sind in allen drei Dateien ausgeschrieben, im Linien- und Balkendiagramm auch die Zeile mit der Beschriftung. Nur Inhalt und Lage unterscheiden sich zu Recht. Wer das Kästchen anders gestalten will, ändert drei Stellen, und ein viertes Diagramm würde es wieder kopieren. Vorschlag: ein kleiner Baustein für Kästchen und Zeile, dem die Diagramme Inhalt und Lage geben. Aufwand klein. Risiko gering: Balkendiagramm und Wochenansicht haben Tests für das Ablesen; beim Liniendiagramm habe ich keinen eigenen gesucht, dort zuerst nachsehen. Beleg: `qml/Kante/KanteLineChart.qml:332`, `qml/Kante/KanteBarChart.qml:534`, `qml/Kante/KanteWeekTimeline.qml:217`.

### 4. Die beiden Notenspuren führen Notensuche, Zusammenfassung und Zustand je Note weiter doppelt
Behoben: #330

Takt und Teil sind seit dem letzten Audit gemeinsam, der Rest nicht. Die Suche nach der nächsten Note ist in beiden Dateien gleich (`ARCHITECTURE.md` nennt das als bekannte Abweichung). Dazu kommen der Text für Bildschirmleser, das Übertragen eines geänderten Notenzustands auf die gezeichnete Note und die Regel, wann eine Marke sich noch bewegt. Beide schreiben auch die Liste der Notenzustände aus, obwohl der Stilbaustein sie schon anbietet. Ein neuer Notenzustand oder eine andere Ansage muss deshalb an mehreren Stellen gleich eingebaut werden. Vorschlag: Suche und Zusammenfassung in den vorhandenen Baustein für Notenzustände, die Liste aus dem Stilbaustein lesen. Aufwand klein. Risiko gering: 13 Testdateien benutzen die Tabulatur-Spur, 5 die Tasten-Spur. Beleg: `qml/Kante/KanteTabLane.qml:196`, `qml/Kante/KanteTabLane.qml:212`, `qml/Kante/KanteTabLane.qml:219`, `qml/Kante/KanteTabLane.qml:409`, `qml/Kante/KanteKeyLane.qml:151`, `qml/Kante/KanteKeyLane.qml:168`, `qml/Kante/KanteKeyLane.qml:174`, `qml/Kante/KanteKeyLane.qml:309`, `qml/Kante/KanteStyle.qml:356`, `qml/Kante/KanteNoteState.qml:1`.

### 5. Die Bildlaufleiste arbeitet je nach Richtung auf zwei Arten
Behoben: #334. Waagrecht bewegt die Leiste den Inhalt weiter selbst: Das ist so veröffentlicht.

Senkrecht zeigt die Leiste nur an und meldet, was der Benutzer will; Bildlaufbereich und Liste bewegen den Inhalt selbst. Waagrecht bewegt sie den Inhalt direkt. Ein Schalter wählt zwischen beiden Verhalten, und die Maße heißen auch waagrecht „Höhe“. Der Schritt beim Klick neben den Griff (90 % der Ansicht) steht an fünf Stellen in drei Dateien, die Regel, wann eine Leiste nötig ist, gleich in Bereich und Liste. Wer das Blättern ändert, muss alle drei lesen. Vorschlag: Die Leiste meldet in beiden Richtungen nur, der Seitenschritt wird eine Eigenschaft der Leiste, und die Maße heißen neutral. Aufwand klein. Risiko gering: Für Leiste, Bereich und Liste gibt es eigene Testdateien. Beleg: `qml/Kante/KanteScrollBar.qml:23`, `qml/Kante/KanteScrollBar.qml:38`, `qml/Kante/KanteScrollBar.qml:49`, `qml/Kante/KanteScrollArea.qml:46`, `qml/Kante/KanteScrollArea.qml:87`, `qml/Kante/KanteScrollArea.qml:89`, `qml/Kante/KanteScrollArea.qml:169`, `qml/Kante/KanteListView.qml:32`, `qml/Kante/KanteListView.qml:64`.

### 6. Zeiten werden an sechs Stellen in Text verwandelt
Behoben: #328

„Stunden und Minuten“ schreiben Balkendiagramm und Wochenansicht mit derselben Rechnung. „Minuten und Sekunden“ gibt es in der Abspielleiste und der Spurenansicht zusammen viermal, darunter zwei Fassungen mit Zehnteln: „00:59,9“ in der Abspielleiste, „0:59.9“ in der Spurenansicht. Nur das genaue Abschneiden auf Zehntel ist schon gemeinsam. Wer die Schreibweise von Zeiten ändert, findet nicht alle Stellen, und zwei Bausteine auf einer Seite können dieselbe Zeit verschieden zeigen. Vorschlag: ein kleiner Rechenbaustein für Zeittexte neben dem für Achsen, zuerst ohne Änderung der Ausgabe. Ob Komma oder Punkt gilt, entscheidet der Eigentümer. Aufwand klein. Risiko gering: Alle vier Bausteine haben Tests. Beleg: `qml/Kante/KanteBarChart.qml:140`, `qml/Kante/KanteWeekTimeline.qml:55`, `qml/Kante/KanteTransportBar.qml:83`, `qml/Kante/KanteTransportBar.qml:88`, `qml/Kante/KanteTrackTimeline.qml:285`, `qml/Kante/KanteTrackTimeline.qml:291`.

### 7. Die beiden Notensysteme zeichnen ihre Zeilenhülle doppelt
Behoben: #340

Beide enthalten dieselbe Liste der Zeilen mit demselben Wachsen und Schrumpfen, denselben Klammern um die Schleife und fast derselben Berechnung der Probenzeichen. Zusammen sind das rund 80 Zeilen je Datei. Ändert sich, wie eine Zeile erscheint oder wie eine Schleife aussieht, müssen beide gleich geändert werden; die Schleifenklammer steht zusätzlich in beiden Notenspuren. Die eigentliche Notenschrift ist zu Recht verschieden. Vorschlag: die Zeilenhülle und die Schleifenklammer als je ein Baustein ohne Notenschrift; damit rückt die Tabulatur (999 Zeilen) in Richtung Grenze. Am besten nach Fund 1. Aufwand mittel. Risiko gering: Zeilenwechsel und Schleifen haben Tests. Beleg: `qml/Kante/KanteTabStaff.qml:485`, `qml/Kante/KanteTabStaff.qml:651`, `qml/Kante/KanteTabStaff.qml:682`, `qml/Kante/KanteTabStaff.qml:695`, `qml/Kante/KanteBassStaff.qml:572`, `qml/Kante/KanteBassStaff.qml:834`, `qml/Kante/KanteBassStaff.qml:865`, `qml/Kante/KanteBassStaff.qml:892`, `qml/Kante/KanteTabLane.qml:345`, `qml/Kante/KanteKeyLane.qml:245`.

### 8. Tests und Galerie sind weiter nach Versionen geordnet, und Tests kopieren ihre Hilfsfunktionen (offen seit dem 14.11.)
Behoben: #338 (Suchfunktion, Galerie, Test des Seitentitels). Alte Tests und Abschnitte werden umgeordnet, wenn ihr Baustein geändert wird.

52 von 134 Testdateien heißen nach einer Version, so viele wie beim letzten Audit; alle neuen heißen nach ihrem Baustein. Auch die meisten Abschnitte der Galerie tragen Versionsnummern. Wer einen Baustein ändert, muss suchen, wo er geprüft und gezeigt wird: Die Tests des Balkendiagramms liegen in acht Dateien, die des Datumsfelds in vier. Eine Suchfunktion für Teile eines Bausteins steht in 19 Testdateien in neun Fassungen. Vier Bausteine fehlen in der Galerie ganz: Seitentitel, Auftritt, Einrasten und Ziehen zum Neuladen; der Seitentitel hat auch keinen Test. Vorschlag: die Suchfunktion in eine gemeinsame Testdatei; alte Tests und Abschnitte umordnen, wenn ihr Baustein ohnehin geändert wird. Aufwand klein für die Hilfsfunktion, sonst klein je Baustein. Risiko gering. Beleg: `qml/tests/tst_kante163.qml:134`, `qml/tests/tst_kante131.qml:26`, `qml/tests/tst_kante_motion.qml:118`, `qml/tests/tst_kante18.qml:8`, `qml/demo/Gallery.qml:251`, `qml/demo/Gallery.qml:676`, `qml/Kante/KantePageTitle.qml:1`, `ARCHITECTURE.md:126`.

### 9. Bestandsliste
Behoben: #337 (Wärmeraster), #341 (Taktaufbereitung)

Im App-Teil stehen 13 Einträge statt 14; das Streudiagramm ist heraus (846 auf 779 Zeilen). Das Wärmeraster ist trotz des ausgelagerten Zeichnens mit 1090 Zeilen noch weit über der Grenze von 800. Eine weitere natürliche Naht sind Werte, Stufen und Namen der Zellen: Sie rechnen nur und zeichnen nichts. Die Taktaufbereitung im Bass-Notensystem ist die verschachteltste Funktion des Moduls (Wert 40, erlaubt 15). Sie trennt sich in Lesen der Takte, Schätzen des Tempos und Auffüllen bis zur letzten Note. In Ordnung, wie sie sind: die flachen Tastenbelegungen in Abspielleiste und Teilergriff. Der Eintrag des Wärmerasters steht auf 1092 und kann auf den heutigen Wert sinken. Aufwand mittel für das Raster, klein für die Taktaufbereitung. Risiko gering: Beide haben Tests. Beleg: `structure.baseline:13`, `structure.baseline:14`, `structure.baseline:17`, `qml/Kante/KanteHeatGrid.qml:336`, `qml/Kante/KanteHeatGrid.qml:377`, `qml/Kante/KanteHeatGrid.qml:405`, `qml/Kante/KanteBassStaff.qml:332`.

### 10. Ein Teil der Prüfungen läuft weiterhin nicht automatisch
Behoben: #325

Fund 1 des letzten Audits ist nur für die damals genannten Prüfungen behoben. Zwei Browser-Prüfungen fehlen in der Liste: schmale Fenster und Übergänge. Ebenso fehlen der Selbsttest des Kimai-Kits mit seinen Tests, die Farbprüfung von Knust (sie läuft erst beim Release) und der Test des Knust-Pakets. Wer dort etwas ändert, erfährt von einem Bruch nur, wenn er den vollen Build lokal laufen lässt. Der lokale Build überspringt die Browser-Prüfungen zudem, wenn der Browser fehlt, und bleibt grün. Vorschlag: die fünf Aufrufe in die automatische Prüfung aufnehmen. Aufwand klein. Risiko gering, die Prüfungen gibt es schon; die Änderung bestätigt der Eigentümer. Beleg: `.github/workflows/qml.yml:102`, `.github/workflows/knust-release.yml:46`, `build.sh:38`, `build.sh:41`, `build.sh:42`, `build.sh:50`, `build.sh:52`, `build.sh:45`.

### 11. Das README beschreibt Landing Pages anders, als sie gebaut sind
Behoben: #324

Der Abschnitt mit den Regeln für Landing Pages stammt aus einer früheren Fassung. Er nennt den Installationskasten grau mit blauer Befehlszeile, tatsächlich ist er gelb. Auch Seitengrund, Kartenfarbe, Abstand und Mindestbreite der Funktionskarten stimmen nicht. Eine Tabelle darüber schreibt 16 Farbwerte noch einmal von Hand aus. Für die Versionsplakette nennt das README zwei verschiedene Farben. Für Knust verweist es auf ein Skript `bin/sync-palette.sh`, das es nicht mehr gibt; auch der Kopf der erzeugten Farbdatei nennt es. Wer eine Seite nach dem README baut oder ändert, baut sie falsch. Vorschlag: die Regeln am Stylesheet neu schreiben, die Farbtabelle durch einen Verweis auf die Farbquelle ersetzen und die Hinweise auf das alte Knust-Repo streichen. Aufwand klein. Risiko keines, nur Text und ein erzeugter Kommentar. Beleg: `README.md:174`, `README.md:216`, `README.md:219`, `README.md:222`, `README.md:224`, `README.md:302`, `README.md:1038`, `css/base.css:3`, `css/components.css:103`, `css/components.css:106`, `css/components.css:307`, `css/components.css:309`, `tools/build-knust.py:7`, `tools/build-knust.py:42`.

### 12. Ein falsch geschriebener Farbname im Stylesheet fällt nicht auf, und einer steht schon drin
Behoben: #321

Die Prüfung der Farbnamen fragt nur bei zwei Farbfamilien, ob es den Namen gibt. Auf der Board-Karte soll ein Warnhinweis die Warnfarbe tragen, verwendet aber den Namen `--warn-text`, den es nirgends gibt. Der Hinweis erscheint deshalb im selben Grau wie der Text daneben, seit dem 05.10. Ein zweiter unbekannter Name, `--fg4`, hat zwei Mal einen Ersatzwert und ist ein Überrest. Bei jeder umbenannten Farbe kann dasselbe still passieren. Die Farbprüfung von Knust stellt genau diese Frage bereits für alle Namen. Vorschlag: zuerst die Prüfung in Kante auf alle Farbnamen erweitern, dann den Hinweis auf die vorhandene Warnfarbe setzen. Aufwand klein. Risiko gering; das Aussehen des Hinweises ändert sich, deshalb gehört die Korrektur in einen eigenen Bugfix-PR. Beleg: `css/components.css:2015`, `css/components.css:1147`, `css/components.css:1160`, `tools/check-tokens.py:40`, `tools/check-tokens.py:134`, `kimai/knust/bin/check-palette.sh:23`.

### 13. Dauer und Schwung der Bewegungen stehen an vier Stellen von Hand
Behoben: #331, #332

Die Farbquelle enthält einen Abschnitt für Bewegungen, den kein Werkzeug liest. Dieselben Zahlen stehen noch einmal in den Web-Farben, im Stilbaustein der Apps und teils fest in den beiden Skripten. Wer eine Dauer ändert, muss alle Stellen kennen. Eine Folge gibt es schon: Kante Gold soll ohne Überschwingen gleiten, das Einrasten nach dem Verschieben einer Kachel schwingt dort trotzdem über, weil das Skript den normalen Wert fest enthält. Ähnlich ungepflegt ist die Versionsnummer in der Farbquelle: Sie steht seit dem 06.10. auf 1.15.0, das letzte Release im Änderungsprotokoll ist 1.85.0, und die Zahl wandert in die Apps und nach Knust. Vorschlag: Der Build schreibt die Werte aus der Farbquelle ins Web und in die Apps, die Skripte lesen sie von der Seite, wie es das Skript für Wandanzeigen schon tut; die Versionsnummer pflegt der Release-Ablauf oder sie entfällt. Aufwand mittel. Risiko gering bis mittel: Die Übergänge haben eine Browser-Prüfung, das Einrasten nicht. Beleg: `tokens/palette.json:402`, `tokens/palette.json:502`, `tokens/palette.json:4`, `tokens/variables.src.css:147`, `tokens/variables.src.css:357`, `qml/Kante/KanteStyle.qml:577`, `js/shrippen.js:427`, `js/shrippen-motion.js:9`, `js/kante-wall.js:21`.

### 14. Das Stylesheet hat 2503 Zeilen, und keine Grenze hält es auf
Behoben: #333

Alle Web-Bausteine, die Bewegungen, die Handy-Regeln und die Eigenheiten von Kante Light und Kante Gold stehen in einer Datei. Viele Abschnitte heißen nach der Version, in der sie kamen. Seit dem letzten Audit sind 115 Zeilen dazugekommen. Die Strukturprüfung misst Stylesheets nicht. Wer einen Baustein ändert, muss seine Regeln an mehreren weit entfernten Stellen suchen, zum Beispiel Grundform, Bewegung, Handy und Gold. Vorschlag: an den vorhandenen Nähten teilen (Landing Page, App-Bausteine, Bewegung, Kante Light, Kante Gold) und in derselben Reihenfolge zusammensetzen; das Werkzeug dafür nimmt schon mehrere Dateien an. Zwei Prüfungen und die Dokumentation nennen die Datei beim Namen und müssen mitziehen. Aufwand mittel. Risiko gering: Bleibt die Reihenfolge, muss die gebaute Datei Zeichen für Zeichen gleich sein. Beleg: `css/components.css:414`, `css/components.css:687`, `css/components.css:1875`, `css/components.css:2037`, `css/components.css:2086`, `css/components.css:2281`, `css/components.css:2413`, `tools/build-files.sh:10`, `tools/build-css.py:26`, `tools/check-motion.py:16`, `tools/check-tokens.py:122`.

### 15. Drei Build-Werkzeuge setzen die Farben eines Farbschemas je selbst zusammen
Behoben: #322

Die Werkzeuge für Web, Apps und Knust lesen dieselbe Farbquelle, bauen daraus aber jedes für sich das dunkle und das helle Schema. Das Werkzeug für Knust zählt dabei sieben helle Zusatzfarben einzeln auf. Kommt eine achte dazu, übernimmt Knust im hellen Schema still den dunklen Wert, während Web und Apps den richtigen zeigen. Für die Farbfamilien gibt es seit dem letzten Audit bereits eine gemeinsame Stelle. Vorschlag: auch das Zusammensetzen der Farbschemata dorthin legen und alle drei daraus lesen lassen. Aufwand klein bis mittel. Risiko gering: Die erzeugten Dateien müssen vorher und nachher gleich sein, das prüft die automatische Prüfung. Beleg: `tools/build-variables.py:32`, `tools/build-variables.py:40`, `tools/build-qml.py:29`, `tools/build-knust.py:55`, `tools/build-knust.py:77`, `tools/families.py:1`.

### 16. Knusts Farbauswahl ist eine Handkopie der Farbquelle
Behoben: #323

Die Farben, die Kimai für Kunden, Projekte und Tätigkeiten anbietet, stehen als 17 feste Werte im Programmcode von Knust. `ARCHITECTURE.md` verbietet Farbwerte außerhalb der Farbquelle. Heute stimmen alle 17 noch überein. Ändert sich eine Farbe, bietet Kimai weiter die alte an, und keine Prüfung meldet es, denn sie liest nur das Stylesheet von Knust. Vorschlag: Der Build erzeugt die Liste, oder die Prüfung von Knust vergleicht sie mit der Farbquelle. Aufwand klein. Risiko gering; die Auswahl selbst hat keinen Test. Beleg: `kimai/knust/DependencyInjection/KnustExtension.php:28`, `kimai/knust/bin/check-palette.sh:15`, `ARCHITECTURE.md:73`.

### 17. Große Teile des Webseiten-Skripts haben keinen Test
Behoben: #327

Geprüft werden Geschwindigkeit, Übergänge, Reiter und die Navigation. Für das Menü auf dem Handy, die Filterleiste, Vorschläge unter Feldern, den Kopierknopf, den Kurveneditor, das Hochzählen geänderter Werte, den Bearbeitungsmodus und gemerkte Aufklappzustände fand ich keinen Test; ebenso für die Karte und die Wandanzeige. Alle Landing Pages und mehrere Apps laden dieses Skript direkt. Jeder Umbau daran ist deshalb riskanter als nötig, auch der aus Fund 13. Vorschlag: eine Browser-Prüfung nach dem Muster der Übergänge, die je Verhalten einen Klick und sein Ergebnis prüft, beginnend mit Menü, Filter und Vorschlägen. Aufwand mittel. Risiko keines, es kommen nur Tests dazu. Beleg: `js/shrippen.js:38`, `js/shrippen.js:64`, `js/shrippen.js:141`, `js/shrippen.js:297`, `js/shrippen.js:376`, `js/shrippen.js:457`, `js/kante-map.js:12`, `js/kante-wall.js:17`, `tools/check-transitions.py:1`.

### 18. Das Paket für Claude Design ist ein zweiter, veralteter Katalog von Hand
Behoben: #343, das Paket ist entfernt.
Das Paket soll aus denselben Quellen entstehen. Stylesheet und Skript werden auch kopiert, aber 26 Bausteine sind mit Beispiel und Beschreibung von Hand in das Werkzeug geschrieben. Diese Texte sind stehen geblieben: Der Warnkasten heißt dort gelb und ist orange, der normale Hinweis blau und ist cyan, und die Plaketten tragen andere Farben als im README. Viele spätere App-Bausteine fehlen ganz. Wer Claude Design nutzt, bekommt damit falsche Vorgaben. Eine Zeile im Werkzeug (`MARK_UNUSED`) benutzt niemand. Vorschlag: Der Eigentümer entscheidet, ob er das Paket noch braucht. Wenn ja, die Beispiele aus der vorhandenen Musterseite nehmen und die Beschreibungen aus dem README; wenn nein, entfernen. Aufwand klein beim Entfernen, sonst mittel. Risiko gering, kein Produkt hängt daran. Beleg: `.design-sync/make-bundle.py:24`, `.design-sync/make-bundle.py:86`, `.design-sync/make-bundle.py:98`, `.design-sync/make-bundle.py:100`, `css/components.css:375`, `css/components.css:377`, `README.md:1003`, `tools/specimen.html:1`.

### 19. Bestandsliste: Das Skript des Kimai-Kits nähert sich der Grenze
Behoben: #326

In diesem Teil stehen fünf Einträge, alle für die Hüllen um Skripte. Die Hüllen sind in Ordnung. Das Skript des Kits hat aber 714 von erlaubten 800 Zeilen und vier Aufgaben: Auswahl von Zeilen, Aktionen, Hinweise mit „Rückgängig“ und die Suche nach neuen Versionen. Die Entscheidung „mit oder ohne Rückgängig“ steht dreimal gleich darin. Die nächste größere Funktion bringt es über die Grenze. Vorschlag: die Versionssuche als eigene Datei herauslösen, wie es für die Karte schon geschehen ist, und die dreifache Entscheidung in eine Funktion legen. Aufwand klein. Risiko gering: Die Versionssuche hat Tests; Rückgängig und Gruppen-Auswahl haben keine. Beleg: `structure.baseline:7`, `structure.baseline:11`, `kimai/kit/kit/js/kit.js:395`, `kimai/kit/kit/js/kit.js:425`, `kimai/kit/kit/js/kit.js:568`, `kimai/kit/kit/js/kit.js:575`, `kimai/kit/bin/build-assets.sh:44`.

## Sicherheit

Geprüft am 23.12.2026, Stand 5b76641, weil Knust und das Kimai-Kit in einem Dienst laufen, den
andere über ein Netz erreichen: alle Eingänge und wer sie benutzen darf, Anmeldung und Rechte,
Eingaben, Anfragen über Bande, Geheimnisse auch in der Git-Geschichte, Auslieferung samt der
Abläufe auf GitHub und Gitea, Abhängigkeiten. Dazu, was die Web-Skripte und die App-Bausteine
mit fremden Texten tun. Eine echte Kimai-Instanz lief dabei nicht.

Behoben: #315, #316, #317, #318, #319, #320

## Seit dem letzten Audit

**App-Teil.** Am Code geprüft, nur für den App-Teil; Fund 1 vom 22.12. betrifft die Webseiten und liegt beim zweiten Agenten.

- Fund 2 (Sprechknöpfe, Drehräder): behoben. Logik, Wörter und Tasten der Sprechknöpfe stehen in einem Baustein, der Grund der Räder in einem zweiten. Größere gleiche Blöcke habe ich zwischen den Rädern nicht mehr gefunden (`qml/Kante/KanteTalkBase.qml:1`, `qml/Kante/KanteWheelGround.qml:1`).
- Fund 3 (Farbfamilien): im App-Teil behoben, soweit geprüft. Die Belichtungsfarben werden über den Namen aus der Palette gelesen (`qml/Kante/KanteStyle.qml:325`). Die Webseite prüft der zweite Agent.
- Fund 4 (Stilbaustein vor der Grenze): behoben, 793 auf 703 Zeilen. Die Wörter liegen in `KanteNoteWords`; der Stilbaustein reicht ihre Namen für die Apps weiter (`qml/Kante/KanteStyle.qml:375`).
- Fund 5 (Takt und Teil in vier Ansichten): behoben (`qml/Kante/KanteBarTimes.qml:1`). Was in den Spuren sonst doppelt ist, steht oben als Fund 4.
- Fund 6 (Nachkommastellen, Achsenschritte): behoben (`qml/Kante/KanteAxisMath.qml:62`). Das Streudiagramm behält seine gröbere Toleranz, jetzt als benannter Wert (`qml/Kante/KanteScatterChart.qml:289`).
- Fund 7 (README, Tests, Galerie nach Versionen): nur teilweise behoben, obwohl als `Behoben: #309` vermerkt. Das README ist jetzt ein Katalog und nennt jeden Baustein. Tests und Galerie sind unverändert, siehe Fund 8 oben; `ARCHITECTURE.md` führt sie richtig als offen.
- Fund 8 (deutsche und englische Texte): behoben. Eingebaute Texte sind englisch und haben eine deutsche Übersetzung; deutsche Texte mit Umlaut fand die Suche in den Bausteinen nicht mehr.
- Fund 9 (`ARCHITECTURE.md`): behoben. Abweichungen stehen mit Titel und Datum, `qml/perf/` ist aufgeführt.
- Fund 10 (Bestandsliste): teilweise behoben. Das Zeichnen des Wärmerasters ist ausgelagert (`qml/Kante/KanteHeatPlan.qml:1`), die Datei aber weiter über der Grenze, siehe Fund 9 oben.
- Bildlaufleiste (Audit vom 27.11.): behoben. Wärmeraster, Songkarte und Suchfeld zeigen jetzt Kantes Leiste (`qml/Kante/KanteHeatGrid.qml:1057`, `qml/Kante/KanteSongMap.qml:373`). Neu ist dabei die doppelte Arbeitsweise aus Fund 5 oben.
- Weiter offen, kein eigener Fund: Zwei Bausteine lesen die Palette direkt statt über den Stilbaustein (`qml/Kante/KanteSticker.qml:13`, `qml/Kante/KanteSticker.qml:17`, `qml/Kante/KanteRehearsalMark.qml:69`). `ARCHITECTURE.md` nennt das als bekannte Abweichung.

**Web, Werkzeuge, Kimai.** Geprüft am Code, nur dieser Teil. Die Funde 2, 4, 5, 6 und 8 (#292, #293, #304, #305, #307) sowie das Wärmeraster aus Fund 10 (#306) liegen in `qml/` und gehören zum zweiten Bericht.

- **Fund 1 (Prüfungen nicht automatisch, #291): für die genannten Prüfungen behoben.** Die vier Browser-Prüfungen und die Prüfung der Dauerbewegungen laufen automatisch, die vier Farbvarianten stehen an einer Stelle. Weitere Prüfungen fehlen, siehe Fund 10 (`.github/workflows/qml.yml:102`, `tools/variants.py:1`).
- **Fund 3 (Farbfamilien von Hand, #299): behoben.** Der Build schreibt die Farben im Web und in den Apps aus der Farbquelle, und dunkle Flächen verweisen auf benannte dunkle Werte. Im Stylesheet steht weiter eine Regel je Farbe, die Prüfung meldet jetzt aber eine fehlende (`tools/families.py:1`, `tools/check-tokens.py:134`, `css/components.css:420`).
- **Fund 7 (README nach Versionen, #309): für das README behoben,** es hat jetzt einen Katalog nach Bausteinen (`README.md:389`). Offen bleiben Tests und Galerie: 52 Testdateien heißen weiter nach einer Version, die Galerie hat 1809 Zeilen. `ARCHITECTURE.md` nennt das als bekannte Abweichung.
- **Fund 9 (Verweise in `ARCHITECTURE.md`, #308): behoben.** Abweichungen stehen mit Titel und Datum, der Ordner der Zeitmessungen ist aufgenommen (`ARCHITECTURE.md:32`, `ARCHITECTURE.md:112`).
- **Fund 10 (Bestandsliste, #306):** 18 statt 19 Einträge. Ein Wert kann laut Strukturprüfung weiter sinken.

Ältere Funde in diesem Teil:
- **Zustandszeichen mehrfach im Stylesheet (27.11.): offen.** Haken, Kreuz, Dreieck und Raute sind weiter je Baustein einzeln geschrieben oder gezeichnet. Kein eigener Fund, weil der Eigentümer erst entscheiden muss, ob ein Zeichen überall dasselbe bedeutet (`css/components.css:556`, `css/components.css:1507`, `css/components.css:1578`, `css/components.css:1783`, `css/components.css:1922`, `css/components.css:2310`, `css/components.css:2341`).
- **Werkzeug für Release-Notizen im Design-System (14.11.): offen,** wartet auf die Entscheidung des Eigentümers (`tools/release-notes.sh`, `tools/sync-release-notes.sh`).
- **Feste Farbwerte im Stylesheet:** weiter drei Stellen, in `ARCHITECTURE.md` als Abweichung genannt (`css/components.css:148`, `css/components.css:181`, `css/components.css:858`).
