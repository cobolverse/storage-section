// The COBOL that makes the video, in the order of the tabs. `scene` programs take turns
// drawing the plates; DIRECTOR says whose turn it is by this name.
export const PROGRAMS = [
  { name: "TAPE", scene: true, label: "IDENTIFICATION", what: "The intro: a tape drive winds up." },
  { name: "TOWER", scene: true, label: "WORKING-STORAGE", what: "Every window is a byte. Once a snare has switched it on, it stays on." },
  { name: "RECORD", scene: true, label: "Hook", what: "The hook. The bars around the record are the sound you hear." },
  { name: "FRAMES", scene: true, label: "LOCAL-STORAGE", what: "Every call opens a frame of its own, inside the one that called it." },
  { name: "TRACKS", scene: true, label: "EXTERNAL", what: "One slab shared by every track, then one track for every thread." },
  { name: "SWEEP", scene: true, label: "INITIALIZE", what: "Letters go to spaces, numbers to zeros, and FILLER is skipped." },
  { name: "BORROW", scene: true, label: "LINKAGE", what: "An empty box on a wire. What shows in it belongs to the caller." },
  { name: "PRESS", what: "Prints every scene: the dots, the inks, and the words on top." },
  { name: "DIRECTOR", js: true, what: "Decides which scene is on, when it cuts, and in what colours." },
  { name: "LYRICS", js: true, what: "The words, and the bar each line starts on, in hundredths." },
  { name: "CHADS", what: "Paper chads that fall on the hooks. Called once for each chad." },
  { name: "CHAD", what: "Draws one chad." },
];
