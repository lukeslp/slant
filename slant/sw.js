/* Offline worker for Slant. Written by tools/home-screen.py from runtime.json; do not edit.
   It precaches the runtime files below. VERSION is a hash of those files, so a release that
   changes any of them installs a new cache and drops the old. The page comes from the network
   first, so a release reaches a returning player on that visit, not the one after: the cache
   answers it offline or when the network takes longer than PAGE_WAIT. A file asked for with a
   version stamp (?v=) comes from the cache only while the cached copy's hash starts with that
   stamp; a newer page's newer files come from the network until the new cache is in. */
'use strict';
const VERSION = 'ef454486ece1';
const FILES = [
  "engine.js",
  "favicon.svg",
  "fonts/IBMPlexMono-500.woff2",
  "fonts/IBMPlexSans-400.woff2",
  "fonts/OFL.txt",
  "index.html",
  "levels.js",
  "og.png",
  "privacy.html",
  "paint-input.js",
  "regions.js",
  "score-clock.js",
  "scores.js",
  "slant.css",
  "slant.js",
  "controls.css",
  "controls.js",
  "access.js",
  "bridge-client.js",
  "manifest.webmanifest",
  "pwa.js",
  "icons/icon-180.png",
  "icons/icon-192.png",
  "icons/icon-512.png",
  "icons/maskable-512.png"
];
const PREFIX = 'home-screen ' + self.registration.scope + ' ';
const CACHE = PREFIX + VERSION;
const BASE = new URL(self.registration.scope).pathname;
const PAGE_WAIT = 3000;

async function store(cache, name) {
  const response = await fetch(new Request(name, { cache: 'reload' }));
  if (!response.ok) throw new Error(name + ' ' + response.status);
  // A redirected response cannot answer a navigation, so keep a clean copy.
  const body = response.redirected ? new Response(await response.blob(), { status: response.status, statusText: response.statusText, headers: response.headers }) : response;
  await cache.put(name, body);
}

self.addEventListener('install', event => {
  event.waitUntil(caches.open(CACHE).then(cache => Promise.all(FILES.map(name => store(cache, name)))).then(() => self.skipWaiting()));
});

self.addEventListener('activate', event => {
  event.waitUntil(caches.keys()
    .then(keys => Promise.all(keys.filter(key => key.startsWith(PREFIX) && key !== CACHE).map(key => caches.delete(key))))
    .then(() => self.clients.claim()));
});

self.addEventListener('fetch', event => {
  const request = event.request;
  if (request.method !== 'GET') return;
  const url = new URL(request.url);
  if (url.origin !== self.location.origin || !url.pathname.startsWith(BASE)) return;
  let name;
  try { name = decodeURIComponent(url.pathname.slice(BASE.length)); } catch (e) { return; }
  if (name === '' || name.endsWith('/')) name += 'index.html';
  if (!FILES.includes(name)) return;
  const cached = () => caches.open(CACHE).then(cache => cache.match(name));
  if (name === 'index.html') { event.respondWith(page(request, cached)); return; }
  const wanted = url.searchParams.get('v');
  event.respondWith(cached().then(async hit => {
    if (hit && (!wanted || await stamped(name, hit, wanted))) return hit;
    try { return await fetch(request); } catch (e) { return hit || Response.error(); }
  }));
});

// The page: the network's copy, or the cached one offline or after PAGE_WAIT.
function page(request, cached) {
  return new Promise(resolve => {
    let done = false;
    const answer = response => { if (response && !done) { done = true; resolve(response); } };
    fetch(request).then(response => response.ok ? answer(response) : cached().then(hit => answer(hit || response)),
      () => cached().then(hit => answer(hit || Response.error())));
    setTimeout(() => cached().then(answer), PAGE_WAIT);
  });
}

// Whether the cached copy is the one a stamp names: stamps are the start of a SHA-1 or SHA-256 hex digest.
const digests = new Map();
async function stamped(name, hit, wanted) {
  if (!digests.has(name)) {
    const data = await hit.clone().arrayBuffer();
    const hex = async algo => [...new Uint8Array(await crypto.subtle.digest(algo, data))].map(b => b.toString(16).padStart(2, '0')).join('');
    digests.set(name, await Promise.all([hex('SHA-1'), hex('SHA-256')]));
  }
  return wanted.length >= 6 && digests.get(name).some(d => d.startsWith(wanted.toLowerCase()));
}
