extends Control

## NODE REFERENCES
@onready var theme_toggle: Button = %ThemeToggle
@onready var dark_switch: CheckButton = %DarkSwitch
@onready var goal_option: OptionButton = %GoalOption
@onready var illustration: TextureRect = %Illustration

## INITIALIZATION
func _ready() -> void:
	ThemeManager.apply_theme(self)
	ThemeManager.theme_changed.connect(_on_theme_changed)

	theme_toggle.pressed.connect(ThemeManager.toggle_theme)
	dark_switch.toggled.connect(ThemeManager.set_dark_mode)

	goal_option.clear()
	goal_option.add_item("Lose weight")
	goal_option.add_item("Maintain weight")
	goal_option.add_item("Gain weight")
	goal_option.select(1)

	refresh_theme()

## THEME EVENTS
func _on_theme_changed(new_theme: Theme, _dark_mode: bool) -> void:
	theme = new_theme
	refresh_theme()

func refresh_theme() -> void:
	var dark := ThemeManager.is_dark_mode()
	theme_toggle.text = "Light mode" if dark else "Dark mode"
	theme_toggle.icon = ThemeManager.get_icon("light_mode" if dark else "dark_mode")
	dark_switch.set_pressed_no_signal(dark)
	illustration.texture = ThemeManager.get_illustration("welcome_hero")
