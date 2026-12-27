
@tool
extends EditorScript

## CONFIGURATION
const SOURCE_PATH: String = "res://web/"
const BUILD_PATH: String = "res://builds/web/"
const FILES: Array[String] = ["styles.css", "loader.js", "assets/logo.svg"]

var copied_count: int = 0
var failed_count: int = 0

## ENTRY POINT
func _run() -> void:
	copied_count = 0
	failed_count = 0
	print("\nWEIGHTLOG | WEB BUILD PREPARATION")

	if not FileAccess.file_exists(BUILD_PATH + "index.html"):
		push_error("Export the Web project before preparing the build.")
		return

	for file_name in FILES:
		copy_file(file_name)

	print("Copied: %d | Failed: %d" % [copied_count, failed_count])

## FILE MANAGEMENT
func copy_file(file_name: String) -> void:
	var source := ProjectSettings.globalize_path(SOURCE_PATH + file_name)
	var destination := ProjectSettings.globalize_path(BUILD_PATH + file_name)
	var error := DirAccess.make_dir_recursive_absolute(destination.get_base_dir())

	if error != OK:
		failed_count += 1
		push_error("Could not create directory: " + destination.get_base_dir())
		return

	error = DirAccess.copy_absolute(source, destination)

	if error != OK:
		failed_count += 1
		push_error("Could not copy: " + file_name)
		return

	copied_count += 1
	print("[OK] ", file_name)
