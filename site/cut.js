// A visitor's version, as text in a link: the programs they changed, deflated, in base64url.
const through = async (bytes, stream) => new Uint8Array(await new Response(new Blob([bytes]).stream().pipeThrough(stream)).arrayBuffer());

export async function writeCut(programs) {
  const bytes = await through(new TextEncoder().encode(JSON.stringify(programs)), new CompressionStream("deflate-raw"));
  return `cut=${btoa(Array.from(bytes, (b) => String.fromCharCode(b)).join("")).replaceAll("+", "-").replaceAll("/", "_").replace(/=+$/, "")}`;
}

/** The programs in a link, or none if it isn't one of ours. */
export async function readCut(hash, names) {
  try {
    const at = hash.match(/^#cut=([\w-]+)$/)[1].replaceAll("-", "+").replaceAll("_", "/");
    const made = JSON.parse(new TextDecoder().decode(await through(Uint8Array.from(atob(at), (c) => c.charCodeAt(0)), new DecompressionStream("deflate-raw"))));
    return Object.fromEntries(Object.entries(made).filter(([n, s]) => names.includes(n) && typeof s === "string" && s.length < 100000));
  } catch { return {}; }
}
