/* Diet & Exercise — service worker: keeps a full copy of the site on the phone.

   How each kind of file is served:
   - The page, styles, script, manifest and exercises.json: network first, so an
     edit shows up the next time you open the site online. The saved copy is used
     when there's no connection, or when the network takes longer than 4 seconds.
   - Demo clips, icons and the Lora font: from the saved copy. Clips are answered
     in byte ranges, because iPhone Safari won't play a video any other way.

   The page sends "save-offline" each time it opens. The worker then downloads
   whatever isn't saved yet (every clip listed in exercises.json, the font, the
   shell) and reports progress back, which the page shows in its footer.

   If you replace a clip but keep its file name, change CACHE below
   (v1 → v2) so phones fetch the new one. */

const CACHE = "diet-and-exercise-v1";
const NETWORK_TIMEOUT_MS = 4000;

const CORE = [
  "./",
  "index.html",
  "styles.css",
  "app.js",
  "exercises.json",
  "manifest.json",
  "icons/icon.svg",
  "icons/favicon-32.png",
  "icons/apple-touch-icon.png",
  "icons/icon-192.png",
  "icons/icon-512.png",
];

// Must match the stylesheet link in index.html exactly.
const FONT_CSS = "https://fonts.googleapis.com/css2?family=Lora:ital,wght@0,400..700;1,400..700&display=swap";
const FONT_SUBSETS = ["latin", "latin-ext"];

/* ── Lifecycle ────────────────────────────────────────── */

self.addEventListener("install", (event) => {
  event.waitUntil(
    caches.open(CACHE)
      .then((cache) => cache.addAll(CORE))
      .then(() => self.skipWaiting())
  );
});

self.addEventListener("activate", (event) => {
  event.waitUntil((async () => {
    const names = await caches.keys();
    await Promise.all(
      names
        .filter((name) => name.startsWith("diet-and-exercise-") && name !== CACHE)
        .map((name) => caches.delete(name))
    );
    await self.clients.claim();
  })());
});

self.addEventListener("message", (event) => {
  if (event.data && event.data.type === "save-offline") event.waitUntil(saveForOffline());
});

/* ── Answering requests ───────────────────────────────── */

self.addEventListener("fetch", (event) => {
  const request = event.request;
  if (request.method !== "GET") return;
  const url = new URL(request.url);

  if (url.href.startsWith(self.registration.scope)) {
    if (url.pathname.endsWith(".mp4")) event.respondWith(videoResponse(request));
    else if (url.pathname.includes("/icons/")) event.respondWith(cacheFirst(request));
    else event.respondWith(networkFirst(event));
  } else if (url.hostname === "fonts.googleapis.com" || url.hostname === "fonts.gstatic.com") {
    event.respondWith(cacheFirst(request));
  }
});

async function networkFirst(event) {
  const request = event.request;
  const cache = await caches.open(CACHE);

  const fromNetwork = fetch(request).then((response) => {
    if (response.ok && response.type === "basic") {
      event.waitUntil(cache.put(request, response.clone()).catch(() => {}));
    }
    return response;
  });
  fromNetwork.catch(() => {}); // a late failure after the timeout isn't an error

  try {
    return await Promise.race([
      fromNetwork,
      new Promise((resolve, reject) => setTimeout(() => reject(new Error("slow network")), NETWORK_TIMEOUT_MS)),
    ]);
  } catch (err) {
    const saved =
      (await cache.match(request, { ignoreSearch: true })) ||
      (request.mode === "navigate" ? await cache.match("./") : undefined);
    return saved || fromNetwork; // nothing saved: keep waiting for the network
  }
}

async function cacheFirst(request) {
  const cache = await caches.open(CACHE);
  const saved = await cache.match(request, { ignoreVary: true });
  if (saved) return saved;
  const response = await fetch(request);
  if (response.ok) cache.put(request, response.clone()).catch(() => {});
  return response;
}

// Videos are saved whole, then answered with the byte range the player asks for.
async function videoResponse(request) {
  const cache = await caches.open(CACHE);
  const key = request.url.split(/[?#]/)[0];
  let saved = await cache.match(key);
  if (!saved) {
    let full;
    try {
      full = await fetch(key);
    } catch (err) {
      return new Response("", { status: 504, statusText: "Offline and not saved yet" });
    }
    if (!full.ok) return full;
    await cache.put(key, full.clone());
    saved = full;
  }
  return rangeResponse(saved, request.headers.get("range"));
}

async function rangeResponse(response, range) {
  const body = await response.arrayBuffer();
  const size = body.byteLength;
  const type = response.headers.get("content-type") || "video/mp4";
  const match = range && /^bytes=(\d*)-(\d*)$/.exec(range.trim());

  if (!match || (match[1] === "" && match[2] === "")) {
    return new Response(body, {
      status: 200,
      headers: { "Content-Type": type, "Content-Length": String(size), "Accept-Ranges": "bytes" },
    });
  }

  let start;
  let end;
  if (match[1] === "") {
    start = Math.max(0, size - Number(match[2])); // "bytes=-500": the last 500 bytes
    end = size - 1;
  } else {
    start = Number(match[1]);
    end = match[2] === "" ? size - 1 : Math.min(Number(match[2]), size - 1);
  }
  if (start >= size || start > end) {
    return new Response("", { status: 416, headers: { "Content-Range": "bytes */" + size } });
  }
  return new Response(body.slice(start, end + 1), {
    status: 206,
    headers: {
      "Content-Type": type,
      "Content-Length": String(end - start + 1),
      "Content-Range": "bytes " + start + "-" + end + "/" + size,
      "Accept-Ranges": "bytes",
    },
  });
}

/* ── Saving everything for offline use ────────────────── */

let saving = null;

function saveForOffline() {
  if (!saving) saving = runSave().finally(() => { saving = null; });
  return saving;
}

async function runSave() {
  const cache = await caches.open(CACHE);
  const wanted = CORE.slice();

  // Every clip named in exercises.json, so new exercises are saved automatically.
  try {
    const dataResponse = await fetch("exercises.json", { cache: "no-cache" }).catch(() => cache.match("exercises.json"));
    const data = await dataResponse.json();
    Object.values(data.exercises || {}).forEach((ex) => {
      if (ex.video && ex.video.src) wanted.push(ex.video.src);
    });
  } catch (err) { /* no data yet: save the rest */ }

  // The Lora font: the stylesheet, then the Latin font files it names.
  wanted.push(FONT_CSS);
  try {
    let css = await cache.match(FONT_CSS, { ignoreVary: true });
    if (!css) {
      css = await fetch(FONT_CSS);
      if (css.ok) await cache.put(FONT_CSS, css.clone());
    }
    if (css.ok) wanted.push(...fontFiles(await css.text()));
  } catch (err) { /* offline: counted as missing below */ }

  const urls = [...new Set(wanted.map((u) => new URL(u, self.location.href).href))];
  const missing = [];
  for (const url of urls) {
    if (!(await cache.match(url, { ignoreVary: true }))) missing.push(url);
  }

  let failed = 0;
  for (let i = 0; i < missing.length; i++) {
    await tellPages({ type: "offline-progress", done: i, total: missing.length });
    try {
      const response = await fetch(missing[i], { cache: "no-cache" });
      if (!response.ok) throw new Error("HTTP " + response.status);
      await cache.put(missing[i], response);
    } catch (err) {
      failed++;
    }
  }

  const result = { type: "offline-done", saved: urls.length - failed, total: urls.length, failed };
  await tellPages(result);
  return result;
}

// Google's stylesheet labels each @font-face with a comment such as /* latin */.
function fontFiles(css) {
  const files = [];
  const pattern = /\/\*\s*([\w-]+)\s*\*\/\s*@font-face\s*{[^}]*?url\((https:\/\/fonts\.gstatic\.com\/[^)]+)\)/g;
  let m;
  while ((m = pattern.exec(css))) {
    if (FONT_SUBSETS.includes(m[1])) files.push(m[2]);
  }
  return files;
}

async function tellPages(message) {
  const pages = await self.clients.matchAll({ type: "window" });
  pages.forEach((page) => page.postMessage(message));
}
