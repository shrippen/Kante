/* Made-up data of Studio Weber (shrippen.github.io/demo/world), reduced to what the dummy shows. */
"use strict";

const DATA = {
  day: "Freitag, 11. Dezember",
  timer: { seconds: 6372, what: "Schnitt", project: "Harbour Lights, Staffel 2" },
  today: [
    { at: "16:00", what: "Call mit Speiche Fahrradmanufaktur" },
    { at: "17:30", what: "Abnahme Folge 5, Drei Uhr dreizehn" },
    { at: "20:15", what: "Nachtdreh Landungsbrücken, Treffpunkt" },
  ],
  services: [
    { name: "Kimai", what: "Zeiterfassung", fact: "4,2 h heute" },
    { name: "Invoice Ninja", what: "Rechnungen", fact: "7.135,49 € offen" },
    { name: "Uptime Kuma", what: "Erreichbarkeit", fact: "11 von 12 online" },
    { name: "Scrutiny", what: "Festplatten", fact: "6 Platten" },
    { name: "Kept", what: "Inventar", fact: "5 Dinge" },
    { name: "Snipe-IT", what: "Geräte", fact: "4 Geräte" },
  ],
  revenue: {
    values: [9.8, 11.2, 12.6, 10.4, 13.9, 12.1, 15.3, 9.7, 14.2, 16.1, 12, 4.6],
    labels: ["Jan", "Feb", "Mär", "Apr", "Mai", "Jun", "Jul", "Aug", "Sep", "Okt", "Nov", "Dez"],
    max: 20, unit: "T€", at: 9,
  },
  figures: [
    { value: "7.135,49 €", what: "offene Posten, 1 überfällig" },
    { value: "42.104,34 €", what: "Steuerrücklage" },
    { value: "53 %", what: "Auslastung, Soll 16 h" },
  ],
  hints: [
    { id: "nas", level: "bad", group: "Ausfälle", service: "Uptime Kuma", title: "NAS ist nicht erreichbar", since: "seit 47 min",
      text: "Der letzte Ping kam um 14:46. Feuerschiff und Boje antworten normal, es liegt also nicht am Netz. Die Sicherung um 03:13 braucht das NAS.",
      chart: { values: [4, 4, 5, 4, 6, 9, 38, 71, 88, 0, 0, 0], labels: ["14:24", "14:26", "14:28", "14:30", "14:32", "14:34", "14:36", "14:38", "14:40", "14:46", "14:48", "14:50"], max: 100, unit: "ms", at: 8, name: "Antwortzeit vor dem Ausfall" } },
    { id: "disk", level: "bad", group: "Ausfälle", service: "Scrutiny", title: "Platte sdb meldet Fehler", since: "seit 2 Tagen",
      text: "Tiefgang NAS 4TB. Acht Sektoren warten auf Neuzuordnung, vorgestern waren es zwei. Ersatz liegt nicht im Lager.",
      chart: { values: [0, 0, 0, 0, 2, 2, 5, 8], labels: ["4.12.", "5.12.", "6.12.", "7.12.", "8.12.", "9.12.", "10.12.", "11.12."], max: 10, unit: "Sektoren", at: 7, name: "Platte sdb, wartend" } },
    { id: "cpu", level: "warn", group: "Ausfälle", service: "Prometheus", title: "Hohe CPU-Last auf dem Schnitt-Laptop", since: "seit 20 min",
      text: "Rendert „Der Kolk, Nacht 3“. Das endet von selbst, der Hinweis ist nur da, falls es das nicht tut." },
    { id: "vat", level: "bad", group: "Fristen", service: "USt-Abgleich", title: "USt-Voranmeldung Oktober ist überfällig", since: "seit gestern",
      text: "Mit Dauerfristverlängerung war der 10. Dezember der letzte Tag. Voraussichtliche Zahllast: 2.784,45 €." },
    { id: "care", level: "warn", group: "Fristen", service: "Kept", title: "Wartung des NAS steht an", since: "in 4 Tagen",
      text: "Lüfter reinigen und die Sicherung einmal zurückspielen. Passt zum Ausfall, vielleicht in einem Zug." },
    { id: "fire", level: "info", group: "Fristen", service: "Kept", title: "Feuerlöscher im Studio prüfen", since: "in 12 Tagen",
      text: "Das Prüfsiegel läuft am 23. Dezember ab." },
    { id: "inv", level: "warn", group: "Geld", service: "Invoice Ninja", title: "Speiche hat noch nicht bezahlt", since: "seit 9 Tagen",
      text: "Rechnung über 1.190,00 € für den Herbstspot „Licht an“. Eine Erinnerung ist noch nicht verschickt." },
    { id: "mail", level: "warn", group: "Geld", service: "Invoice Ninja", title: "Zwei Rechnungen per Mail nicht erfasst", since: "seit heute",
      text: "Nordhost und Farbraum. Beide Anhänge lassen sich lesen." },
    { id: "abo", level: "info", group: "Geld", service: "Abos", title: "Farbraum Grade verlängert sich", since: "in 9 Tagen",
      text: "Ein Platz, jährlich. Kündbar bis zum 20. Dezember." },
    { id: "gap", level: "warn", group: "Zeiten", service: "Kimai", title: "Mittwoch ist ohne Zeiteintrag", since: "seit 2 Tagen",
      text: "Im Kalender stehen zwei Termine für Nachtwache, zusammen 3,5 Stunden." },
    { id: "off", level: "info", group: "Zeiten", service: "Kimai", title: "Selin ist ab Montag im Urlaub", since: "in 3 Tagen",
      text: "Bis Freitag, 18. Dezember. Der laufende Schnitt liegt bei Folge 5." },
  ],
  drafts: [
    { id: "northlight", name: "Northlight Pictures", km: 144, kmRate: 0.3, trips: 35, rows: [
      { what: "Besprechung, 3. Dezember", hours: 2.5, rate: 95 },
      { what: "Dreh vor Ort, 12. bis 30. November", hours: 26, rate: 95 },
      { what: "Schnitt, 12. November bis 9. Dezember", hours: 51, rate: 95 }] },
    { id: "sendehaus", name: "Sendehaus Graufeld", km: 220, kmRate: 0.3, trips: 2, rows: [
      { what: "Dreh am Moorhof, 4. Dezember", hours: 10.5, rate: 90 },
      { what: "Schnitt, 7. Dezember", hours: 3, rate: 90 }] },
  ],
  more: ["Freelance", "IT", "Reisen", "Studio-IT", "USt-Abgleich", "Abos", "Updates"],
};
