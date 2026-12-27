
"use strict";

// CONFIGURATION
const config = window.WEIGHTLOG_CONFIG;

// NODE REFERENCES
const canvas = document.getElementById("canvas");
const loadingScreen = document.getElementById("loading-screen");
const progressBar = document.getElementById("progress-bar");
const progressText = document.getElementById("progress-text");
const statusText = document.getElementById("status-text");
const errorScreen = document.getElementById("error-screen");
const errorMessage = document.getElementById("error-message");
const retryButton = document.getElementById("retry-button");

// LOADING STATE
let displayedProgress = 0;

function updateProgress(current, total) {
  if (total <= 0) {
    progressBar.removeAttribute("value");
    progressText.textContent = "...";
    statusText.textContent = "Downloading application...";
    return;
  }

  const percent = Math.min(99, Math.round(current / total * 100));
  displayedProgress = Math.max(displayedProgress, percent);

  progressBar.value = displayedProgress;
  progressText.textContent = `${displayedProgress}%`;
  statusText.textContent = displayedProgress < 85
    ? "Downloading application..."
    : "Preparing your workspace...";
}

function finishLoading() {
  progressBar.value = 100;
  progressText.textContent = "100%";
  statusText.textContent = "Ready";

  loadingScreen.classList.add("finished");

  setTimeout(() => {
    loadingScreen.hidden = true;
    canvas.focus();
  }, 250);
}

function showError(error) {
  console.error("[WeightLog]", error);
  loadingScreen.hidden = true;
  errorScreen.hidden = false;
  errorMessage.textContent = error instanceof Error
    ? error.message
    : String(error);
}

// BROWSER CONFIGURATION
function updateBrowserTheme() {
  const dark = window.matchMedia("(prefers-color-scheme: dark)").matches;
  const meta = document.querySelector('meta[name="theme-color"]');

  if (meta) {
    meta.content = dark ? "#151416" : "#F7F3EA";
  }
}

function setupBrowser() {
  updateBrowserTheme();

  window.matchMedia("(prefers-color-scheme: dark)")
    .addEventListener("change", updateBrowserTheme);

  retryButton.addEventListener("click", () => location.reload());

  canvas.addEventListener("contextmenu", event => event.preventDefault());
}

// ENGINE INITIALIZATION
async function startApplication() {
  try {
    if (typeof Engine === "undefined") {
      throw new Error("The application engine could not be loaded.");
    }

    const missing = Engine.getMissingFeatures({
      threads: config.experimentalVK === true
        ? false
        : config.godotThreadSupport === true
    });

    if (missing.length > 0) {
      throw new Error(`Unsupported browser features: ${missing.join(", ")}`);
    }

    const engine = new Engine(config);

    await engine.startGame({
      canvas: canvas,
      onProgress: updateProgress
    });

    finishLoading();
  } catch (error) {
    showError(error);
  }
}

// ENTRY POINT
setupBrowser();
startApplication();
