@tool
extends EditorScript

## CONFIGURATION
const ICON_PATH: String = "res://assets/icons/"
const ICON_SIZE: int = 24
const STROKE_WIDTH: float = 1.75
const STROKE_COLOR: String = "#FFFFFF"

var saved_count: int = 0
var failed_count: int = 0

## ENTRY POINT
func _run() -> void:
	saved_count = 0
	failed_count = 0

	var error := DirAccess.make_dir_recursive_absolute(
		ProjectSettings.globalize_path(ICON_PATH)
	)

	if error != OK:
		push_error("Could not create icon directory.")
		return

	print("")
	print("========================================")
	print(" WEIGHTLOG | SVG ICON GENERATOR")
	print("========================================")

	generate_navigation()
	generate_controls()
	generate_profile()
	generate_nutrition()
	generate_system()
	generate_data()

	get_editor_interface().get_resource_filesystem().scan()

	print("----------------------------------------")
	print("Saved:  ", saved_count)
	print("Failed: ", failed_count)
	print("Total:  ", saved_count + failed_count)
	print("========================================")

## SVG UTILITIES
func path(d: String) -> String:
	return '<path d="%s"/>' % d

func circle(cx: float, cy: float, r: float) -> String:
	return '<circle cx="%s" cy="%s" r="%s"/>' % [
		cx, cy, r
	]

func rect(
	x: float,
	y: float,
	w: float,
	h: float,
	radius: float = 0.0) -> String:
	return (
		'<rect x="%s" y="%s" width="%s" '
		+ 'height="%s" rx="%s"/>'
	) % [x, y, w, h, radius]

func save_icon(icon_name: String, content: String) -> void:
	var svg := (
		'<svg xmlns="http://www.w3.org/2000/svg" '
		+ 'width="%s" height="%s" '
		+ 'viewBox="0 0 24 24" '
		+ 'fill="none" '
		+ 'stroke="%s" '
		+ 'stroke-width="%s" '
		+ 'stroke-linecap="round" '
		+ 'stroke-linejoin="round">\n'
		+ '%s\n'
		+ '</svg>'
	) % [
		ICON_SIZE,
		ICON_SIZE,
		STROKE_COLOR,
		STROKE_WIDTH,
		content
	]

	var file_path := ICON_PATH + icon_name + ".svg"
	var file := FileAccess.open(
		file_path,
		FileAccess.WRITE
	)

	if file == null:
		failed_count += 1
		push_error("Failed to save: " + file_path)
		return

	file.store_string(svg)
	file.close()

	saved_count += 1
	print("[OK] ", icon_name, ".svg")

## NAVIGATION ICONS — 8
func generate_navigation() -> void:
	save_icon(
		"dashboard",
		rect(3, 3, 7, 7, 1.5)
		+ rect(14, 3, 7, 7, 1.5)
		+ rect(3, 14, 7, 7, 1.5)
		+ rect(14, 14, 7, 7, 1.5)
	)
	save_icon(
		"diary",
		path("M12 5 C8 2 4 3 3 4 V19 "
			+ "C6 18 9 18 12 21 "
			+ "C15 18 18 18 21 19 V4 "
			+ "C18 3 15 3 12 5 Z M12 5 V21")
	)
	save_icon(
		"foods",
		path("M4 3 V9 Q4 12 7 12 "
			+ "Q10 12 10 9 V3 "
			+ "M7 3 V21 "
			+ "M18 3 Q14 7 14 13 "
			+ "H18 M18 3 V21")
	)
	save_icon(
		"weight",
		rect(3, 3, 18, 18, 4)
		+ path("M7 10 A5 5 0 0 1 17 10")
		+ path("M12 10 L15 7")
	)
	save_icon(
		"energy",
		path("M13 2 L4 14 H11 L10 22 "
			+ "L20 10 H13 Z")
	)
	save_icon(
		"progress",
		path("M3 3 V21 H21 "
			+ "M6 16 L10 11 L14 14 L21 6")
	)
	save_icon(
		"settings",
		path("M10 3 H14 L15 6 L18 5 "
			+ "L20 8 L18 11 L21 13 "
			+ "L20 16 L17 16 L16 20 "
			+ "H12 L10 18 L7 20 L4 17 "
			+ "L6 14 L3 12 L4 8 "
			+ "L7 8 L8 5 Z")
		+ circle(12, 12, 3)
	)
	save_icon(
		"home",
		path("M3 10 L12 3 L21 10 "
			+ "M5 9 V21 H19 V9 "
			+ "M10 21 V14 H14 V21")
	)

## CONTROL ICONS — 16
func generate_controls() -> void:
	save_icon("plus", path("M12 5 V19 M5 12 H19"))
	save_icon("minus", path("M5 12 H19"))
	save_icon("close", path("M6 6 L18 18 M18 6 L6 18"))
	save_icon("check", path("M5 12 L10 17 L19 7"))
	save_icon("chevron_left", path("M15 5 L8 12 L15 19"))
	save_icon("chevron_right", path("M9 5 L16 12 L9 19"))
	save_icon("chevron_up", path("M5 15 L12 8 L19 15"))
	save_icon("chevron_down", path("M5 9 L12 16 L19 9"))
	save_icon(
		"arrow_left",
		path("M19 12 H5 M12 5 L5 12 L12 19")
	)
	save_icon(
		"arrow_right",
		path("M5 12 H19 M12 5 L19 12 L12 19")
	)
	save_icon(
		"search",
		circle(10.5, 10.5, 6.5)
		+ path("M16 16 L21 21")
	)
	save_icon(
		"edit",
		path("M4 16 L16 4 L20 8 L8 20 "
			+ "L3 21 Z M13 7 L17 11")
	)
	save_icon(
		"delete",
		path("M3 6 H21 M9 6 V3 H15 V6 "
			+ "M5 6 L6 21 H18 L19 6 "
			+ "M10 10 V17 M14 10 V17")
	)
	save_icon(
		"menu",
		path("M4 6 H20 M4 12 H20 M4 18 H20")
	)
	save_icon(
		"more",
		circle(5, 12, 1)
		+ circle(12, 12, 1)
		+ circle(19, 12, 1)
	)
	save_icon(
		"filter",
		path("M3 5 H21 L14 13 V20 "
			+ "L10 18 V13 Z")
	)

## PROFILE AND GOAL ICONS — 8
func generate_profile() -> void:
	save_icon(
		"user",
		circle(12, 7, 4)
		+ path("M4 21 V18 Q4 13 12 13 "
			+ "Q20 13 20 18 V21")
	)
	save_icon(
		"users",
		circle(9, 7, 3.5)
		+ path("M2 21 V18 Q2 13 9 13 "
			+ "Q16 13 16 18 V21 "
			+ "M16 4 Q22 4 21 10 "
			+ "M18 14 Q22 15 22 21")
	)
	save_icon(
		"lose",
		path("M3 6 L10 13 L14 9 L21 17 "
			+ "M15 17 H21 V11")
	)
	save_icon(
		"gain",
		path("M3 18 L10 11 L14 15 L21 7 "
			+ "M15 7 H21 V13")
	)
	save_icon(
		"maintain",
		path("M5 9 H19 M5 15 H19")
	)
	save_icon(
		"target",
		circle(12, 12, 9)
		+ circle(12, 12, 5)
		+ circle(12, 12, 1)
	)
	save_icon(
		"activity",
		path("M2 12 H6 L9 4 L14 20 "
			+ "L17 12 H22")
	)
	save_icon(
		"ruler",
		path("M3 16 L16 3 L21 8 L8 21 Z "
			+ "M7 12 L10 15 "
			+ "M11 8 L14 11 "
			+ "M15 4 L18 7")
	)

## NUTRITION ICONS — 12
func generate_nutrition() -> void:
	save_icon(
		"breakfast",
		path("M3 18 H21 M5 14 H19 "
			+ "M7 14 A5 5 0 0 1 17 14 "
			+ "M12 2 V5 M3 7 L5 9 "
			+ "M21 7 L19 9")
	)
	save_icon(
		"lunch",
		circle(12, 12, 5)
		+ path("M12 2 V4 M12 20 V22 "
			+ "M2 12 H4 M20 12 H22 "
			+ "M5 5 L7 7 M17 17 L19 19 "
			+ "M5 19 L7 17 M17 7 L19 5")
	)
	save_icon(
		"dinner",
		path("M19 15 A8 8 0 1 1 9 3 "
			+ "A9 9 0 0 0 19 15 Z "
			+ "M18 3 V9 M15 6 H21")
	)
	save_icon(
		"snacks",
		path("M12 7 C6 2 2 8 4 15 "
			+ "C6 22 10 22 12 20 "
			+ "C14 22 18 22 20 15 "
			+ "C22 8 18 2 12 7 Z "
			+ "M12 7 Q11 2 16 2")
	)
	save_icon(
		"protein",
		path("M7 15 L3 19 Q2 22 5 21 "
			+ "L9 17 "
			+ "C16 22 23 13 19 6 "
			+ "C15 -1 5 5 7 15 Z")
		+ path("M12 7 Q16 5 17 10")
	)
	save_icon(
		"carbs",
		path("M12 22 V3 "
			+ "M12 8 Q5 8 5 3 Q12 3 12 8 "
			+ "M12 13 Q4 13 4 8 Q12 8 12 13 "
			+ "M12 18 Q4 18 4 13 Q12 13 12 18 "
			+ "M12 8 Q19 8 19 3 Q12 3 12 8 "
			+ "M12 13 Q20 13 20 8 Q12 8 12 13 "
			+ "M12 18 Q20 18 20 13 Q12 13 12 18")
	)
	save_icon(
		"fat",
		path("M12 2 C9 7 5 11 5 15 "
			+ "A7 7 0 0 0 19 15 "
			+ "C19 11 15 7 12 2 Z")
	)
	save_icon(
		"fiber",
		path("M4 20 Q4 5 20 3 "
			+ "Q22 20 4 20 Z "
			+ "M4 20 L15 9")
	)
	save_icon(
		"calories",
		path("M12 2 Q15 8 18 10 "
			+ "Q22 15 18 20 "
			+ "Q12 24 6 19 "
			+ "Q2 13 8 7 "
			+ "Q8 12 11 11 "
			+ "Q14 8 12 2 Z")
	)
	save_icon(
		"water",
		path("M5 3 H19 L17 21 H7 Z "
			+ "M6 10 Q9 8 12 10 "
			+ "Q15 12 18 10")
	)
	save_icon(
		"barcode",
		path("M3 8 V3 H8 M16 3 H21 V8 "
			+ "M3 16 V21 H8 M16 21 H21 V16 "
			+ "M6 7 V17 M9 7 V17 "
			+ "M12 7 V17 M16 7 V17 "
			+ "M18 7 V17")
	)
	save_icon(
		"nutrition",
		rect(5, 4, 14, 17, 2)
		+ rect(9, 2, 6, 4, 1)
		+ path("M8 10 H16 M8 14 H16 M8 18 H13")
	)

## SYSTEM ICONS — 16
func generate_system() -> void:
	save_icon(
		"light_mode",
		circle(12, 12, 5)
		+ path("M12 2 V4 M12 20 V22 "
			+ "M2 12 H4 M20 12 H22 "
			+ "M5 5 L7 7 M17 17 L19 19 "
			+ "M5 19 L7 17 M17 7 L19 5")
	)
	save_icon(
		"dark_mode",
		path("M20 15 A9 9 0 1 1 9 3 "
			+ "A10 10 0 0 0 20 15 Z")
	)
	save_icon(
		"download",
		path("M12 3 V16 M7 11 L12 16 L17 11 "
			+ "M4 16 V21 H20 V16")
	)
	save_icon(
		"upload",
		path("M12 16 V3 M7 8 L12 3 L17 8 "
			+ "M4 16 V21 H20 V16")
	)
	save_icon(
		"refresh",
		path("M20 9 A8 8 0 0 0 5 7 "
			+ "M20 3 V9 H14 "
			+ "M4 15 A8 8 0 0 0 19 17 "
			+ "M4 21 V15 H10")
	)
	save_icon(
		"offline",
		path("M3 8 Q7 4 12 4 "
			+ "Q18 4 21 8 "
			+ "M6 12 Q9 9 12 9 "
			+ "Q16 9 18 12 "
			+ "M9 16 Q12 13 15 16 "
			+ "M3 3 L21 21")
		+ circle(12, 20, 0.5)
	)
	save_icon(
		"online",
		path("M3 8 Q12 0 21 8 "
			+ "M6 12 Q12 6 18 12 "
			+ "M9 16 Q12 13 15 16")
		+ circle(12, 20, 0.5)
	)
	save_icon(
		"privacy",
		path("M12 3 L20 6 V12 "
			+ "Q20 18 12 22 "
			+ "Q4 18 4 12 V6 Z "
			+ "M8 12 L11 15 L16 9")
	)
	save_icon(
		"install",
		rect(6, 2, 12, 20, 2)
		+ path("M12 6 V14 M9 11 L12 14 L15 11 "
			+ "M10 18 H14")
	)
	# Generic source repository symbol.
	save_icon(
		"github",
		circle(6, 5, 2)
		+ circle(6, 19, 2)
		+ circle(18, 5, 2)
		+ path("M6 7 V17 "
			+ "M18 7 V9 Q18 14 6 14")
	)
	save_icon(
		"help",
		circle(12, 12, 9)
		+ path("M9 9 Q9 5 13 6 "
			+ "Q18 8 13 12 L12 14")
		+ circle(12, 17.5, 0.5)
	)
	save_icon(
		"notification",
		path("M5 17 H19 L17 14 V9 "
			+ "A5 5 0 0 0 7 9 V14 Z "
			+ "M10 21 Q12 23 14 21")
	)
	save_icon(
		"external",
		path("M13 3 H21 V11 M21 3 L10 14 "
			+ "M10 5 H3 V21 H19 V14")
	)
	save_icon(
		"info",
		circle(12, 12, 9)
		+ circle(12, 7, 0.5)
		+ path("M12 11 V17")
	)
	save_icon(
		"warning",
		path("M12 3 L22 21 H2 Z "
			+ "M12 9 V14")
		+ circle(12, 17.5, 0.5)
	)
	save_icon(
		"success",
		circle(12, 12, 9)
		+ path("M7 12 L11 16 L17 8")
	)

## DATA AND LOGGING ICONS — 12
func generate_data() -> void:
	save_icon(
		"calendar",
		rect(3, 5, 18, 16, 2)
		+ path("M7 3 V7 M17 3 V7 M3 10 H21 "
			+ "M7 14 H9 M12 14 H14 M17 14 H18 "
			+ "M7 17 H9 M12 17 H14")
	)
	save_icon(
		"clock",
		circle(12, 12, 9)
		+ path("M12 6 V12 L16 15")
	)
	save_icon(
		"history",
		path("M3 11 A9 9 0 1 1 6 19 "
			+ "M3 4 V11 H10 "
			+ "M12 7 V12 L16 15")
	)
	save_icon(
		"save",
		path("M4 3 H17 L21 7 V21 H3 V3 Z")
		+ rect(7, 3, 9, 6)
		+ rect(7, 14, 10, 7, 1)
	)
	save_icon(
		"folder",
		path("M3 19 V5 H10 L13 8 H21 V11 "
			+ "M3 19 L6 11 H23 L20 19 Z")
	)
	save_icon(
		"json",
		path("M9 3 H7 Q5 3 5 6 V9 "
			+ "L2 12 L5 15 V18 "
			+ "Q5 21 7 21 H9 "
			+ "M15 3 H17 Q19 3 19 6 V9 "
			+ "L22 12 L19 15 V18 "
			+ "Q19 21 17 21 H15")
	)
	save_icon(
		"csv",
		rect(3, 3, 18, 18, 2)
		+ path("M3 9 H21 M3 15 H21 "
			+ "M9 3 V21 M15 3 V21")
	)
	save_icon(
		"copy",
		rect(8, 8, 13, 13, 2)
		+ path("M16 5 V3 H3 V16 H5")
	)
	save_icon(
		"undo",
		path("M9 4 L3 10 L9 16 "
			+ "M3 10 H14 Q21 10 21 17")
	)
	save_icon(
		"redo",
		path("M15 4 L21 10 L15 16 "
			+ "M21 10 H10 Q3 10 3 17")
	)
	save_icon(
		"serving",
		path("M3 7 L12 3 L21 7 V17 "
			+ "L12 21 L3 17 Z "
			+ "M3 7 L12 12 L21 7 "
			+ "M12 12 V21 "
			+ "M7 5 L17 10")
	)
	save_icon(
		"calculator",
		rect(5, 2, 14, 20, 2)
		+ rect(8, 5, 8, 4, 1)
		+ path("M8 13 H9 M12 13 H13 M16 13 H17 "
			+ "M8 17 H9 M12 17 H13 M16 17 H17")
	)
