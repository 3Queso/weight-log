"use strict";

(() => {
  // STATE
  const PWA = {
    registration: null,
    installPrompt: null,
    offlineReady: false,
    error: null
  };

  // ENVIRONMENT
  function getBrowser() {
    const ua = navigator.userAgent;
    if (/Firefox|FxiOS/i.test(ua)) return "Firefox";
    if (/Edg/i.test(ua)) return "Edge";
    if (/Chrome|CriOS/i.test(ua)) return "Chrome";
    if (/Safari/i.test(ua)) return "Safari";
    return "Unknown";
  }

  function isStandalone() {
    return window.matchMedia("(display-mode: standalone)").matches
      || navigator.standalone === true;
  }

  function emitPWAEvent(name, detail = {}) {
    window.dispatchEvent(new CustomEvent(`weightlog:${name}`, { detail }));
  }

  function getPWAStatus() {
    return {
      browser: getBrowser(),
      online: navigator.onLine,
      installed: isStandalone(),
      offlineReady: PWA.offlineReady,
      canInstall: PWA.installPrompt !== null,
      supported: "serviceWorker" in navigator,
      secureContext: window.isSecureContext,
      error: PWA.error
    };
  }

  // SERVICE WORKER
  async function registerServiceWorker() {
    if (!window.isSecureContext || !("serviceWorker" in navigator)) {
      reportError("Service workers unavailable in this context.");
      return;
    }

    try {
      PWA.registration = await navigator.serviceWorker.register(
        "./service-worker.js", { scope: "./" }
      );

      console.log("[WeightLog] Service worker registered.");

      const worker = PWA.registration.installing
        || PWA.registration.waiting;

      if (worker) {
        worker.addEventListener("statechange", () => {
          console.log("[WeightLog] Worker state:", worker.state);
          if (worker.state === "redundant" && !PWA.registration.active) {
            reportError("Service worker installation failed.");
          }
        });
      }

      await navigator.serviceWorker.ready;
      PWA.offlineReady = true;
      PWA.error = null;

      emitPWAEvent("offline-ready", getPWAStatus());
      console.log("[WeightLog] Offline cache ready.");
    } catch (error) {
      reportError(error);
    }
  }

  // ERROR HANDLING
  function reportError(error) {
    PWA.error = String(error);
    console.error("[WeightLog]", error);
    emitPWAEvent("pwa-error", { message: PWA.error });
  }

  // INSTALLATION
  window.addEventListener("beforeinstallprompt", event => {
    event.preventDefault();
    PWA.installPrompt = event;
    emitPWAEvent("install-available", getPWAStatus());
  });

  async function installApplication() {
    if (!PWA.installPrompt) {
      console.info("[WeightLog]", getInstallInstructions());
      return false;
    }

    try {
      const prompt = PWA.installPrompt;
      PWA.installPrompt = null;
      await prompt.prompt();
      const result = await prompt.userChoice;
      return result.outcome === "accepted";
    } catch (error) {
      reportError(error);
      return false;
    }
  }

  function getInstallInstructions() {
    switch (getBrowser()) {
      case "Firefox":
        return "On supported Windows versions of Firefox, use Add tab to taskbar.";
      case "Safari":
        return "Use the Share menu and select Add to Home Screen on iPad or iPhone.";
      case "Chrome":
      case "Edge":
        return "Use the browser menu to install WeightLog.";
      default:
        return "Check your browser's web app installation options.";
    }
  }

  window.addEventListener("appinstalled", () => {
    PWA.installPrompt = null;
    emitPWAEvent("installed", getPWAStatus());
  });

  // CONNECTION EVENTS
  function connectionChanged() {
    emitPWAEvent("connection-changed", getPWAStatus());
  }

  window.addEventListener("online", connectionChanged);
  window.addEventListener("offline", connectionChanged);

  // GODOT BRIDGE
  window.WeightLogPWA = {
    getStatus: () => JSON.stringify(getPWAStatus()),
    install: installApplication,
    isStandalone: isStandalone,
    getBrowser: getBrowser,
    getInstallInstructions: getInstallInstructions
  };

  // ENTRY POINT
  console.log("[WeightLog] PWA controller initialized.");

  if (document.readyState === "complete") {
    registerServiceWorker();
  } else {
    window.addEventListener("load", registerServiceWorker, { once: true });
  }
})();