// DIRECTOR and LYRICS run on the CPU, as JavaScript that cobgl made. A half-typed loop may
// never end, and here that would freeze the page, so a new version first runs in a worker.
import { compile } from "./cobgl/cobgl.js";

const WORKER = URL.createObjectURL(new Blob([`onmessage = ({ data }) => {
  try {
    const { L, RUN } = new Function(data.code)();
    for (const x of [0, 0.3, 8.4, 30, 64, 170]) { L[data.name] = x; RUN(); }
    postMessage("");
  } catch (e) { postMessage(e.message); }
};`], { type: "text/javascript" }));
const ENTRY = { DIRECTOR: ["SONG_TIME", "SCENE", "BAR_AT"], LYRICS: ["BAR_NOW", "SUNG", "SUNG_AGE"] };

export async function cpuProgram(name, source) {
  const { code } = compile(source, { target: "js", file: name }), needs = ENTRY[name];
  const wrong = await new Promise((done) => {
    const w = new Worker(WORKER), end = (m) => { clearTimeout(timer); w.terminate(); done(m); };
    const timer = setTimeout(() => end("This program never gets to its GOBACK."), 1500);
    w.onmessage = (e) => end(e.data);
    w.onerror = (e) => end(e.message);
    w.postMessage({ code, name: needs[0] });
  });
  if (wrong) throw new Error(wrong);
  const made = new Function(code)();
  for (const n of needs) if (!(n in made.L)) throw new Error(`The page needs ${n.replaceAll("_", "-")} in the LINKAGE SECTION of ${name}.`);
  return made;
}
