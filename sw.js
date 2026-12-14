// Service Worker for Siap Siaga PWA (Offline App Shell, Never Cache Live API)
const CACHE_NAME = 'siapsiaga-v2.4';
const ASSETS_TO_CACHE = [
  './',
  './index.html',
  './css/style.css',
  './js/patrol_routes.js',
  './js/app.js',
  './manifest.json'
];

self.addEventListener('install', (e) => {
  e.waitUntil(
    caches.open(CACHE_NAME).then((cache) => cache.addAll(ASSETS_TO_CACHE)).catch(() => {})
  );
  self.skipWaiting();
});

self.addEventListener('activate', (e) => {
  e.waitUntil(
    caches.keys().then((keyList) =>
      Promise.all(keyList.map((key) => (key !== CACHE_NAME ? caches.delete(key) : null)))
    )
  );
  self.clients.claim();
});

self.addEventListener('fetch', (e) => {
  const url = new URL(e.request.url);

  // Never cache REST API calls or non-GET requests
  if (e.request.method !== 'GET' || url.pathname.includes('/api/')) {
    e.respondWith(fetch(e.request));
    return;
  }

  // Network-first with cache fallback for fresh UI updates
  e.respondWith(
    fetch(e.request)
      .then((networkResponse) => {
        if (networkResponse && networkResponse.status === 200 && url.origin === self.location.origin) {
          const clone = networkResponse.clone();
          caches.open(CACHE_NAME).then((cache) => cache.put(e.request, clone));
        }
        return networkResponse;
      })
      .catch(() => caches.match(e.request))
  );
});
