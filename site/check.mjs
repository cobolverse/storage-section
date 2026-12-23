// node site/check.mjs _site: opens the built site in Chrome and uses it as a visitor would.
// Fails on a script error, a failed request, a shader that doesn't build, sideways scrolling
// or a failed step. SHOTS=dir keeps a picture of every scene.
import { createServer } from "node:http";
import { readFile, mkdir } from "node:fs/promises";
import { createRequire } from "node:module";
import { join, extname, normalize } from "node:path";
import assert from "node:assert/strict";

const require = createRequire(import.meta.url), dir = process.argv[2] || "_site", { SHOTS } = process.env;
const TYPES = { ".html": "text/html; charset=utf-8", ".js": "text/javascript", ".css": "text/css", ".mp3": "audio/mpeg", ".woff2": "font/woff2", ".jpg": "image/jpeg" };
let chromium, options = {};
try { ({ chromium } = require("playwright")); } catch { ({ chromium } = require("playwright-core")); options = { channel: "chrome" }; }

const server = createServer(async (req, res) => {
  const path = new URL(req.url, "http://x").pathname, file = path.endsWith("/") ? `${path}index.html` : path;
  try {
    const body = await readFile(join(dir, normalize(file))), type = { "content-type": TYPES[extname(file)] || "text/plain; charset=utf-8", "accept-ranges": "bytes" };
    const part = /bytes=(\d+)-(\d*)/.exec(req.headers.range || "");        // seeking in the song needs ranges
    if (part) {
      const a = +part[1], z = part[2] ? +part[2] : body.length - 1;
      res.writeHead(206, { ...type, "content-range": `bytes ${a}-${z}/${body.length}` }).end(body.subarray(a, z + 1));
    } else res.writeHead(200, type).end(body);
  } catch { res.writeHead(404).end(); }
}).listen(0);
const url = `http://localhost:${server.address().port}/`;
const browser = await chromium.launch({ ...options, args: ["--use-gl=angle", "--use-angle=swiftshader", "--enable-unsafe-swiftshader"] });
if (SHOTS) await mkdir(SHOTS, { recursive: true });

async function visit(name, viewport, steps, at = url) {
  const context = await browser.newContext({ viewport, permissions: ["clipboard-read", "clipboard-write"] }), page = await context.newPage(), problems = [];
  page.on("pageerror", (e) => problems.push(`script error: ${e.message}`));
  page.on("console", (m) => m.type() === "error" && problems.push(`console: ${m.text()}`));
  page.on("response", (r) => r.status() >= 400 && problems.push(`${r.status()} ${r.url()}`));
  try {
    await page.goto(at);
    await page.waitForFunction(() => window.video?.cut, null, { timeout: 60000 });
    assert.equal(await page.locator("#sorry").isVisible(), false, await page.locator("#sorry").textContent());
    await steps(page);
    const over = await page.evaluate(() => document.documentElement.scrollWidth - document.documentElement.clientWidth);
    if (over > 0) problems.push(`the page scrolls sideways by ${over}px`);
  } catch (e) { problems.push(e.message); }
  console.log(`${name}: ${problems.length ? "FAILED" : "ok"}`);
  for (const p of problems) console.log(`  ${p}`);
  await context.close();
  return problems.length;
}

/** How many different colours the picture has: a dead shader has one. */
const colours = (page) => page.evaluate(() => {
  const p = video.stage.read(), seen = new Set();
  for (let i = 0; i < p.length; i += 4 * 97) seen.add([0, 1, 2].map((c) => Math.round(p[i + c] * 15)).join());
  return seen.size;
});
const wait = (page, scene) => page.waitForFunction((s) => video.cut.SCENE === s, scene);
const settle = (page) => page.evaluate(() => new Promise((r) => { let n = 3; const f = () => (n-- ? requestAnimationFrame(f) : r()); f(); }));

const small = { width: 1000, height: 620 };
let shared = "";
const results = await Promise.all([
  visit("every scene", small, async (page) => {
    const cuts = await page.evaluate(() => video.cuts.map((c) => [c.key, (c.from + c.to) / 2]));
    assert.deepEqual(cuts.map((c) => c[0]), ["TAPE", "TOWER", "RECORD", "FRAMES", "RECORD", "TRACKS", "SWEEP", "RECORD", "BORROW"]);
    for (const [i, [scene, t]] of cuts.entries()) {
      await page.evaluate((s) => video.seek(s), t);
      await wait(page, scene);
      await settle(page);
      assert.ok(await colours(page) > 8, `${scene} draws a picture`);
      assert.equal(await page.locator('#tabs [aria-selected="true"]').textContent(), scene, "the code follows the video");
      if (SHOTS) await page.locator("#screen").screenshot({ path: join(SHOTS, `${i}-${scene}.png`) });
    }
  }),
  visit("play and edit", small, async (page) => {
    const said = page.locator("#said"), area = page.locator("#src textarea");
    await page.locator("#start").click();
    await page.waitForFunction(() => document.querySelector("#song").currentTime > 0.5, null, { timeout: 30000 });
    assert.equal(await page.locator("#poster").isVisible(), false);
    await page.evaluate(() => { document.querySelector("#song").pause(); video.seek(46); });
    await wait(page, "RECORD");
    const before = await page.evaluate(() => Array.from(video.stage.read("PLATE").slice(0, 40000)));
    const good = await area.inputValue();
    await area.fill(good.replace("COMP-1 VALUE 14.", "COMP-1 VALUE 31."));
    await page.waitForSelector("#undo:enabled");
    await settle(page);
    assert.notDeepEqual(await page.evaluate(() => Array.from(video.stage.read("PLATE").slice(0, 40000))), before, "an edit changes the picture");
    await area.fill(good.replace("PERFORM DRAW-RAYS", "PERFORM DRAW-RAY"));
    await page.waitForSelector("#said.bad");
    assert.match(await said.textContent(), /^Line \d+: .*still playing/);
    assert.equal(await page.locator("#src .hit").count(), 1);
    assert.ok(await colours(page) > 8, "the last good version keeps playing");
    await page.locator("#undo").click();
    await page.waitForSelector("#said:not(.bad)");
    assert.equal(await area.inputValue(), good);
    // A slider writes the VALUE clause.
    await page.locator('#dials input[data-name="GROOVES"]').fill("20.95");
    await page.waitForFunction(() => /01 GROOVES +COMP-1 VALUE 20\.95\./.test(document.querySelector("#src textarea").value));
    // Move a cut: the hook starts three bars early.
    await page.locator("#tabs").getByText("DIRECTOR", { exact: true }).click();
    const cut = await page.evaluate(() => video.cuts[2].from), director = await area.inputValue();
    await area.fill(director.replace("WHEN BAR-AT < 16", "WHEN BAR-AT < 13"));
    await page.waitForFunction((t) => video.cuts[2].from < t - 6, cut);
    // A loop that never ends is caught, not run.
    await area.fill(director.replace("           PERFORM COUNT-BEATS\n", "           PERFORM COUNT-BEATS UNTIL 1 = 2\n"));
    await page.waitForSelector("#said.bad", { timeout: 10000 });
    assert.match(await said.textContent(), /never gets to its GOBACK/);
    // The words can be retimed by tapping.
    await page.locator("#tabs").getByText("LYRICS", { exact: true }).click();
    const deck = await area.inputValue();
    await page.locator("#tap").click();
    await page.keyboard.press("t");
    assert.notEqual(await area.inputValue(), deck);
    await page.locator("#tap").click();
    await page.locator("#share").click();
    await page.waitForFunction(() => /^(Copied|The link is)/.test(document.querySelector("#said").textContent));
    shared = await page.evaluate(async () => location.hash || new URL(await navigator.clipboard.readText()).hash);
  }),
  visit("phone", { width: 390, height: 844 }, async (page) => {
    await page.evaluate(() => video.seek(80));
    await wait(page, "FRAMES");
    await settle(page);
    if (SHOTS) await page.screenshot({ path: join(SHOTS, "phone.png") });
  }),
]);
if (shared) results.push(await visit("a shared link", small, async (page) => {
  assert.equal(await page.locator("#tabs .mine").count() >= 2, true, "the link brings the changes along");
  assert.match(await page.locator("#tabs .mine").first().textContent(), /RECORD/);
}, url + shared));
else { console.log("a shared link: FAILED\n  no link was made"); results.push(1); }
await browser.close();
server.close();
process.exit(results.some(Boolean) ? 1 : 0);
