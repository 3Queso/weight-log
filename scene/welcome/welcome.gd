
extends Control

## SIGNALS
signal onboarding_requested

## NODE REFERENCES
@onready var background: ColorRect = %Background
@onready var illustration: TextureRect = %Illustration
@onready var theme_toggle: Button = %ThemeToggle
@onready var get_started_button: Button = %GetStartedButton
@onready var install_button: Button = %InstallButton
@onready var version_label: Label = %VersionLabel
@onready var install_dialog: MessageDialog = %InstallDialog
@onready var welcome_dialog: MessageDialog = %WelcomeDialog

## INITIALIZATION
func _ready() -> void:
	ThemeManager.apply_theme(self)
	connect_signals()
	refresh_theme()
	refresh_install_button()
	refresh_version()

func connect_signals() -> void:
	ThemeManager.theme_changed.connect(_on_theme_changed)
	WebManager.status_changed.connect(refresh_install_button)
	theme_toggle.pressed.connect(ThemeManager.toggle_theme)
	get_started_button.pressed.connect(_on_get_started_pressed)
	install_button.pressed.connect(_on_install_pressed)

## THEME
func _on_theme_changed(new_theme: Theme, _dark_mode: bool) -> void:
	theme = new_theme
	refresh_theme()

func refresh_theme() -> void:
	var dark := ThemeManager.is_dark_mode()

	background.color = ThemeManager.get_color("background")
	illustration.texture = ThemeManager.get_illustration("welcome_hero")

	theme_toggle.text = "Light mode" if dark else "Dark mode"
	theme_toggle.icon = ThemeManager.get_icon(
		"light_mode" if dark else "dark_mode"
	)

	install_dialog.theme = theme
	welcome_dialog.theme = theme

## VERSION
func refresh_version() -> void:
	var version := str(ProjectSettings.get_setting(
		"application/config/version", "0.1.0"
	))

	version_label.text = "WeightLog · Version " + version

## ONBOARDING
func _on_get_started_pressed() -> void:
	onboarding_requested.emit()

	welcome_dialog.open(
		"Welcome!",
		"Your profile setup will be available "
		+ "in the next development phase.",
		ThemeManager.get_icon("info"),
		"Continue"
	)

## PWA
func refresh_install_button() -> void:
	install_button.visible = (
		WebManager.is_web()
		and not WebManager.is_standalone()
	)

	if WebManager.can_install():
		install_button.text = "Install WeightLog"
		install_button.icon = ThemeManager.get_icon("install")
	else:
		install_button.text = "How to install WeightLog"
		install_button.icon = ThemeManager.get_icon("info")

func _on_install_pressed() -> void:
	if WebManager.can_install():
		WebManager.request_install()
		return

	install_dialog.open(
		"Install WeightLog",
		WebManager.get_install_instructions(),
		ThemeManager.get_icon("install"),
		"Got it"
	)
