// Voce locale: interfaccia rete-prima, modelli dalla cache (immutabili). Aggiunge COOP/COEP per i thread multipli.
const APP = "voce-app-v12";
const DATA = "voce-data-v1";
const SHELL = ["./", "index.html", "manifest.webmanifest", "icon-180.png", "icon-192.png", "icon-512.png", "fonts/NimbusSans-Regular.woff2?v=3", "fonts/NimbusSans-Italic.woff2?v=3", "fonts/XanhMono-Regular.woff2", "fonts/XanhMono-Italic.woff2"];

self.addEventListener("install", (e) => {
  e.waitUntil(caches.open(APP).then((c) => c.addAll(SHELL)).then(() => self.skipWaiting()));
});
self.addEventListener("activate", (e) => {
  e.waitUntil(caches.keys()
    .then((ks) => Promise.all(ks.filter((k) => k !== APP && k !== DATA).map((k) => caches.delete(k))))
    .then(() => self.clients.claim()));
});
function isolate(r) {
  if (!r || r.status === 0 || r.type === "opaque") return r;
  const h = new Headers(r.headers);
  h.set("Cross-Origin-Opener-Policy", "same-origin");
  h.set("Cross-Origin-Embedder-Policy", "require-corp");
  h.set("Cross-Origin-Resource-Policy", "same-origin");
  return new Response(r.body, { status: r.status, statusText: r.statusText, headers: h });
}
self.addEventListener("fetch", (e) => {
  const req = e.request, u = new URL(req.url);
  if (req.method !== "GET" || u.origin !== location.origin) return;
  if (/\/(models|voices|lib)\//.test(u.pathname)) {
    e.respondWith(caches.open(DATA).then(async (c) => {
      const hit = await c.match(req, { ignoreSearch: true });
      if (hit) return isolate(hit);
      const r = await fetch(req);
      if (r.ok) await c.put(req, r.clone());
      return isolate(r);
    }));
    return;
  }
  e.respondWith(fetch(req).then((r) => {
    if (r.ok) { const cp = r.clone(); caches.open(APP).then((c) => c.put(req, cp)); }
    return isolate(r);
  }).catch(() => caches.match(req, { ignoreSearch: true }).then((r) => r ? isolate(r) : (req.mode === "navigate" ? caches.match("index.html").then(isolate) : Response.error()))));
});
