
extends Node

## SIGNALS
signal connection_changed(online: bool)
signal offline_ready_changed(ready: bool)
signal install_available_changed(available: bool)
signal standalone_changed(standalone: bool)
signal status_changed

## CONFIGURATION
const POLL_INTERVAL: float = 1.0

## STATE
var online: bool = true
var offline_ready: bool = false
var install_available: bool = false
var standalone: bool = false
var pwa_supported: bool = false
var secure_context: bool = false
var browser: String = "Native"
var last_error: String = ""
var elapsed: float = 0.0

## INITIALIZATION
func _ready() -> void:
	set_process(is_web())
	if is_web():
		refresh_status()

func _process(delta: float) -> void:
	elapsed += delta
	if elapsed < POLL_INTERVAL:
		return
	elapsed = 0.0
	refresh_status()

## PLATFORM
func is_web() -> bool:
	return OS.has_feature("web")

func is_online() -> bool:
	return online

func is_offline_ready() -> bool:
	return offline_ready

func is_standalone() -> bool:
	return standalone

func can_install() -> bool:
	return install_available and not standalone

func get_browser() -> String:
	return browser

## BROWSER STATUS
func refresh_status() -> void:
	if not is_web():
		return
	var raw: Variant = JavaScriptBridge.eval(
		"window.WeightLogPWA ? window.WeightLogPWA.getStatus() : null"
	)
	if not raw is String:
		return
	var data: Variant = JSON.parse_string(raw)
	if data is Dictionary:
		apply_status(data)

func apply_status(data: Dictionary) -> void:
	var previous := get_status()
	var next_online: bool = data.get("online", true)
	var next_ready: bool = data.get("offlineReady", false)
	var next_install: bool = data.get("canInstall", false)
	var next_standalone: bool = data.get("installed", false)
	browser = data.get("browser", "Unknown")
	pwa_supported = data.get("supported", false)
	secure_context = data.get("secureContext", false)
	last_error = "" if data.get("error") == null else str(data.get("error"))
	if online != next_online:
		online = next_online
		connection_changed.emit(online)
	if offline_ready != next_ready:
		offline_ready = next_ready
		offline_ready_changed.emit(offline_ready)
	if install_available != next_install:
		install_available = next_install
		install_available_changed.emit(install_available)
	if standalone != next_standalone:
		standalone = next_standalone
		standalone_changed.emit(standalone)
	if previous != get_status():
		status_changed.emit()

## INSTALLATION
func request_install() -> void:
	if is_web() and can_install():
		JavaScriptBridge.eval("window.WeightLogPWA.install()")

func get_install_instructions() -> String:
	match browser:
		"Firefox":
			return "1. Locate Add tab to taskbar in Firefox.\n2. Select the installation option.\n3. Launch WeightLog from your taskbar.\n\nRequires a supported Windows version of Firefox."
		"Safari":
			return "On iPad or iPhone:\n1. Open the Share menu.\n2. Select Add to Home Screen.\n3. Confirm the installation."
		"Chrome", "Edge":
			return "1. Open your browser menu.\n2. Locate the application installation option.\n3. Confirm the installation."
		_:
			return "Check your browser menu for web application installation options."

## APPLICATION ACTIONS
func reload_application() -> void:
	if is_web():
		JavaScriptBridge.eval("window.location.reload()")

## DIAGNOSTICS
func get_status() -> Dictionary:
	return {
		"web": is_web(),
		"browser": browser,
		"online": online,
		"offline_ready": offline_ready,
		"install_available": install_available,
		"standalone": standalone,
		"pwa_supported": pwa_supported,
		"secure_context": secure_context,
		"error": last_error
	}
