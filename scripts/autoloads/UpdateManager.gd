
extends Node

## SIGNALS
signal status_changed
signal update_available(version: String)
signal update_started

## CONFIGURATION
const POLL_INTERVAL: float = 1.0

## STATE
var current_version: String = ""
var available_version: String = ""
var release_title: String = ""
var release_notes: Array[String] = []
var checking: bool = false
var downloading: bool = false
var update_ready: bool = false
var applying: bool = false
var last_error: String = ""
var elapsed: float = 0.0
var deferred_version: String = ""

## INITIALIZATION
func _ready() -> void:
	current_version = ProjectSettings.get_setting("application/config/version", "0.0.0")
	set_process(OS.has_feature("web"))
	if OS.has_feature("web"):
		refresh_status()

func _process(delta: float) -> void:
	elapsed += delta
	if elapsed < POLL_INTERVAL:
		return
	elapsed = 0.0
	refresh_status()

## BROWSER STATUS
func refresh_status() -> void:
	if not OS.has_feature("web"):
		return
	var raw: Variant = JavaScriptBridge.eval(
		"window.WeightLogUpdater ? window.WeightLogUpdater.getStatus() : null"
	)
	if not raw is String:
		return
	var data: Variant = JSON.parse_string(raw)
	if data is Dictionary:
		apply_status(data)

func apply_status(data: Dictionary) -> void:
	var previous := get_status()
	var previous_ready := update_ready
	var previous_version := available_version
	var version: String = data.get("currentVersion", "")
	if not version.is_empty() and version != "Unknown":
		current_version = version
	available_version = data.get("availableVersion", "")
	release_title = data.get("releaseTitle", "")
	release_notes.clear()
	for note in data.get("releaseNotes", []):
		release_notes.append(str(note))
	checking = data.get("checking", false)
	downloading = data.get("downloading", false)
	update_ready = data.get("updateAvailable", false)
	applying = data.get("applying", false)
	last_error = data.get("error", "")
	if previous != get_status():
		status_changed.emit()
	if update_ready and not available_version.is_empty():
		if not previous_ready or previous_version != available_version:
			if deferred_version != available_version:
				update_available.emit(available_version)

## UPDATE ACTIONS
func check_for_updates() -> void:
	if OS.has_feature("web"):
		JavaScriptBridge.eval("window.WeightLogUpdater?.check()")

func apply_update() -> void:
	if not OS.has_feature("web") or not update_ready or applying:
		return
	var accepted: Variant = JavaScriptBridge.eval(
		"window.WeightLogUpdater?.apply() ?? false"
	)
	if accepted == true:
		applying = true
		update_started.emit()
		status_changed.emit()

func defer_update() -> void:
	deferred_version = available_version

func has_update() -> bool:
	return update_ready

func should_notify() -> bool:
	return update_ready and not available_version.is_empty() and deferred_version != available_version

## DIAGNOSTICS
func get_status() -> Dictionary:
	return {
		"current_version": current_version,
		"available_version": available_version,
		"release_title": release_title,
		"release_notes": release_notes.duplicate(),
		"checking": checking,
		"downloading": downloading,
		"update_ready": update_ready,
		"applying": applying,
		"error": last_error
	}
