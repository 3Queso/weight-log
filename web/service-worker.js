
"use strict";

// CONFIGURATION
const VERSION = "0.1.0";
const CACHE_PREFIX = "weightlog-app-";
const CACHE_NAME = `${CACHE_PREFIX}${VERSION}`;
const BASE = self.registration.scope;

const APP_FILES = [
  "./", "./index.html", "./index.js",
  "./index.wasm", "./index.pck",
  "./styles.css", "./loader.js", "./pwa.js",
  "./manifest.webmanifest", "./offline.html",
  "./assets/logo.svg",
  "./assets/icons/icon-192.png",
  "./assets/icons/icon-512.png",
  "./assets/icons/icon-maskable-512.png",
  "./assets/icons/apple-touch-icon.png"
];

const APP_URLS = new Set(
  APP_FILES.map(file => new URL(file, BASE).href)
);

// INSTALLATION
self.addEventListener("install", event => {
  event.waitUntil(installApplication());
});

async function installApplication() {
  const cache = await caches.open(CACHE_NAME);
  const requests = APP_FILES.map(file =>
    new Request(new URL(file, BASE), { cache: "reload" })
  );
  await cache.addAll(requests);
  console.log(`[WeightLog] Cached ${VERSION}`);
}

// ACTIVATION
self.addEventListener("activate", event => {
  event.waitUntil(activateApplication());
});

async function activateApplication() {
  const keys = await caches.keys();
  await Promise.all(
    keys.filter(key =>
      key.startsWith(CACHE_PREFIX) && key !== CACHE_NAME
    ).map(key => caches.delete(key))
  );
  await self.clients.claim();
  console.log(`[WeightLog] Active ${VERSION}`);
}

// REQUEST HANDLING
self.addEventListener("fetch", event => {
  const request = event.request;
  const url = new URL(request.url);

  if (request.method !== "GET") return;
  if (url.origin !== self.location.origin) return;
  if (!url.href.startsWith(BASE)) return;

  if (request.mode === "navigate") {
    event.respondWith(handleNavigation(request));
    return;
  }

  if (APP_URLS.has(url.href)) {
    event.respondWith(cacheFirst(request));
  }
});

// CACHE STRATEGIES
async function cacheFirst(request) {
  const cache = await caches.open(CACHE_NAME);
  const cached = await cache.match(request);
  if (cached) return cached;

  const response = await fetch(request);
  if (response.ok) await cache.put(request, response.clone());
  return response;
}

async function handleNavigation(request) {
  const cache = await caches.open(CACHE_NAME);
  const shell = await cache.match(new URL("index.html", BASE));
  if (shell) return shell;

  try {
    return await fetch(request);
  } catch {
    return await cache.match(new URL("offline.html", BASE))
      || new Response("WeightLog is unavailable offline.", {
        status: 503,
        headers: { "Content-Type": "text/plain" }
      });
  }
}
