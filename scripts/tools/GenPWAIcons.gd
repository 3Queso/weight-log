@tool
extends EditorScript

## CONFIGURATION
const Palette = preload("res://scripts/core/ThemePalette.gd")
const OUTPUT_PATH: String = "res://web/assets/icons/"
const ICONS: Array = [
	["icon-192.png", 192, false],
	["icon-512.png", 512, false],
	["icon-maskable-512.png", 512, true],
	["apple-touch-icon.png", 180, true]
]

var saved_count: int = 0
var failed_count: int = 0

## ENTRY POINT
func _run() -> void:
	saved_count = 0
	failed_count = 0
	print("\nWEIGHTLOG | PWA ICON GENERATOR")
	var error := DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUTPUT_PATH))
	if error != OK:
		push_error("Could not create icon directory.")
		return
	for item in ICONS:
		generate_icon(item[0], item[1], item[2])
	get_editor_interface().get_resource_filesystem().scan()
	print("Saved: %d | Failed: %d" % [saved_count, failed_count])

## ICON GENERATION
func generate_icon(file_name: String, size: int, maskable: bool) -> void:
	var image := Image.new()
	var error := image.load_svg_from_string(build_svg(size, maskable))
	if error == OK:
		error = image.save_png(OUTPUT_PATH + file_name)
	if error != OK:
		failed_count += 1
		push_error("Failed: " + file_name)
		return
	saved_count += 1
	print("[OK] %s (%dx%d)" % [file_name, size, size])

## SVG BUILDER
func build_svg(size: int, maskable: bool) -> String:
	var gold := Palette.get_color("gold").to_html(false)
	var ink := Palette.get_color("text").to_html(false)
	var radius := 0 if maskable else 30
	var transform := "translate(16 16) scale(0.75)" if maskable else ""
	return """
	<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 0 128 128">
		<rect width="128" height="128" rx="%d" fill="#%s"/>
		<g transform="%s" fill="none" stroke="#%s" stroke-width="5" stroke-linecap="round" stroke-linejoin="round">
			<rect x="28" y="28" width="72" height="72" rx="20"/>
			<path d="M42 56 A22 22 0 0 1 86 56"/>
			<path d="M64 56 L78 42"/>
			<path d="M46 80 L58 90 L82 68"/>
		</g>
	</svg>
	""" % [size, size, radius, gold, transform, ink]
