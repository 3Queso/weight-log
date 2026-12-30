
@tool
extends EditorScript

## CONFIGURATION
const SOURCE_PATH: String = "res://web/"
const BUILD_PATH: String = "res://builds/web/"
const FILES: Array[String] = [
	"styles.css", "loader.js", "pwa.js", "updater.js",
	"manifest.webmanifest", "offline.html", "assets/logo.svg",
	"assets/icons/icon-192.png", "assets/icons/icon-512.png",
	"assets/icons/icon-maskable-512.png",
	"assets/icons/apple-touch-icon.png"
]

var copied_count: int = 0
var failed_count: int = 0

## ENTRY POINT
func _run() -> void:
	copied_count = 0
	failed_count = 0
	print("\nWEIGHTLOG | WEB BUILD PREPARATION")
	if not FileAccess.file_exists(BUILD_PATH + "index.html"):
		push_error("Export the Web project first.")
		return
	var version: String = ProjectSettings.get_setting("application/config/version", "")
	if version.is_empty() or not version.is_valid_filename():
		push_error("Invalid project version.")
		return
	for file_name in FILES:
		copy_file(file_name)
	generate_service_worker(version)
	generate_version_file(version)
	update_html_version(version)
	print("Version: %s | Copied: %d | Failed: %d" % [version, copied_count, failed_count])

## FILE MANAGEMENT
func copy_file(file_name: String) -> void:
	var source := ProjectSettings.globalize_path(SOURCE_PATH + file_name)
	var destination := ProjectSettings.globalize_path(BUILD_PATH + file_name)
	var error := DirAccess.make_dir_recursive_absolute(destination.get_base_dir())
	if error == OK:
		error = DirAccess.copy_absolute(source, destination)
	if error != OK:
		fail("Failed: " + file_name)
		return
	copied_count += 1
	print("[OK] ", file_name)

func write_text(path: String, content: String) -> bool:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		fail("Could not write: " + path)
		return false
	file.store_string(content)
	file.close()
	return true

func fail(message: String) -> void:
	failed_count += 1
	push_error(message)

## VERSION GENERATION
func generate_service_worker(version: String) -> void:
	var source := SOURCE_PATH + "service-worker.js"
	if not FileAccess.file_exists(source):
		fail("Service worker template missing.")
		return
	var content := FileAccess.get_file_as_string(source)
	if not content.contains("__APP_VERSION__"):
		fail("Service worker version placeholder missing.")
		return
	content = content.replace("__APP_VERSION__", version)
	if write_text(BUILD_PATH + "service-worker.js", content):
		print("[OK] service-worker.js | Version: ", version)

func generate_version_file(version: String) -> void:
	var source := SOURCE_PATH + "version.json"
	if not FileAccess.file_exists(source):
		fail("Release metadata missing.")
		return
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(source))
	if not data is Dictionary:
		fail("Invalid version.json.")
		return
	data["version"] = version
	if write_text(BUILD_PATH + "version.json", JSON.stringify(data, "\t")):
		print("[OK] version.json | Version: ", version)

func update_html_version(version: String) -> void:
	var path := BUILD_PATH + "index.html"
	var content := FileAccess.get_file_as_string(path)
	content = content.replace("__APP_VERSION__", version)
	if write_text(path, content):
		print("[OK] index.html | Version: ", version)
