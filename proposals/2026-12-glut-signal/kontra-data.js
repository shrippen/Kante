/* Made-up data: a piece from Theo Lindqvist's score for Harbour Lights (Studio Weber world). */
"use strict";

const DATA = {
  piece: { title: "Nebelhorn", from: "Harbour Lights, Theo Lindqvist", bpm: 84, beats: 4, perBeat: 2 },
  // Eight eighths a bar: string and fret, "-" is a rest
  bars: [
    "E0 E0 E3 E0 A0 E0 A2 A0", "E0 E0 E3 E0 D0 A3 A2 E3", "E0 E0 E3 E0 A0 E0 D2 D0", "A2 A2 D0 A2 E2 A0 A2 D0",
    "E0 E0 E3 E0 A0 E0 A2 A0", "G0 - D2 - D0 - A3 A2", "A0 A2 A3 D0 D2 A3 G0 D2", "E0 - - - E3 E2 E1 E0",
  ],
  // Where the simulated player misses: note index -> what happened
  misses: { 6: "früh", 13: "falsch", 21: "früh", 30: "spät", 44: "falsch", 46: "früh", 48: "falsch", 50: "früh" },
  // How early or late the hits were, in steps of 10 ms around the beat
  timing: { values: [0, 1, 3, 9, 16, 12, 5, 3, 1, 0], labels: ["-50", "-40", "-30", "-20", "-10", "0", "+10", "+20", "+30", "+40"] },
  week: { goal: 20, days: [["Mo", 18], ["Di", 25], ["Mi", 0], ["Do", 22], ["Fr", 9], ["Sa", 0], ["So", 0]] },
  lesson: { title: "Leere Saiten dämpfen", text: "Damit zwischen zwei Tönen wirklich Ruhe ist.", minutes: 6 },
  strings: [
    { id: "G", name: "G-Saite", midi: 43, hz: 98, color: "--fg1" },
    { id: "D", name: "D-Saite", midi: 38, hz: 73.42, color: "--yellow" },
    { id: "A", name: "A-Saite", midi: 33, hz: 55, color: "--cyan" },
    { id: "E", name: "E-Saite", midi: 28, hz: 41.2, color: "--purple" },
  ],
  names: ["C", "Cis", "D", "Dis", "E", "F", "Fis", "G", "Gis", "A", "B", "H"],
};
