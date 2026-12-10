// Drive the homebrowser headless shell (on the mini, CDP at $HB_CDP_URL) to screenshot
// and scroll-capture the mapo site. The mini cannot reach this machine's server, so the
// page is injected with Page.setDocumentContent: HTML read from MAPO_ROOT with every
// assets/*.webp inlined as a data URI. Google Fonts still load (the mini has internet).
//
// Usage: MAPO_ROOT=<abs path to site/> node cdp-shot.mjs <mode> [args...]
//   shots  <outPrefix> <w> <h> <y0> <y1> <step>   one PNG per scroll stop (lerp on)
//   frames <outPrefix> <w> <h> <y0> <y1> <step>   deterministic: snap smoothing off
//   fps    <seconds>                              rAF counter during a scripted scroll
//   check                                         report load state, fonts, image sizes
//   stops  <outPrefix> <w> <h> <id:px> ...         snap-mode shots at a section + scroll offset
import { readFileSync, writeFileSync, mkdirSync, readdirSync } from "node:fs";
import { join } from "node:path";

const [, , mode, ...rest] = process.argv;
const OUT = process.env.MAPO_OUT || "/tmp/mapo-shots";
mkdirSync(OUT, { recursive: true });
const cdpHttp = process.env.HB_CDP_URL || "http://127.0.0.1:19222";

function pageHtml(snap) {
  const root = process.env.MAPO_ROOT;
  if (!root) throw new Error("MAPO_ROOT required");
  let html = readFileSync(join(root, "index.html"), "utf8");
  html = html.replace(/src="assets\/([^"]+)"/g, (m, f) => {
    const b64 = readFileSync(join(root, "assets", f)).toString("base64");
    return `src="data:image/webp;base64,${b64}"`;
  });
  // pour pieces are created in JS (assets/p/*): inline them as a name → data URI map
  const pdir = join(root, "assets", "p");
  const pmap = Object.fromEntries(readdirSync(pdir).filter((f) => f.endsWith(".webp"))
    .map((f) => [f, `data:image/webp;base64,${readFileSync(join(pdir, f)).toString("base64")}`]));
  html = html.replace("<script>document.documentElement", `<script>window.__P=${JSON.stringify(pmap)}</script>\n<script>document.documentElement`);
  html = html.replace("img.src = `assets/p/${q.file}`", "img.src = window.__P[q.file]");
  if (snap) {
    html = html.replace(
      "const snap = typeof window !== \"undefined\" && (window.__mapoSnap === true || new URLSearchParams(location.search).has('snap'));",
      "const snap = true;"
    );
  }
  return html;
}

const ver = await (await fetch(`${cdpHttp}/json/version`)).json();
const ws = new WebSocket(ver.webSocketDebuggerUrl);
await new Promise((r) => (ws.onopen = r));

let nextId = 1;
const pending = new Map();
const events = [];
ws.onmessage = (m) => {
  const msg = JSON.parse(m.data);
  if (msg.id && pending.has(msg.id)) {
    const { resolve, reject } = pending.get(msg.id);
    pending.delete(msg.id);
    msg.error ? reject(new Error(msg.error.message)) : resolve(msg.result);
  } else if (msg.method) events.push(msg);
};
const send = (method, params = {}, sessionId) =>
  new Promise((resolve, reject) => {
    const id = nextId++;
    pending.set(id, { resolve, reject });
    ws.send(JSON.stringify({ id, method, params, ...(sessionId ? { sessionId } : {}) }));
  });
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

const { targetId } = await send("Target.createTarget", { url: "about:blank" });
const { sessionId } = await send("Target.attachToTarget", { targetId, flatten: true });
const s = (m, p) => send(m, p, sessionId);
await s("Page.enable");
await s("Runtime.enable");

async function openPage(w, h, snap) {
  await s("Emulation.setDeviceMetricsOverride", { width: w, height: h, deviceScaleFactor: 1, mobile: false });
  await s("Page.navigate", { url: "about:blank" });
  const { frameTree } = await s("Page.getFrameTree");
  await s("Page.setDocumentContent", { frameId: frameTree.frame.id, html: pageHtml(snap) });
  await s("Runtime.evaluate", {
    expression: `document.fonts.ready.then(() => document.fonts.check('1em "Playfair Display"') + '/' + document.fonts.check('900 1em "Noto Serif SC"'))`,
    awaitPromise: true,
  });
  await sleep(400);
}

if (mode === "shots" || mode === "frames") {
  const [prefix, w, h, y0, y1, step] = [rest[0], +rest[1], +rest[2], +rest[3], +rest[4], +rest[5]];
  await openPage(w, h, mode === "frames");
  const settle = mode === "shots" ? 700 : 120;
  let n = 0;
  for (let y = y0; y <= y1; y += +step) {
    await s("Runtime.evaluate", { expression: `window.scrollTo({top:${y},behavior:'instant'})` });
    await sleep(settle);
    const fmt = process.env.MAPO_FMT || "png";  // jpeg for long captures: ~10x less to move
    const { data } = await s("Page.captureScreenshot", fmt === "jpeg" ? { format: "jpeg", quality: 92 } : { format: "png" });
    const name = `${prefix}-${String(n).padStart(4, "0")}.${fmt === "jpeg" ? "jpg" : "png"}`;
    writeFileSync(`${OUT}/${name}`, Buffer.from(data, "base64"));
    console.log(name);
    n++;
  }
} else if (mode === "stops") {
  // stops <outPrefix> <w> <h> <s02:1100> ... : section id + scroll px into its runway (snap mode)
  const [prefix, w, h, ...stops] = [rest[0], +rest[1], +rest[2], ...rest.slice(3)];
  await openPage(w, h, true);
  for (const stop of stops) {
    const [id, off] = stop.split(":");
    await s("Runtime.evaluate", { expression: `window.scrollTo({top:document.getElementById('${id}').offsetTop+${+off},behavior:'instant'})` });
    await sleep(250);
    const { data } = await s("Page.captureScreenshot", { format: "png" });
    const name = `${prefix}-${id}-${off}.png`;
    writeFileSync(`${OUT}/${name}`, Buffer.from(data, "base64"));
    console.log(name);
  }
} else if (mode === "fps") {
  const secs = +rest[0] || 8;
  await openPage(1440, 810, false);
  const result = await s("Runtime.evaluate", {
    expression: `new Promise(done => {
      const max = document.getElementById('s01').offsetHeight - innerHeight;
      let y = 0, frames = 0; const t0 = performance.now();
      const stepFn = () => {
        y += max / (${secs} * 60); frames++;
        window.scrollTo({top: Math.min(y, max), behavior: 'instant'});
        if (performance.now() - t0 < ${secs} * 1000) requestAnimationFrame(stepFn);
        else done(JSON.stringify({frames, fps: Math.round(frames / ((performance.now() - t0) / 1000) * 10) / 10}));
      };
      requestAnimationFrame(stepFn);
    })`,
    awaitPromise: true,
    timeout: 120000,
  });
  console.log(JSON.stringify(result.result?.value ?? result));
} else if (mode === "check") {
  await openPage(1440, 810, false);
  const r = await s("Runtime.evaluate", {
    expression: `[document.readyState, document.title, getComputedStyle(document.documentElement).backgroundColor,
      [...document.images].map(i => i.naturalWidth + 'x' + i.naturalHeight).join(','),
      'playfair=' + document.fonts.check('1em "Playfair Display"'), 'notoSC=' + document.fonts.check('900 1em "Noto Serif SC"')].join(' | ')`,
  });
  console.log(r.result?.value);
} else if (mode === "qa") {
  // load + scroll the whole runway, collecting console errors and failed requests
  const msgs = [], failed = [];
  ws.addEventListener("message", () => {});
  const origOnMessage = ws.onmessage;
  ws.onmessage = (m) => {
    const msg = JSON.parse(m.data);
    if (msg.sessionId === sessionId) {
      if (msg.method === "Runtime.consoleAPICalled" && ["error", "warning"].includes(msg.params.type))
        msgs.push(msg.params.type + ": " + msg.params.args.map((a) => a.value ?? a.description ?? "").join(" "));
      if (msg.method === "Runtime.exceptionThrown")
        msgs.push("exception: " + (msg.params.exceptionDetails?.exception?.description || msg.params.exceptionDetails?.text));
      if (msg.method === "Network.loadingFailed") failed.push(msg.params.errorText + " " + (msg.params.type || ""));
    }
    origOnMessage(m);
  };
  await s("Network.enable");
  await openPage(1440, 810, false);
  const max = 3200;
  for (let y = 0; y <= max; y += 320) {
    await s("Runtime.evaluate", { expression: `window.scrollTo({top:${y},behavior:'instant'})` });
    await sleep(150);
  }
  console.log("console problems:", msgs.length ? JSON.stringify(msgs, null, 1) : "none");
  console.log("failed requests:", failed.length ? JSON.stringify(failed, null, 1) : "none");
} else if (mode === "mobile") {
  await openPage(390, 844, false);
  let n = 0;
  for (const y of [0, 800, 1600, 2400]) {
    await s("Runtime.evaluate", { expression: `window.scrollTo({top:${y},behavior:'instant'})` });
    await sleep(700);
    const { data } = await s("Page.captureScreenshot", { format: "png" });
    const name = `mob-${String(n).padStart(2, "0")}.png`;
    writeFileSync(`${OUT}/${name}`, Buffer.from(data, "base64"));
    console.log(name);
    n++;
  }
  const r = await s("Runtime.evaluate", { expression: "document.documentElement.scrollWidth > innerWidth ? 'H-OVERFLOW ' + document.documentElement.scrollWidth : 'no-h-overflow'" });
  console.log(r.result?.value);
} else {
  console.error("unknown mode", mode);
  process.exit(64);
}
await send("Target.closeTarget", { targetId });
ws.close();
console.log("DONE");