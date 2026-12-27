
@tool
extends EditorScript

## CONFIGURATION
const Palette = preload("res://scripts/core/ThemePalette.gd")
const THEME_PATH: String = "res://themes/"
const STYLE_PATH: String = "res://themes/styles/"
const ICON_PATH: String = "res://assets/icons/"

var theme: Theme
var palette: Dictionary
var style_directory: String
var saved_count: int = 0
var failed_count: int = 0

## ENTRY POINT
func _run() -> void:
	saved_count = 0
	failed_count = 0
	print("\nWEIGHTLOG | THEME GENERATOR")
	generate_theme(false)
	generate_theme(true)
	get_editor_interface().get_resource_filesystem().scan()
	print("Saved: %d | Failed: %d" % [saved_count, failed_count])

func generate_theme(dark_mode: bool) -> void:
	theme = Theme.new()
	palette = Palette.get_palette(dark_mode)
	style_directory = STYLE_PATH + ("dark/" if dark_mode else "light/")

	var error := DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(style_directory))
	if error != OK:
		failed_count += 1
		push_error("Could not create: " + style_directory)
		return

	setup_defaults()
	setup_labels()
	setup_buttons()
	setup_panels()
	setup_inputs()
	setup_selection()
	setup_progress_bars()
	setup_scrollbars()
	setup_sliders()
	setup_tabs()
	setup_popups()
	setup_lists()
	setup_miscellaneous()

	var file_name := "MidnightGold.tres" if dark_mode else "GoldenCream.tres"
	save_resource(theme, THEME_PATH + file_name)

## RESOURCE UTILITIES
func c(key: String) -> Color:
	return palette.get(key, Color.WHITE)

func save_resource(resource: Resource, file_path: String) -> void:
	var error := ResourceSaver.save(resource, file_path)
	if error != OK:
		failed_count += 1
		push_error("Failed: " + file_path)
		return

	saved_count += 1
	print("[OK] ", file_path)

func flat(bg: Color, border: Color = Color.TRANSPARENT, radius: int = 10, border_width: int = 0, padding_x: int = 12, padding_y: int = 8) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = bg
	style.border_color = border
	style.set_corner_radius_all(radius)
	style.set_border_width_all(border_width)
	style.content_margin_left = padding_x
	style.content_margin_right = padding_x
	style.content_margin_top = padding_y
	style.content_margin_bottom = padding_y
	style.anti_aliasing = true
	return style

func empty() -> StyleBoxEmpty:
	return StyleBoxEmpty.new()

func apply_style(type: String, state: String, style: StyleBox) -> void:
	var file_path := style_directory + type + "_" + state + ".tres"
	save_resource(style, file_path)
	theme.set_stylebox(state, type, style)

func variation(type: String, base: String) -> void:
	theme.set_type_variation(type, base)

func set_font(type: String, size: int, color: Color) -> void:
	theme.set_font_size("font_size", type, size)
	theme.set_color("font_color", type, color)

func set_icon(type: String, property: String, file_name: String) -> void:
	var texture := load(ICON_PATH + file_name + ".svg") as Texture2D
	if texture == null:
		failed_count += 1
		push_error("Missing icon: " + file_name)
		return
	theme.set_icon(property, type, texture)

func focus_style(radius: int = 10) -> StyleBoxFlat:
	var style := flat(Color.TRANSPARENT, c("purple"), radius, 2, 0, 0)
	style.draw_center = false
	return style

## DEFAULTS
func setup_defaults() -> void:
	theme.default_font_size = Palette.FONT_BODY

	theme.set_constant("separation", "HBoxContainer", Palette.SPACE_MD)
	theme.set_constant("separation", "VBoxContainer", Palette.SPACE_MD)
	theme.set_constant("h_separation", "GridContainer", Palette.SPACE_MD)
	theme.set_constant("v_separation", "GridContainer", Palette.SPACE_MD)
	theme.set_constant("separation", "HFlowContainer", Palette.SPACE_MD)
	theme.set_constant("separation", "VFlowContainer", Palette.SPACE_MD)

	for side in ["left", "top", "right", "bottom"]:
		theme.set_constant("margin_" + side, "MarginContainer", Palette.SPACE_LG)

## LABELS
func setup_labels() -> void:
	set_font("Label", Palette.FONT_BODY, c("text"))

	var labels: Dictionary = {
		"DisplayLabel": [Palette.FONT_DISPLAY, "text"],
		"HeadingLabel": [Palette.FONT_HEADING, "text"],
		"TitleLabel": [Palette.FONT_TITLE, "text"],
		"SubtitleLabel": [Palette.FONT_SUBTITLE, "text"],
		"BodyLabel": [Palette.FONT_BODY, "text"],
		"SmallLabel": [Palette.FONT_SMALL, "text"],
		"CaptionLabel": [Palette.FONT_CAPTION, "muted"],
		"MutedLabel": [Palette.FONT_SMALL, "muted"],
		"GoldLabel": [Palette.FONT_BODY, "gold"],
		"PurpleLabel": [Palette.FONT_BODY, "purple"],
		"OrangeLabel": [Palette.FONT_BODY, "orange"],
		"SuccessLabel": [Palette.FONT_SMALL, "success"],
		"WarningLabel": [Palette.FONT_SMALL, "warning"],
		"DangerLabel": [Palette.FONT_SMALL, "danger"],
		"MetricLabel": [Palette.FONT_DISPLAY, "text"],
		"NutritionTitle": [Palette.FONT_TITLE, "text"],
		"NutritionValue": [Palette.FONT_BODY, "text"]
	}

	for type in labels:
		var data: Array = labels[type]
		variation(type, "Label")
		set_font(type, data[0], c(data[1]))

	theme.set_constant("line_spacing", "Label", 4)
	theme.set_color("default_color", "RichTextLabel", c("text"))
	theme.set_font_size("normal_font_size", "RichTextLabel", Palette.FONT_BODY)

## BUTTONS
func setup_buttons() -> void:
	build_button("Button", c("gold"), c("on_gold"))
	build_button("PrimaryButton", c("gold"), c("on_gold"))
	build_button("SecondaryButton", c("purple"), c("on_purple"))
	build_button("AccentButton", c("orange"), c("on_orange"))
	build_button("DangerButton", c("danger"), c("on_danger"))
	build_button("SuccessButton", c("success"), c("on_success"))
	build_button("OutlineButton", c("surface"), c("text"), c("gold"), 1)
	build_button("GhostButton", Color.TRANSPARENT, c("purple"))
	build_button("IconButton", c("secondary"), c("text"), Color.TRANSPARENT, 0, 10)
	build_button("NavButton", Color.TRANSPARENT, c("muted"))
	build_button("NavActiveButton", c("halo"), c("text"))
	build_button("GoalButton", c("surface"), c("text"), c("border"), 1)
	build_button("GoalSelectedButton", c("halo"), c("text"), c("gold"), 2)
	build_button("ChipButton", c("secondary"), c("text"), Color.TRANSPARENT, 0, 20, 6)
	build_button("ChipSelectedButton", c("halo"), c("text"), c("gold"), 1, 20, 6)

func build_button(type: String, bg: Color, fg: Color, border: Color = Color.TRANSPARENT, bw: int = 0, radius: int = 10, padding_y: int = 12) -> void:
	if type != "Button":
		variation(type, "Button")

	var hover_bg := bg.lerp(c("text"), 0.08) if bg.a > 0.0 else c("secondary")
	var pressed_bg := bg.lerp(c("text"), 0.16) if bg.a > 0.0 else c("halo")

	apply_style(type, "normal", flat(bg, border, radius, bw, 16, padding_y))
	apply_style(type, "hover", flat(hover_bg, border, radius, bw, 16, padding_y))
	apply_style(type, "pressed", flat(pressed_bg, border, radius, bw, 16, padding_y))
	apply_style(type, "hover_pressed", flat(pressed_bg, border, radius, bw, 16, padding_y))
	apply_style(type, "disabled", flat(c("secondary"), c("border"), radius, bw, 16, padding_y))
	apply_style(type, "focus", focus_style(radius))

	set_font(type, Palette.FONT_BODY, fg)

	for state in ["hover", "pressed", "hover_pressed", "focus"]:
		theme.set_color("font_" + state + "_color", type, fg)
		theme.set_color("icon_" + state + "_color", type, fg)

	theme.set_color("font_disabled_color", type, c("disabled"))
	theme.set_color("icon_normal_color", type, fg)
	theme.set_color("icon_disabled_color", type, c("disabled"))
	theme.set_constant("h_separation", type, 8)
	theme.set_constant("icon_max_width", type, Palette.ICON_DEFAULT)

## PANELS
func setup_panels() -> void:
	apply_style("Panel", "panel", flat(c("surface"), c("border"), 16, 1))
	apply_style("PanelContainer", "panel", flat(c("surface"), c("border"), 16, 1, 16, 16))

	build_panel("AppBackground", "background", "background", 0, 0, 0)
	build_panel("CardPanel", "surface", "border", 16, 1, 16)
	build_panel("SurfacePanel", "surface", "border", 10, 1, 12)
	build_panel("InsetPanel", "secondary", "border", 10, 0, 12)
	build_panel("GoldPanel", "halo", "gold", 16, 1, 16)
	build_panel("PurplePanel", "surface", "purple", 16, 1, 16)
	build_panel("OrangePanel", "surface", "orange", 16, 1, 16)
	build_panel("NavigationPanel", "surface", "border", 12, 1, 8)
	build_panel("SidebarPanel", "surface", "border", 0, 1, 16)
	build_panel("HeaderPanel", "surface", "border", 0, 1, 16)
	build_panel("GoalPanel", "surface", "border", 16, 1, 16)
	build_panel("SelectedGoalPanel", "halo", "gold", 16, 2, 16)
	build_panel("NutritionPanel", "surface", "gold", 10, 2, 16)
	build_panel("SuccessPanel", "surface", "success", 10, 1, 12)
	build_panel("WarningPanel", "surface", "warning", 10, 1, 12)
	build_panel("DangerPanel", "surface", "danger", 10, 1, 12)
	build_panel("BottomSheetPanel", "surface", "border", 24, 1, 24)
	build_panel("TooltipPanel", "secondary", "border", 8, 1, 8)

func build_panel(type: String, bg: String, border: String, radius: int, bw: int, padding: int) -> void:
	variation(type, "PanelContainer")
	apply_style(type, "panel", flat(c(bg), c(border), radius, bw, padding, padding))

## INPUTS
func setup_inputs() -> void:
	build_input("LineEdit")
	build_input("TextEdit")
	build_input("SearchInput")
	build_input("NumberInput")
	build_input("NutritionInput")
	build_input("PasswordInput")

	build_button("OptionButton", c("surface"), c("text"), c("border"), 1)
	set_icon("OptionButton", "arrow", "chevron_down")
	theme.set_color("arrow_color", "OptionButton", c("muted"))
	theme.set_constant("arrow_margin", "OptionButton", 12)
	theme.set_constant("modulate_arrow", "OptionButton", 1)

	build_input("SpinBox")
	set_icon("SpinBox", "up", "chevron_up")
	set_icon("SpinBox", "down", "chevron_down")

func build_input(type: String) -> void:
	if type not in ["LineEdit", "TextEdit", "SpinBox"]:
		variation(type, "LineEdit")

	apply_style(type, "normal", flat(c("surface"), c("border"), 10, 1, 12, 12))
	apply_style(type, "focus", focus_style())
	apply_style(type, "read_only", flat(c("secondary"), c("border"), 10, 1, 12, 12))

	set_font(type, Palette.FONT_BODY, c("text"))
	theme.set_color("font_placeholder_color", type, c("muted"))
	theme.set_color("font_uneditable_color", type, c("disabled"))
	theme.set_color("font_selected_color", type, c("text"))
	theme.set_color("selection_color", type, c("halo"))
	theme.set_color("caret_color", type, c("purple"))
	theme.set_constant("minimum_character_width", type, 4)

## CHECKBOXES AND SWITCHES
func setup_selection() -> void:
	for type in ["CheckBox", "CheckButton"]:
		set_font(type, Palette.FONT_BODY, c("text"))
		theme.set_constant("h_separation", type, 10)
		theme.set_color("font_hover_color", type, c("purple"))
		theme.set_color("font_pressed_color", type, c("text"))
		theme.set_color("font_disabled_color", type, c("disabled"))

		for state in ["normal", "hover", "pressed", "hover_pressed", "disabled"]:
			apply_style(type, state, empty())

		apply_style(type, "focus", focus_style(6))

	variation("SettingsCheckBox", "CheckBox")
	variation("SettingsSwitch", "CheckButton")

## PROGRESS BARS
func setup_progress_bars() -> void:
	build_progress("ProgressBar", "gold")
	build_progress("CalorieProgress", "orange")
	build_progress("ProteinProgress", "purple")
	build_progress("CarbProgress", "gold")
	build_progress("FatProgress", "orange")
	build_progress("WaterProgress", "purple")
	build_progress("GoalProgress", "success")

func build_progress(type: String, color_key: String) -> void:
	if type != "ProgressBar":
		variation(type, "ProgressBar")

	apply_style(type, "background", flat(c("secondary"), Color.TRANSPARENT, 100, 0, 0, 4))
	apply_style(type, "fill", flat(c(color_key), Color.TRANSPARENT, 100, 0, 0, 4))
	set_font(type, Palette.FONT_SMALL, c("text"))

## SCROLLBARS
func setup_scrollbars() -> void:
	for type in ["HScrollBar", "VScrollBar"]:
		apply_style(type, "scroll", flat(c("secondary"), Color.TRANSPARENT, 100, 0, 4, 4))
		apply_style(type, "scroll_focus", flat(c("secondary"), Color.TRANSPARENT, 100, 0, 4, 4))
		apply_style(type, "grabber", flat(c("border"), Color.TRANSPARENT, 100, 0, 4, 4))
		apply_style(type, "grabber_highlight", flat(c("gold"), Color.TRANSPARENT, 100, 0, 4, 4))
		apply_style(type, "grabber_pressed", flat(c("purple"), Color.TRANSPARENT, 100, 0, 4, 4))

## SLIDERS
func setup_sliders() -> void:
	for type in ["HSlider", "VSlider"]:
		apply_style(type, "slider", flat(c("secondary"), Color.TRANSPARENT, 100, 0, 3, 3))
		apply_style(type, "grabber_area", flat(c("gold"), Color.TRANSPARENT, 100, 0, 3, 3))
		apply_style(type, "grabber_area_highlight", flat(c("purple"), Color.TRANSPARENT, 100, 0, 3, 3))

		theme.set_icon("grabber", type, create_slider_texture(c("gold")))
		theme.set_icon("grabber_highlight", type, create_slider_texture(c("purple")))
		theme.set_icon("grabber_disabled", type, create_slider_texture(c("disabled")))

func create_slider_texture(color: Color) -> ImageTexture:
	var svg := '<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24"><circle cx="12" cy="12" r="10" fill="#%s" stroke="#%s" stroke-width="2"/></svg>' % [color.to_html(false), c("surface").to_html(false)]
	var image := Image.new()
	image.load_svg_from_string(svg)
	return ImageTexture.create_from_image(image)

## TABS
func setup_tabs() -> void:
	for type in ["TabBar", "TabContainer"]:
		apply_style(type, "tab_selected", flat(c("halo"), c("gold"), 8, 1, 16, 10))
		apply_style(type, "tab_unselected", flat(c("secondary"), Color.TRANSPARENT, 8, 0, 16, 10))
		apply_style(type, "tab_hovered", flat(c("surface"), c("border"), 8, 1, 16, 10))
		apply_style(type, "tab_disabled", flat(c("secondary"), Color.TRANSPARENT, 8, 0, 16, 10))
		apply_style(type, "tab_focus", focus_style(8))

		theme.set_color("font_selected_color", type, c("text"))
		theme.set_color("font_unselected_color", type, c("muted"))
		theme.set_color("font_hovered_color", type, c("text"))
		theme.set_color("font_disabled_color", type, c("disabled"))
		theme.set_font_size("font_size", type, Palette.FONT_BODY)
		theme.set_constant("h_separation", type, 8)

	apply_style("TabContainer", "panel", flat(c("surface"), c("border"), 12, 1, 16, 16))

## POPUPS AND DIALOGS
func setup_popups() -> void:
	apply_style("PopupMenu", "panel", flat(c("surface"), c("border"), 12, 1, 8, 8))
	apply_style("PopupMenu", "hover", flat(c("halo"), Color.TRANSPARENT, 6, 0, 10, 8))
	apply_style("PopupMenu", "separator", flat(c("border"), Color.TRANSPARENT, 0, 0, 0, 1))

	set_font("PopupMenu", Palette.FONT_BODY, c("text"))
	theme.set_color("font_hover_color", "PopupMenu", c("text"))
	theme.set_color("font_disabled_color", "PopupMenu", c("disabled"))
	theme.set_constant("v_separation", "PopupMenu", 10)

	apply_style("PopupPanel", "panel", flat(c("surface"), c("border"), 16, 1, 16, 16))
	apply_style("AcceptDialog", "panel", flat(c("surface"), c("border"), 16, 1, 24, 24))

	apply_style("Window", "embedded_border", flat(c("surface"), c("border"), 12, 1, 16, 16))
	apply_style("Window", "embedded_unfocused_border", flat(c("surface"), c("border"), 12, 1, 16, 16))
	theme.set_color("title_color", "Window", c("text"))
	theme.set_font_size("title_font_size", "Window", Palette.FONT_SUBTITLE)
	theme.set_constant("title_height", "Window", 36)

## LISTS AND TREES
func setup_lists() -> void:
	for type in ["ItemList", "Tree"]:
		apply_style(type, "panel", flat(c("surface"), c("border"), 10, 1, 8, 8))
		apply_style(type, "selected", flat(c("halo"), c("gold"), 6, 1, 8, 8))
		apply_style(type, "selected_focus", flat(c("halo"), c("purple"), 6, 1, 8, 8))
		apply_style(type, "hovered", flat(c("secondary"), Color.TRANSPARENT, 6, 0, 8, 8))
		apply_style(type, "focus", focus_style())

		set_font(type, Palette.FONT_BODY, c("text"))
		theme.set_color("font_selected_color", type, c("text"))
		theme.set_constant("v_separation", type, 8)
		theme.set_constant("h_separation", type, 8)

## MISCELLANEOUS
func setup_miscellaneous() -> void:
	apply_style("HSeparator", "separator", flat(c("border"), Color.TRANSPARENT, 0, 0, 0, 1))
	apply_style("VSeparator", "separator", flat(c("border"), Color.TRANSPARENT, 0, 0, 1, 0))
	theme.set_constant("separation", "HSeparator", 8)
	theme.set_constant("separation", "VSeparator", 8)

	apply_style("TooltipPanel", "panel", flat(c("secondary"), c("border"), 8, 1, 8, 6))
	set_font("TooltipLabel", Palette.FONT_SMALL, c("text"))

	set_font("LinkButton", Palette.FONT_SMALL, c("purple"))
	theme.set_color("font_hover_color", "LinkButton", c("text"))
	theme.set_color("font_pressed_color", "LinkButton", c("purple"))
