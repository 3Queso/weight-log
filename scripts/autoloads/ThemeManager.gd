
extends Node

## SIGNALS
signal theme_changed(new_theme: Theme, dark_mode: bool)

## CONFIGURATION
const Palette = preload("res://scripts/core/ThemePalette.gd")
const LIGHT_THEME: Theme = preload("res://themes/GoldenCream.tres")
const DARK_THEME: Theme = preload("res://themes/MidnightGold.tres")
const ILLUSTRATION_PATH: String = "res://assets/illustrations/"
const SETTINGS_PATH: String = "user://theme_settings.json"

## STATE
var dark_mode: bool = false
var current_theme: Theme = LIGHT_THEME

## INITIALIZATION
func _ready() -> void:
	load_settings()
	current_theme = DARK_THEME if dark_mode else LIGHT_THEME
	get_tree().node_added.connect(_on_node_added)

## THEME MANAGEMENT
func set_dark_mode(enabled: bool) -> void:
	if dark_mode == enabled:
		return

	dark_mode = enabled
	current_theme = DARK_THEME if dark_mode else LIGHT_THEME
	apply_to_scene()
	save_settings()
	theme_changed.emit(current_theme, dark_mode)

func toggle_theme() -> void:
	set_dark_mode(not dark_mode)

func get_current_theme() -> Theme:
	return current_theme

func is_dark_mode() -> bool:
	return dark_mode

func get_theme_name() -> String:
	return "Midnight Gold" if dark_mode else "Golden Cream"

## THEME APPLICATION
func apply_theme(control: Control) -> void:
	if is_instance_valid(control):
		control.theme = current_theme

func apply_to_scene() -> void:
	var scene := get_tree().current_scene
	if scene is Control:
		apply_theme(scene)

func _on_node_added(node: Node) -> void:
	if node is Control and node.get_parent() == get_tree().root:
		apply_theme(node)

## DESIGN TOKENS
func get_palette() -> Dictionary:
	return Palette.get_palette(dark_mode)

func get_color(key: String) -> Color:
	return Palette.get_color(key, dark_mode)

## ASSETS
func get_illustration(file_name: String) -> Texture2D:
	var folder := "dark/" if dark_mode else "light/"
	var file_path := ILLUSTRATION_PATH + folder + file_name + ".svg"
	return load(file_path) as Texture2D

func get_icon(file_name: String) -> Texture2D:
	return load("res://assets/icons/" + file_name + ".svg") as Texture2D

## SETTINGS
func save_settings() -> void:
	var file := FileAccess.open(SETTINGS_PATH, FileAccess.WRITE)
	if file == null:
		push_warning("Could not save theme settings.")
		return

	var data: Dictionary = {"dark_mode": dark_mode}
	file.store_string(JSON.stringify(data, "\t"))
	file.close()

func load_settings() -> void:
	if not FileAccess.file_exists(SETTINGS_PATH):
		return

	var file := FileAccess.open(SETTINGS_PATH, FileAccess.READ)
	if file == null:
		return

	var data: Variant = JSON.parse_string(file.get_as_text())
	file.close()

	if data is Dictionary:
		var saved_mode: Variant = data.get("dark_mode", false)
		if saved_mode is bool:
			dark_mode = saved_mode
