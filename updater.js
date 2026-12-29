
"use strict";

(() => {
  // CONFIGURATION
  const CHECK_INTERVAL = 5 * 60 * 1000;
  const MESSAGE_TIMEOUT = 5000;

  // STATE
  const Updater = {
    registration: null,
    currentVersion: "Unknown",
    availableVersion: "",
    releaseTitle: "",
    releaseNotes: [],
    checking: false,
    downloading: false,
    updateAvailable: false,
    applying: false,
    error: ""
  };

  let hadController = !!navigator.serviceWorker?.controller;
  let waitingWorker = null;
  const observedWorkers = new WeakSet();

  // STATUS
  function getStatus() {
    return {
      currentVersion: Updater.currentVersion,
      availableVersion: Updater.availableVersion,
      releaseTitle: Updater.releaseTitle,
      releaseNotes: Updater.releaseNotes,
      checking: Updater.checking,
      downloading: Updater.downloading,
      updateAvailable: Updater.updateAvailable,
      applying: Updater.applying,
      error: Updater.error
    };
  }

  function emitStatus() {
    window.dispatchEvent(new CustomEvent("weightlog:update-status", {
      detail: getStatus()
    }));
  }

  function reportError(error) {
    Updater.error = String(error);
    console.error("[WeightLog Updater]", error);
    emitStatus();
  }

  // WORKER COMMUNICATION
  function requestWorker(worker, type) {
    return new Promise((resolve, reject) => {
      if (!worker) {
        reject(new Error("Worker unavailable."));
        return;
      }
      const channel = new MessageChannel();
      const timeout = setTimeout(() => {
        channel.port1.close();
        reject(new Error("Worker response timed out."));
      }, MESSAGE_TIMEOUT);
      channel.port1.onmessage = event => {
        clearTimeout(timeout);
        channel.port1.close();
        resolve(event.data);
      };
      worker.postMessage({ type }, [channel.port2]);
    });
  }

  // VERSION MANAGEMENT
  async function refreshCurrentVersion() {
    try {
      const response = await fetch("./version.json");
      if (!response.ok) throw new Error("Version metadata unavailable.");
      const data = await response.json();
      Updater.currentVersion = data.version || "Unknown";
      emitStatus();
    } catch (error) {
      reportError(error);
    }
  }

  async function inspectWaitingWorker() {
    const worker = Updater.registration?.waiting;
    if (!worker) return;
    waitingWorker = worker;
    Updater.downloading = false;
    Updater.updateAvailable = true;
    try {
      const release = await requestWorker(worker, "GET_RELEASE");
      Updater.availableVersion = release.version || "Unknown";
      Updater.releaseTitle = release.title || "Application update";
      Updater.releaseNotes = release.release_notes || [];
    } catch (error) {
      Updater.availableVersion = "Unknown";
      Updater.releaseTitle = "Application update";
      Updater.releaseNotes = [];
      reportError(error);
    }
    emitStatus();
  }

  // WORKER LIFECYCLE
  function observeWorker(worker) {
    if (!worker || observedWorkers.has(worker)) return;
    observedWorkers.add(worker);

    function stateChanged() {
      Updater.downloading = worker.state === "installing" && hadController;
      if (worker.state === "installed") {
        inspectWaitingWorker();
      }
      if (worker.state === "redundant") {
        Updater.downloading = false;
        reportError("Update installation failed.");
      }
      emitStatus();
    }

    worker.addEventListener("statechange", stateChanged);
    stateChanged();
  }

  // UPDATE CHECKING
  async function checkForUpdates() {
    if (!Updater.registration || !navigator.onLine
        || Updater.checking || Updater.applying) return false;

    Updater.checking = true;
    Updater.error = "";
    emitStatus();

    try {
      await Updater.registration.update();
      observeWorker(Updater.registration.installing);
      await inspectWaitingWorker();
      return true;
    } catch (error) {
      reportError(error);
      return false;
    } finally {
      Updater.checking = false;
      emitStatus();
    }
  }

  // UPDATE ACTIVATION
  function applyUpdate() {
    const worker = Updater.registration?.waiting;
    if (!worker || worker !== waitingWorker || Updater.applying) return false;
    Updater.applying = true;
    emitStatus();
    worker.postMessage({ type: "SKIP_WAITING" });
    return true;
  }

  // INITIALIZATION
  async function initialize() {
    if (!("serviceWorker" in navigator)) return;
    try {
      Updater.registration = await navigator.serviceWorker.ready;
      Updater.registration.addEventListener("updatefound", () => {
        observeWorker(Updater.registration.installing);
      });

      observeWorker(Updater.registration.installing);
      await refreshCurrentVersion();
      await inspectWaitingWorker();
      await checkForUpdates();

      setInterval(checkForUpdates, CHECK_INTERVAL);
      window.addEventListener("online", checkForUpdates);
      document.addEventListener("visibilitychange", () => {
        if (document.visibilityState === "visible") checkForUpdates();
      });
    } catch (error) {
      reportError(error);
    }
  }

  // CONTROLLER CHANGES
  if ("serviceWorker" in navigator) {
    navigator.serviceWorker.addEventListener("controllerchange", () => {
      if (hadController) {
        window.location.reload();
        return;
      }
      hadController = true;
    });
  }

  // GODOT BRIDGE
  window.WeightLogUpdater = {
    getStatus: () => JSON.stringify(getStatus()),
    check: checkForUpdates,
    apply: applyUpdate
  };

  // ENTRY POINT
  if (document.readyState === "complete") initialize();
  else window.addEventListener("load", initialize, { once: true });
})();
