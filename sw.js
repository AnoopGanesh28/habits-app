// Opens the saved copy at once and refreshes it in the background, so updates appear the next time it opens.
const CACHE = 'habits-2';
const FILES = ['./', 'manifest.webmanifest', 'icon-180.png', 'icon-192.png', 'icon-512.png',
  'fonts/brush.woff2', 'fonts/mincho-800.woff2', 'fonts/gothic-400.woff2', 'fonts/gothic-700.woff2'];
self.addEventListener('install', e => e.waitUntil(
  caches.open(CACHE).then(c => c.addAll(FILES.map(f => new Request(f, { cache: 'reload' })))).then(() => self.skipWaiting())));
self.addEventListener('activate', e => e.waitUntil(
  caches.keys().then(keys => Promise.all(keys.filter(k => k.startsWith('habits-') && k !== CACHE).map(k => caches.delete(k)))).then(() => self.clients.claim())));
self.addEventListener('fetch', e => {
  const url = new URL(e.request.url);
  if (e.request.method !== 'GET' || url.origin !== location.origin) return;   // GitHub traffic is never cached
  const key = e.request.mode === 'navigate' ? './' : e.request;
  const fresh = fetch(e.request, { cache: 'no-cache' }).then(async r => {
    if (r.ok) await (await caches.open(CACHE)).put(key, r.clone());
    return r;
  });
  e.respondWith(caches.match(key).then(hit => hit || fresh));
  e.waitUntil(fresh.catch(() => {}));
});
