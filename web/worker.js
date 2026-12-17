//python off the page's thread: pyodide, the model's files from manifest.json
//under /pemu, then play.run for each request
import { loadPyodide } from "https://cdn.jsdelivr.net/pyodide/v314.0.8/full/pyodide.mjs";

let py = null;

async function boot() {
  py = await loadPyodide();
  const files = await (await fetch("manifest.json")).json();
  for (const f of files) {
    const text = await (await fetch(f)).text();
    const dir = "/pemu/" + f.split("/").slice(0, -1).join("/");
    py.FS.mkdirTree(dir);
    py.FS.writeFile("/pemu/" + f, text);
  }
  await py.runPythonAsync(`
import sys, json
sys.path.insert(0, "/pemu")
import play
`);
  const ex = py.runPython("json.dumps(play.examples())");
  postMessage({ type: "ready", examples: JSON.parse(ex) });
}

onmessage = (e) => {
  const m = e.data;
  if (m.type !== "run") return;
  const t0 = performance.now();
  try {
    py.globals.set("asm_src", m.asm);
    py.globals.set("setup_src", m.setup);
    const out = py.runPython("json.dumps(play.run(asm_src, setup_src))");
    postMessage({ type: "result", id: m.id, result: JSON.parse(out), ms: performance.now() - t0 });
  } catch (err) {
    postMessage({ type: "result", id: m.id, result: { ok: false, stage: "python", msg: String(err) }, ms: 0 });
  }
};

boot().catch((err) => postMessage({ type: "fail", msg: String(err) }));
