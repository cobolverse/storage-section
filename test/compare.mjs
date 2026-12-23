// node test/compare.mjs: GnuCOBOL compiles every program in cob/, and runs DIRECTOR and
// LYRICS next to cobgl's version of them. Both have to give the same cut and the same words.
import { execFileSync } from "node:child_process";
import { readFileSync, readdirSync, mkdtempSync, rmSync } from "node:fs";
import { tmpdir } from "node:os";
import { join, dirname } from "node:path";
import { fileURLToPath } from "node:url";
import { compile } from "../vendor/cobgl/cobgl.js";

const root = join(dirname(fileURLToPath(import.meta.url)), ".."), cob = join(root, "cob");
const cobc = (...args) => execFileSync("cobc", args, { encoding: "utf8", stdio: ["ignore", "pipe", "pipe"] });
let failed = 0;
const fail = (m) => { failed++; console.log(`FAILED ${m}`); };

const programs = readdirSync(cob).filter((f) => f.endsWith(".cbl"));
for (const f of programs) {
  try { cobc("-fsyntax-only", "-I", cob, join(cob, f)); } catch (e) { fail(`${f}: ${e.stderr}`); }
  readFileSync(join(cob, f), "utf8").split("\n").forEach((l, i) => l.length > 72 && fail(`${f}:${i + 1} runs past column 72`));
}
console.log(`${programs.length} programs compiled by GnuCOBOL`);

const dir = mkdtempSync(join(tmpdir(), "storage-section-"));
try {
  const exe = join(dir, "driver");
  cobc("-x", "-o", exe, join(root, "test/DRIVER.cbl"), join(cob, "DIRECTOR.cbl"), join(cob, "LYRICS.cbl"));
  const theirs = execFileSync(exe, { encoding: "utf8" }).trimEnd().split("\n").map((l) => l.split("|"));
  const load = (n) => new Function(compile(readFileSync(join(cob, `${n}.cbl`), "utf8"), { target: "js" }).code)();
  const director = load("DIRECTOR"), lyrics = load("LYRICS"), latin = new TextDecoder("latin1");
  const cutNames = Object.keys(director.L).filter((k) => k !== "SONG_TIME" && k !== "SCENE");
  const sungNames = ["SUNG_AGE", "SUNG_LENGTH", "TOP_SIZE", "BOTTOM_SIZE"];
  if (theirs.length !== 335 || theirs[0].length !== 2 + cutNames.length + 4) fail(`the driver printed ${theirs.length} lines of ${theirs[0].length}`);
  let numbers = 0;
  theirs.forEach((row, n) => {
    director.L.SONG_TIME = n / 2; director.RUN();
    lyrics.L.BAR_NOW = director.L.BAR_AT; lyrics.RUN();
    if (row[0] !== latin.decode(director.L.SCENE)) fail(`${n / 2} s: scene ${row[0]} in GnuCOBOL`);
    if (row[1] !== latin.decode(lyrics.L.SUNG)) fail(`${n / 2} s: words "${row[1]}" in GnuCOBOL`);
    [...cutNames.map((k) => [k, director.L[k]]), ...sungNames.map((k) => [k, lyrics.L[k]])].forEach(([k, v], i) => {
      numbers++;
      if (Math.abs(+row[i + 2] - v) > 0.0011) fail(`${n / 2} s: ${k} is ${row[i + 2].trim()} in GnuCOBOL and ${v} in cobgl`);
    });
  });
  console.log(`${numbers} numbers and ${theirs.length} cards compared`);
} finally { rmSync(dir, { recursive: true }); }
process.exit(failed ? 1 : 0);
