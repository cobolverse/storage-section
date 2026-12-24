// node test/pace.mjs: a slow card gets a smaller sheet, a slow screen doesn't.
import assert from "node:assert/strict";
import { createPace } from "../site/pace.js";

/** Plays `frames` frames; `cost(quality)` is how long one takes. Returns the size at the end. */
function play(cost, frames = 2000, pace = createPace()) {
  let quality = 1;
  for (let i = 0; i < frames; i++) quality = pace(cost(quality), true);
  return quality;
}

assert.equal(play(() => 16.7), 1, "60 frames a second");
assert.equal(play(() => 41.7), 1, "a screen that refreshes 24 times a second");
assert.equal(play((q) => Math.max(41.7, 10 * q * q)), 1, "the same, with a fast card");
const slow = play((q) => 60 * q * q);
assert.ok(slow < 0.8 && 60 * slow * slow <= 34, `a slow card ends up smooth, at ${slow}`);
assert.ok(play((q) => 900 * q * q / 2) > 0.3, "never smaller than it can be read");
// Held at full size by the screen, then a scene comes that really is too much.
const pace = createPace();
play(() => 41.7, 500, pace);
assert.ok(play((q) => 120 * q * q, 500, pace) < 1, "a heavier scene still counts");
console.log("pace: ok");
