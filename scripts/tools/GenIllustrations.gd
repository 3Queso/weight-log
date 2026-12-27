
@tool
extends EditorScript

## CONFIGURATION
const ASSET_PATH: String = "res://assets/illustrations/"

const Palette = preload("res://scripts/core/ThemePalette.gd")

var palette: Dictionary
var theme_path: String
var saved_count: int = 0
var failed_count: int = 0

## ENTRY POINT
func _run() -> void:
	saved_count = 0
	failed_count = 0
	print("\nWEIGHTLOG | ILLUSTRATION GENERATOR")
	generate_theme("light", Palette.get_palette(false))
	generate_theme("dark", Palette.get_palette(true))
	get_editor_interface().get_resource_filesystem().scan()
	print("Saved: %d | Failed: %d" % [saved_count, failed_count])

func generate_theme(theme_name: String, colors: Dictionary) -> void:
	palette = colors
	theme_path = ASSET_PATH + theme_name + "/"

	var error := DirAccess.make_dir_recursive_absolute(
		ProjectSettings.globalize_path(theme_path)
	)

	if error != OK:
		push_error("Could not create: " + theme_path)
		failed_count += 8
		return

	generate_welcome()
	generate_features()
	generate_empty_states()
	generate_completion()

## SVG UTILITIES
func c(key: String) -> String:
	var color: Color = palette.get(key, Color.WHITE)
	return "#" + color.to_html(false)

func rect(x: float, y: float, w: float, h: float, radius: float, fill: String, stroke: String = "none", sw: float = 1.0) -> String:
	return '<rect x="%s" y="%s" width="%s" height="%s" rx="%s" fill="%s" stroke="%s" stroke-width="%s"/>' % [x, y, w, h, radius, fill, stroke, sw]

func circle(x: float, y: float, r: float, fill: String, stroke: String = "none", sw: float = 1.0) -> String:
	return '<circle cx="%s" cy="%s" r="%s" fill="%s" stroke="%s" stroke-width="%s"/>' % [x, y, r, fill, stroke, sw]

func path(d: String, fill: String = "none", stroke: String = "none", sw: float = 1.0) -> String:
	return '<path d="%s" fill="%s" stroke="%s" stroke-width="%s" stroke-linecap="round" stroke-linejoin="round"/>' % [d, fill, stroke, sw]

func group(content: String, transform: String) -> String:
	return '<g transform="%s">%s</g>' % [transform, content]

func sparkle(x: float, y: float, size: float = 6.0) -> String:
	var d := "M%s %s h%s M%s %s v%s" % [
		x - size, y, size * 2, x, y - size, size * 2
	]
	return path(d, "none", c("gold"), 2.0)

func save_svg(file_name: String, w: int, h: int, content: String) -> void:
	var svg := '<svg xmlns="http://www.w3.org/2000/svg" width="%d" height="%d" viewBox="0 0 %d %d">%s</svg>' % [w, h, w, h, content]
	var file_path := theme_path + file_name + ".svg"
	var file := FileAccess.open(file_path, FileAccess.WRITE)

	if file == null:
		failed_count += 1
		push_error("Failed: " + file_path)
		return

	file.store_string(svg)
	file.close()
	saved_count += 1
	print("[OK] ", file_path)

## REUSABLE ILLUSTRATION ELEMENTS
func apple() -> String:
	var body := path(
		"M0 -12 C-28 -32 -36 2 -18 20 Q0 35 18 20 C36 2 28 -32 0 -12 Z",
		c("orange")
	)
	body += path("M0 -12 Q-1 -30 13 -32", "none", c("green"), 4)
	body += path("M-15 -9 Q-21 -2 -18 6", "none", c("surface"), 3)
	return body

func food_scale() -> String:
	var body := rect(0, 0, 152, 192, 22, c("surface"), c("border"), 2)
	body += rect(17, 17, 118, 43, 8, c("secondary"))
	body += circle(76, 121, 45, c("secondary"), c("purple"), 2)
	body += circle(76, 121, 34, c("surface"))
	body += group(apple(), "translate(76 121) scale(0.85)")

	# Vector display digits: 125
	body += path("M35 31 L40 27 V49", "none", c("text"), 3)
	body += path("M50 28 H63 V38 H50 V49 H63", "none", c("text"), 3)
	body += path("M86 28 H73 V38 H86 V49 H73", "none", c("text"), 3)

	# Small lowercase g
	body += circle(104, 39, 5, "none", c("muted"), 2)
	body += path("M109 34 V48 Q109 53 101 51", "none", c("muted"), 2)
	return body

func nutrition_card() -> String:
	var body := rect(0, 0, 130, 166, 16, c("surface"), c("border"), 2)
	body += rect(14, 14, 70, 6, 3, c("muted"))
	body += rect(14, 30, 45, 13, 4, c("purple"))
	body += rect(65, 35, 23, 5, 2, c("muted"))

	var colors: Array[String] = [c("purple"), c("gold"), c("orange")]
	var widths: Array[int] = [73, 58, 89]

	for i in range(3):
		var y := 58 + i * 17
		body += rect(14, y, 102, 7, 3.5, c("secondary"))
		body += rect(14, y, widths[i], 7, 3.5, colors[i])

	body += path(
		"M14 145 L33 135 L52 140 L71 125 L90 130 L116 117",
		"none", c("gold"), 3
	)
	return body

func target_symbol() -> String:
	var body := circle(60, 60, 34, c("surface"), c("orange"), 2)
	body += circle(60, 60, 23, c("halo"), c("gold"), 2)
	body += circle(60, 60, 11, c("orange"))
	body += path("M60 60 L94 26 M81 26 H94 V39", "none", c("purple"), 4)
	return body

## WELCOME HERO
func generate_welcome() -> void:
	var body := circle(240, 140, 125, c("halo"))
	body += '<circle cx="240" cy="140" r="108" fill="none" stroke="%s" stroke-dasharray="4 8" opacity="0.5"/>' % c("gold")
	body += group(food_scale(), "translate(94 45) rotate(-8 76 96)")
	body += group(nutrition_card(), "translate(252 80) rotate(8 65 83)")
	body += sparkle(65, 65, 8)
	body += sparkle(400, 50, 8)
	body += sparkle(416, 205, 8)
	body += sparkle(55, 215, 8)
	save_svg("welcome_hero", 480, 280, body)

## FEATURE ILLUSTRATIONS
func generate_features() -> void:
	var halo := circle(60, 60, 49, c("halo"))

	var weigh := halo
	weigh += group(food_scale(), "translate(30 20) scale(0.4)")
	save_svg("feature_weigh", 120, 120, weigh)

	var track := halo
	track += group(nutrition_card(), "translate(27.5 18.5) scale(0.5)")
	save_svg("feature_track", 120, 120, track)

	var achieve := halo + target_symbol()
	save_svg("feature_achieve", 120, 120, achieve)

## EMPTY STATES
func generate_empty_states() -> void:
	generate_empty_foods()
	generate_empty_diary()
	generate_empty_weight()

func generate_empty_foods() -> void:
	var body := circle(120, 90, 76, c("halo"))

	# Grocery basket
	body += path("M65 79 H175 L163 141 H77 Z", c("surface"), c("gold"), 3)
	body += path("M83 79 L105 45 M157 79 L135 45", "none", c("purple"), 4)
	body += path("M95 94 V126 M120 94 V126 M145 94 V126", "none", c("border"), 3)
	body += group(apple(), "translate(120 68) scale(0.65)")
	body += sparkle(55, 48)
	body += sparkle(185, 125)

	save_svg("empty_foods", 240, 180, body)

func generate_empty_diary() -> void:
	var body := circle(120, 90, 76, c("halo"))

	# Open notebook
	body += path("M120 51 Q92 30 58 43 V132 Q91 119 120 141 Q149 119 182 132 V43 Q148 30 120 51 Z", c("surface"), c("purple"), 3)
	body += path("M120 51 V141", "none", c("purple"), 2)

	for i in range(4):
		var y := 64 + i * 15
		body += path("M71 %s H105" % y, "none", c("border"), 3)
		body += path("M135 %s H169" % y, "none", c("border"), 3)

	body += sparkle(43, 35)
	body += sparkle(197, 140)
	save_svg("empty_diary", 240, 180, body)

func generate_empty_weight() -> void:
	var body := circle(120, 90, 76, c("halo"))

	# Body weight scale
	body += rect(65, 35, 110, 110, 24, c("surface"), c("gold"), 3)
	body += rect(89, 49, 62, 30, 8, c("secondary"))
	body += path("M101 66 H111 M129 66 H139", "none", c("muted"), 3)
	body += rect(81, 94, 31, 36, 12, c("secondary"))
	body += rect(128, 94, 31, 36, 12, c("secondary"))
	body += sparkle(49, 48)
	body += sparkle(191, 132)

	save_svg("empty_weight", 240, 180, body)

## ONBOARDING COMPLETION
func generate_completion() -> void:
	var body := circle(120, 90, 76, c("halo"))
	body += circle(120, 90, 55, c("surface"), c("gold"), 3)
	body += circle(120, 90, 41, c("secondary"))
	body += path("M97 90 L113 106 L144 74", "none", c("green"), 7)

	body += sparkle(43, 42, 8)
	body += sparkle(194, 38, 7)
	body += sparkle(201, 125, 8)
	body += sparkle(51, 142, 6)

	body += circle(73, 22, 4, c("purple"))
	body += circle(177, 153, 4, c("orange"))
	body += circle(209, 78, 3, c("purple"))
	body += circle(30, 98, 3, c("orange"))

	save_svg("onboarding_complete", 240, 180, body)
