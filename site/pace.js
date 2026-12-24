// How big a sheet to print on, from 1 (full size) down to about 0.4, when frames come late.
// A smaller sheet only helps when the graphics card is what's slow. A screen that refreshes 24
// times a second, or a browser saving power, is just as late on a small sheet: then go back.

const LATE = 34, PAUSE = 500, ENOUGH = 20;

/** Returns pace(took, playing): give it each frame's milliseconds, get the size to print at. */
export function createPace() {
  let quality = 1, late = 0, sum = 0, count = 0;
  let before = null;              // the size and the time per frame before the last step down
  let held = 0;                   // the time per frame that a smaller sheet doesn't help with
  return (took, playing) => {
    if (!playing || took <= LATE || took >= PAUSE) {
      late = Math.max(0, late - 0.5);
      if (!late) sum = count = 0;
      return quality;
    }
    late++; sum += took; count++;
    if (late <= ENOUGH) return quality;
    const now = sum / count;
    late = sum = count = 0;
    if (before && now > before.took * 0.9) {
      quality = before.quality;
      held = now;
      before = null;
    } else if (now > held * 1.25 && quality > 0.4) {
      before = { quality, took: now };
      quality *= 0.8;
    }
    return quality;
  };
}
