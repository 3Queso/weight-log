extends RefCounted
class_name ThemePalette

## LIGHT PALETTE
const LIGHT: Dictionary = {
	"background": Color("#F7F3EA"),
	"surface": Color("#FFFCF6"),
	"secondary": Color("#F0E9DC"),
	"border": Color("#E3D9C7"),
	"gold": Color("#C9A45C"),
	"purple": Color("#806394"),
	"orange": Color("#D88B4A"),
	"text": Color("#29251F"),
	"muted": Color("#807568"),
	"halo": Color("#F2E5C9"),
	"green": Color("#829B77"),
	"success": Color("#55754A"),
	"danger": Color("#B54F4F"),
	"warning": Color("#99621F"),
	"disabled": Color("#A69B8B"),
	"on_gold": Color("#29251F"),
	"on_purple": Color("#FFFFFF"),
	"on_orange": Color("#29251F"),
	"on_danger": Color("#FFFFFF"),
	"on_success": Color("#FFFFFF")
}

## DARK PALETTE
const DARK: Dictionary = {
	"background": Color("#151416"),
	"surface": Color("#201E22"),
	"secondary": Color("#2B282E"),
	"border": Color("#3B363F"),
	"gold": Color("#D9B775"),
	"purple": Color("#AD8BC8"),
	"orange": Color("#EAA063"),
	"text": Color("#F4EDE1"),
	"muted": Color("#ACA3B0"),
	"halo": Color("#3B3020"),
	"green": Color("#A0B598"),
	"success": Color("#A0B598"),
	"danger": Color("#E28B88"),
	"warning": Color("#E5B66D"),
	"disabled": Color("#746C79"),
	"on_gold": Color("#29251F"),
	"on_purple": Color("#29251F"),
	"on_orange": Color("#29251F"),
	"on_danger": Color("#29251F"),
	"on_success": Color("#29251F")
}

## SPACING
const SPACE_XS: int = 4
const SPACE_SM: int = 8
const SPACE_MD: int = 12
const SPACE_LG: int = 16
const SPACE_XL: int = 24
const SPACE_XXL: int = 32

## CORNER RADIUS
const RADIUS_SM: int = 6
const RADIUS_MD: int = 10
const RADIUS_LG: int = 16
const RADIUS_XL: int = 24
const RADIUS_FULL: int = 100

## TYPOGRAPHY
const FONT_CAPTION: int = 12
const FONT_SMALL: int = 14
const FONT_BODY: int = 16
const FONT_SUBTITLE: int = 18
const FONT_TITLE: int = 24
const FONT_HEADING: int = 32
const FONT_DISPLAY: int = 40

## COMPONENT SIZES
const BUTTON_HEIGHT: int = 48
const INPUT_HEIGHT: int = 48
const NAV_HEIGHT: int = 64
const ICON_SMALL: int = 16
const ICON_DEFAULT: int = 24
const ICON_LARGE: int = 32
const ICON_FEATURE: int = 48

## HELPERS
static func get_palette(dark_mode: bool = false) -> Dictionary:
	return (DARK if dark_mode else LIGHT).duplicate()

static func get_color(key: String, dark_mode: bool = false) -> Color:
	var palette := DARK if dark_mode else LIGHT

	if not palette.has(key):
		push_warning("ThemePalette: Unknown color key '%s'." % key)
		return Color.WHITE

	return palette[key]
