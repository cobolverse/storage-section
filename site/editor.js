// A textarea with coloured COBOL under it.

export const esc = (s) => String(s).replace(/[&<>"]/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" })[c]);

const WORDS = new Set(`ADD ALL AND BY CALL COMP-1 COMP-2 COMP-5 COMPUTE CONTINUE COPY DATA DIVIDE DIVISION ELSE END-EVALUATE END-IF END-PERFORM EVALUATE EXIT
EXTERNAL FILLER FROM FUNCTION GOBACK IDENTIFICATION IF INITIAL INTO IS LINKAGE LOCAL-STORAGE MOVE MULTIPLY NOT OCCURS OR OTHER PERFORM PIC PROCEDURE
PROGRAM-ID REDEFINES SECTION SET SPACE SPACES SUBTRACT THRU TO TRUE UNTIL USING VALUE VARYING WHEN WORKING-STORAGE ZERO`.split(/\s+/));
const TOKEN = /(\*>.*$)|("(?:[^"]|"")*"?)|([A-Za-z0-9][A-Za-z0-9-]*(?:\.\d+)?)|([^A-Za-z0-9"*]+|\*)/g;

function line(text) {
  if (/^.{6}[*/]/.test(text)) return `<span class="c">${esc(text)}</span>`;
  return text.replace(TOKEN, (m, comment, string, word) => {
    if (comment) return `<span class="c">${esc(comment)}</span>`;
    if (string) return `<span class="s">${esc(string)}</span>`;
    if (!word) return esc(m);
    if (WORDS.has(word.toUpperCase())) return `<span class="k">${word}</span>`;
    return /^[\d.]+$/.test(word) ? `<span class="n">${word}</span>` : word;
  });
}

/** Fill `el` with an editor. onChange runs a moment after the last keystroke. */
export function editor(el, { label, onChange, wait = 220 }) {
  el.innerHTML = '<div class="in"><pre aria-hidden="true"></pre><textarea spellcheck="false" autocapitalize="off" autocomplete="off" autocorrect="off" wrap="off"></textarea></div>';
  const pre = el.querySelector("pre"), area = el.querySelector("textarea");
  area.setAttribute("aria-label", label);
  let bad = 0, timer = 0;
  const paint = () => { pre.innerHTML = `${area.value}\n `.split("\n").map((l, i) => `<span class="ln${i + 1 === bad ? " hit" : ""}">${line(l)}</span>`).join(""); };
  area.addEventListener("input", () => { bad = 0; paint(); clearTimeout(timer); timer = setTimeout(() => { timer = 0; onChange(area.value); }, wait); });
  return {
    get text() { return area.value; },
    get waiting() { return timer !== 0; },
    /** Finish a change that is still waiting, before the text is swapped for another. */
    flush() { if (timer) { clearTimeout(timer); timer = 0; onChange(area.value); } },
    set(text, { keep = false } = {}) { area.value = text; bad = 0; paint(); if (!keep) el.scrollTo(0, 0); },
    mark(n) { if (bad !== n) { bad = n; paint(); } },
    show(n) { el.scrollTo({ top: n * 20 - el.clientHeight / 2 }); },
  };
}
