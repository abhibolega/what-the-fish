// What the Fish: network-first service worker.
// Always asks the live site first, so new uploads reach every phone straight away.
// With no internet it opens the copy saved on the last visit, for solo play.
const C = "wtf-v1";
const FONTS = /^https:\/\/fonts\.(googleapis|gstatic)\.com\//;
self.addEventListener("install", () => self.skipWaiting());
// Only touch this game's own caches: other games on the same site keep theirs.
self.addEventListener("activate", e => e.waitUntil(
  caches.keys().then(k => Promise.all(k.filter(x => x.startsWith("wtf-") && x !== C).map(x => caches.delete(x)))).then(() => self.clients.claim())
));
self.addEventListener("fetch", e => {
  const r = e.request, u = new URL(r.url);
  if (u.searchParams.has("off")) return;   // the update check must see the live file, and is never stored
  if (r.method !== "GET" || (u.origin !== location.origin && !FONTS.test(r.url))) return;
  const page = r.mode === "navigate", key = page ? new URL("./", self.registration.scope).href : r.url;
  const live = FONTS.test(r.url) ? fetch(r) : fetch(r.url, { cache: "no-cache", credentials: "same-origin" });
  const saved = async () => (await caches.open(C)).match(key);
  const net = live.then(res => {
    if (res.ok || res.type === "opaque") { const copy = res.clone(); e.waitUntil(caches.open(C).then(c => c.put(key, copy)).catch(() => {})); }
    return res;
  });
  // With a very weak signal, don't keep the player waiting: after 5 seconds the saved copy opens.
  const slow = new Promise(ok => setTimeout(async () => { const s = page && await saved().catch(() => null); if (s) ok(s); }, 5000));
  e.respondWith(Promise.race([net, slow]).catch(async () => (await saved()) || Response.error()));
});
