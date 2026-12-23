import { compile, withDial, CobolError } from "./cobgl/cobgl.js";
import { createStage } from "./cobgl/stage.js";
import { listen } from "./cobgl/sound.js";
import { editor } from "./editor.js";
import { PROGRAMS } from "./programs.js";
import { cpuProgram } from "./cpu.js";
import { readCut, writeCut } from "./cut.js";

const $ = (s) => document.querySelector(s);
const song = $("#song"), still = matchMedia("(prefers-reduced-motion: reduce)");
const DURATION = 167.66, POSTER = 15.6;        // seconds; the poster is the title in the intro
const text = async (url) => { const r = await fetch(url); if (!r.ok) throw new Error(`${url}: ${r.status}`); return r.text(); };

const original = Object.fromEntries(await Promise.all(PROGRAMS.map(async ({ name }) => [name, await text(`cob/${name}.cbl`)])));
const books = { SHOT: await text("cob/SHOT.cpy") };
const sources = { ...original };                // what is in the editor
const running = { ...original };                // what last compiled
const cpu = {};                                 // DIRECTOR and LYRICS, on this side of the GPU

/* ---- the stage */
let stage = null;
function passes(from) {
  return [
    ...PROGRAMS.filter((p) => p.scene).map(({ name }) => ({ name, pixel: from[name], file: name, to: "PLATE" })),
    { name: "CHADS", vertex: from.CHADS, vertexFile: "CHADS", pixel: from.CHAD, file: "CHAD", to: "PLATE", mode: "points", count: 170, blend: "over" },
    { name: "PRESS", pixel: from.PRESS, file: "PRESS" },
  ];
}
try { stage = createStage($("#screen"), { books, pixelRatio: 1 }); }
catch { sorry("This browser has no WebGL 2, so the COBOL has no graphics card to run on. The song and the code still work."); }
function sorry(message) { $("#sorry").textContent = message; $("#sorry").hidden = false; }

/** Try a new version of one program. Returns null, or what is wrong with it; then the old one keeps running. */
async function run(name, source) {
  try {
    if (PROGRAMS.find((p) => p.name === name).js) {
      const made = await cpuProgram(name, source);
      if (sources[name] !== source) return null;           // typed on in the meantime
      cpu[name] = made;
      if (name === "DIRECTOR") drawCuts();
    } else if (stage) {
      const { ok, error } = stage.edit(passes({ ...running, [name]: source }));
      if (!ok) return error;
    } else compile(source, { books, memory: true });
  } catch (e) {
    return { message: e.message, line: e instanceof CobolError ? e.line : 0, file: e.file };
  }
  running[name] = source;
  return null;
}

/* ---- time. The audio clock moves in steps, so go by the system's between them. */
let clockAt = 0, clockSince = 0, started = false;
function songTime(now) {
  if (!started) return POSTER;
  if (song.paused) return song.currentTime;
  const guess = clockAt + (now - clockSince) / 1000;
  if (Math.abs(guess - song.currentTime) > 0.08) { clockAt = song.currentTime; clockSince = now; return clockAt; }
  return guess;
}

/* ---- one frame */
const names = (L) => Object.fromEntries(Object.entries(L).map(([k, v]) => [k.replaceAll("_", "-"), v]));
const latin = new TextDecoder("latin1");
function direct(seconds) {
  const { L, RUN } = cpu.DIRECTOR;
  L.SONG_TIME = seconds;
  RUN();
  const cut = names(L);
  cut.SCENE = latin.decode(L.SCENE).trim();
  return cut;
}
function words(bar) {
  const { L, RUN } = cpu.LYRICS;
  L.BAR_NOW = bar;
  RUN();
  const all = latin.decode(L.SUNG);
  return { "SUNG-TOP": all.slice(0, 30), "SUNG-BOTTOM": all.slice(30, 60), "SUNG-AGE": L.SUNG_AGE, "TOP-SIZE": L.TOP_SIZE, "BOTTOM-SIZE": L.BOTTOM_SIZE };
}

let ear = null, scene = "", colours = "", quality = 1, slow = 0, before = 0, last = null;
const quiet = { BASS: 0, TREBLE: 0, SPECTRUM: new Float32Array(64) };
function fit() {
  const box = $("#screen"), ratio = Math.min(devicePixelRatio || 1, 2);
  let w = box.clientWidth * ratio, h = box.clientHeight * ratio;
  const k = Math.min(1, Math.sqrt(2.1e6 / (w * h))) * quality;          // about 1920 by 1080 at most
  stage.size = [Math.max(2, Math.round(w * k)), Math.max(2, Math.round(h * k))];
}
function draw(now) {
  const seconds = songTime(now), cut = last = direct(seconds);
  const known = PROGRAMS.some((p) => p.scene && p.name === cut.SCENE);
  if (cut.SCENE !== scene) { scene = cut.SCENE; onScene(); }
  const print = ["PAPER", "INK-1", "INK-2", "INK-K"].map((i) => `rgb(${["R", "G", "B"].map((c) => Math.round(255 * Math.max(0, Math.min(1, cut[`${i}-${c}`])))).join(" ")})`);
  if (print.join() !== colours) {
    colours = print.join();
    ["--paper", "--ink-1", "--ink-2", "--key"].forEach((v, i) => document.documentElement.style.setProperty(v, print[i]));
  }
  if (stage) {
    fit();
    const only = known ? [cut.SCENE, "PRESS"] : ["PRESS"];
    if (cut.CONFETTI > 0) only.push("CHADS");
    delete cut.SCENE;
    const { BASS, TREBLE, SPECTRUM } = ear && !song.paused ? ear.read() : quiet;
    stage.frame({ ...cut, ...words(cut["BAR-AT"]), CLOCK: started ? seconds : still.matches ? 0 : now / 1000, BASS, TREBLE, SPECTRUM }, { only });
    cut.SCENE = scene;
  }
  $("#needle").style.left = `${(started ? seconds : 0) / DURATION * 100}%`;
  const clock = `${Math.floor((started ? seconds : 0) / 60)}:${String(Math.floor((started ? seconds : 0) % 60)).padStart(2, "0")}`;
  if ($("#time").textContent !== clock) {
    $("#time").textContent = clock;
    $("#line").setAttribute("aria-valuenow", Math.floor(seconds));
    $("#line").setAttribute("aria-valuetext", `${clock}, ${scene}`);
  }
}
let failing = "";
function frame(now) {
  requestAnimationFrame(frame);
  const took = now - before;
  before = now;
  // Can't keep up? Print on a smaller sheet.
  if (!song.paused && took > 34 && took < 500) slow++; else slow = Math.max(0, slow - 0.5);
  if (slow > 20 && quality > 0.4) { quality *= 0.8; slow = 0; }
  try { draw(now); failing = ""; }
  catch (e) { if (failing !== e.message) { failing = e.message; say(e.message, true); } }
}

/* ---- the player */
let audio = null;
async function play() {
  if (!started) { started = true; $("#poster").hidden = true; if (stage) stage.reset(); }
  if (!audio) {
    audio = new AudioContext();
    const node = audio.createMediaElementSource(song);
    node.connect(audio.destination);
    ear = listen(node);
  }
  audio.resume();
  if (song.ended || song.currentTime > DURATION - 0.3) song.currentTime = 0;
  try { await song.play(); } catch (e) { say(`The song didn't start: ${e.message}`, true); }
}
const toggle = () => (song.paused ? play() : song.pause());
const seek = (t) => { song.currentTime = Math.max(0, Math.min(DURATION - 0.1, t)); clockAt = song.currentTime; clockSince = performance.now(); if (!started) { started = true; $("#poster").hidden = true; } };
for (const e of ["play", "pause", "ended"]) song.addEventListener(e, () => {
  clockAt = song.currentTime; clockSince = performance.now();
  $("#play").setAttribute("aria-label", song.paused ? "Play" : "Pause");
  $("#play-icon").setAttribute("d", song.paused ? "M6 3l15 9-15 9z" : "M5 3h5v18H5zM14 3h5v18h-5z");
});
song.addEventListener("error", () => sorry("The song didn't load. Reload the page to try again."));
$("#start").onclick = $("#play").onclick = toggle;
$("#start").onclick = () => { play(); $("#play").focus(); };
$("#mute").onclick = () => { song.muted = !song.muted; $("#mute").setAttribute("aria-pressed", song.muted); };
$("#full").onclick = () => (document.fullscreenElement ? document.exitFullscreen() : $("#app").requestFullscreen?.());
const code = (on) => { $("#app").classList.toggle("no-code", !on); $("#code-toggle").setAttribute("aria-pressed", on); };
$("#code-toggle").onclick = () => code($("#app").classList.contains("no-code"));

const bar = $("#line");
const point = (e) => { const r = bar.getBoundingClientRect(); seek((e.clientX - r.left) / r.width * DURATION); };
bar.addEventListener("pointerdown", (e) => { bar.setPointerCapture(e.pointerId); point(e); });
bar.addEventListener("pointermove", (e) => { if (bar.hasPointerCapture(e.pointerId)) point(e); });
bar.setAttribute("aria-valuemax", Math.floor(DURATION));
bar.addEventListener("keydown", (e) => {
  const by = { ArrowLeft: -5, ArrowRight: 5, PageDown: -20, PageUp: 20 }[e.key];
  if (by) { seek(song.currentTime + by); e.preventDefault(); }
  if (e.key === "Home") { seek(0); e.preventDefault(); }
});
addEventListener("keydown", (e) => {
  if (e.target.closest("textarea, input, button, a") || e.ctrlKey || e.metaKey || e.altKey) return;
  if (e.key === " ") { toggle(); e.preventDefault(); }
});

/** The strip under the picture is DIRECTOR's cut: ask it about every quarter of a second. */
let cuts = [];
function drawCuts() {
  cuts = [];
  for (let t = 0; t < DURATION; t += 0.25) {
    const c = direct(t), key = c.SCENE;
    if (cuts.at(-1)?.key === key) cuts.at(-1).to = t + 0.25;
    else cuts.push({ key, from: t, to: t + 0.25, ink: `rgb(${["R", "G", "B"].map((x) => Math.round(255 * c[`INK-2-${x}`])).join(" ")})` });
  }
  $("#cuts").replaceChildren(...cuts.map((c) => {
    const s = document.createElement("span"), p = PROGRAMS.find((x) => x.name === c.key);
    s.style.cssText = `width:${(c.to - c.from) / DURATION * 100}%`;
    s.style.setProperty("--c", c.ink);
    s.textContent = p?.label ?? c.key;
    s.title = p?.label ?? c.key;
    return s;
  }));
  for (const s of $("#cuts").children) if (s.scrollWidth > s.clientWidth + 1) s.textContent = "";
  scene = "";
}
addEventListener("resize", () => drawCuts());

/* ---- the code */
let open = "TAPE", dialsOf = "";
const page = editor($("#src"), { label: "COBOL source", onChange: changed });
function say(message, bad = false) { $("#said").textContent = message; $("#said").className = bad ? "bad" : ""; }

async function changed(source) {
  const name = open;
  sources[name] = source;
  const start = performance.now(), wrong = await run(name, source);
  if (sources[name] !== source) return;
  mine();
  if (name !== open) return;
  if (wrong) {
    // The GPU's own complaints are about GLSL; COBOL's have a line.
    page.mark(wrong.file === name || !wrong.file ? wrong.line : 0);
    say(`${wrong.line ? `Line ${wrong.line}: ` : ""}${wrong.message} The last version that worked is still playing.`, true);
  } else {
    page.mark(0);
    say(source === original[name] ? "This is the original." : `Compiled in ${Math.max(1, Math.round(performance.now() - start))} ms and on the air.`);
    drawDials();
  }
}
function mine() {
  for (const b of $("#tabs").children) b.classList.toggle("mine", sources[b.dataset.name] !== original[b.dataset.name]);
  $("#undo").disabled = sources[open] === original[open];
}

function drawDials() {
  let dials = [];
  try { dials = compile(running[open], PROGRAMS.find((p) => p.name === open).js ? { target: "js" } : { books, memory: true, dials: true }).dials.filter((d) => d.min !== null && d.max !== null); } catch { return; }
  const shape = open + dials.map((d) => [d.name, d.min, d.max]).join();
  if (shape !== dialsOf) {
    dialsOf = shape;
    $("#dials").replaceChildren(...dials.map((d) => {
      const label = document.createElement("label"), out = document.createElement("output"), input = document.createElement("input");
      input.type = "range"; input.min = d.min; input.max = d.max; input.step = d.type === "int" ? 1 : (d.max - d.min) / 400; input.dataset.name = d.name;
      input.addEventListener("input", () => {
        const now = dialsNow.find((x) => x.name === d.name);
        if (!now || page.waiting) return;
        page.set(withDial(running[open], now, +input.value), { keep: true });
        changed(page.text);
      });
      label.append(d.name, out, input);
      return label;
    }));
  }
  dialsNow = dials;
  for (const d of dials) {
    const input = $(`#dials input[data-name="${CSS.escape(d.name)}"]`);
    if (document.activeElement !== input) input.value = d.value;
    input.previousElementSibling.textContent = d.value;
  }
}
let dialsNow = [];

function show(name) {
  page.flush();
  open = name;
  for (const b of $("#tabs").children) { b.setAttribute("aria-selected", b.dataset.name === name); b.tabIndex = b.dataset.name === name ? 0 : -1; }
  const p = PROGRAMS.find((x) => x.name === name);
  $("#what").textContent = p.what;
  $("#cancel").hidden = !/^ {7}01 LIT /m.test(sources[name]);
  $("#tap").hidden = name !== "LYRICS";
  page.set(sources[name]);
  mine();
  if (sources[name] !== running[name]) changed(sources[name]);
  else { say(`${sources[name].trimEnd().split("\n").length} lines of COBOL. Change any of them.`); drawDials(); }
  // Start the reader at the part that's meant for turning.
  const at = sources[name].split("\n").findIndex((l) => /Change these while it plays/.test(l));
  if (at > 0) page.show(at + 6);
}
$("#tabs").replaceChildren(...PROGRAMS.map(({ name }) => {
  const b = document.createElement("button");
  b.type = "button"; b.role = "tab"; b.dataset.name = name; b.textContent = name;
  b.onclick = () => { $("#follow").checked = false; show(name); };
  return b;
}));
$("#tabs").addEventListener("keydown", (e) => {
  const step = { ArrowRight: 1, ArrowLeft: -1 }[e.key];
  if (!step) return;
  const all = [...$("#tabs").children], next = all[(all.indexOf(document.activeElement) + step + all.length) % all.length];
  next.focus(); next.click();
});
function onScene() {
  for (const b of $("#tabs").children) b.classList.toggle("live", b.dataset.name === scene);
  const at = songTime(performance.now());
  [...$("#cuts").children].forEach((s, i) => s.classList.toggle("on", at >= cuts[i].from && at < cuts[i].to));
  // Never take the page away from someone who is typing.
  const busy = $("#code").contains(document.activeElement) && document.activeElement.matches("textarea, input[type=range]");
  if ($("#follow").checked && !busy && scene !== open && PROGRAMS.some((p) => p.name === scene)) show(scene);
}
$("#follow").onchange = () => { if ($("#follow").checked && PROGRAMS.some((p) => p.name === scene)) show(scene); };
$("#undo").onclick = () => { page.set(original[open], { keep: true }); changed(original[open]); };
$("#cancel").onclick = () => { stage?.reset(); say("CANCEL: every byte of WORKING-STORAGE is back to its VALUE."); };
$("#share").onclick = async () => {
  page.flush();
  const changedOnes = Object.fromEntries(Object.entries(running).filter(([n, s]) => s !== original[n]));
  const url = new URL(location.href);
  url.hash = Object.keys(changedOnes).length ? await writeCut(changedOnes) : "";
  try { await navigator.clipboard.writeText(url.href); say(Object.keys(changedOnes).length ? "Copied. The link holds your COBOL." : "Copied. You haven't changed anything yet, so it opens the original."); }
  catch { history.replaceState(null, "", url.href); say("The link is in the address bar now."); }
};

/* ---- timing the words: T means "this line starts now" */
const CARD = /(PIC 9\(5\) {2}VALUE )(\d{5})(\.)/g;
let card = -1;
$("#tap").onclick = () => {
  card = card < 0 ? 0 : -1;
  $("#tap").setAttribute("aria-pressed", card >= 0);
  document.activeElement.blur();
  say(card >= 0 ? "Play the song and press T as each line starts. The next line of the deck gets that bar." : "Done. Copy a link to keep the timing, or copy the text.");
};
addEventListener("keydown", (e) => {
  if (card < 0 || e.key.toLowerCase() !== "t" || e.repeat || e.target.closest("textarea")) return;
  const now = Math.round(direct(songTime(performance.now()))["BAR-AT"] * 100);
  const bars = [...sources.LYRICS.matchAll(CARD)].map((m) => +m[2]);
  const at = bars.reduce((best, b, i) => (Math.abs(b - now) < Math.abs(bars[best] - now) && i >= card ? i : best), Math.min(card, bars.length - 1));
  card = at + 1;
  let i = -1;
  sources.LYRICS = sources.LYRICS.replace(CARD, (m, a, b, c) => (++i === at ? a + String(now).padStart(5, "0") + c : m));
  page.set(sources.LYRICS, { keep: true });
  changed(sources.LYRICS);
});

/* ---- go */
$("#screen").addEventListener("webglcontextlost", () => sorry("The graphics card gave up on that program. Reload the page to start again."));
$("#screen").addEventListener("webglcontextrestored", () => { $("#sorry").hidden = true; });
for (const { name, js } of PROGRAMS) if (js) cpu[name] = await cpuProgram(name, original[name]);
if (stage) { const { ok, error } = stage.edit(passes(original)); if (!ok) sorry(`${error.file} line ${error.line}: ${error.message}`); }
drawCuts();
if (matchMedia("(max-width: 860px)").matches === false || location.hash.length > 1) code(true);
show("TAPE");
if (location.hash.length > 1) {
  const theirs = await readCut(location.hash, PROGRAMS.map((p) => p.name));
  for (const [name, source] of Object.entries(theirs)) {
    sources[name] = source;
    const wrong = await run(name, source);
    if (wrong) say(`${name}: ${wrong.message}`, true);
  }
  if (Object.keys(theirs).length) { show(Object.keys(theirs)[0]); $("#follow").checked = false; }
}
addEventListener("hashchange", () => location.reload());
requestAnimationFrame(frame);
// For check.mjs.
window.video = { seek, get cut() { return last; }, get cuts() { return cuts; }, stage };
