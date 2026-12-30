
extends Control

## NODE REFERENCES
@onready var theme_toggle: Button = %ThemeToggle
@onready var dark_switch: CheckButton = %DarkSwitch
@onready var goal_option: OptionButton = %GoalOption
@onready var illustration: TextureRect = %Illustration
@onready var pwa_status: Label = %PWAStatus
@onready var install_button: Button = %InstallButton
@onready var reload_button: Button = %ReloadButton
@onready var install_dialog: AcceptDialog = %InstallDialog
@onready var updater_status: Label = %UpdaterStatus
@onready var check_update_button: Button = %CheckUpdateButton
@onready var view_update_button: Button = %ViewUpdateButton
@onready var update_dialog: Control = %UpdateDialog

## INITIALIZATION
func _ready() -> void:
	ThemeManager.apply_theme(self)
	ThemeManager.theme_changed.connect(_on_theme_changed)
	theme_toggle.pressed.connect(ThemeManager.toggle_theme)
	dark_switch.toggled.connect(ThemeManager.set_dark_mode)
	setup_goals()
	setup_pwa()
	setup_updater()
	refresh_theme()

func setup_goals() -> void:
	goal_option.clear()
	goal_option.add_item("Lose weight")
	goal_option.add_item("Maintain weight")
	goal_option.add_item("Gain weight")
	goal_option.select(1)

func setup_pwa() -> void:
	install_button.pressed.connect(_on_install_pressed)
	reload_button.pressed.connect(WebManager.reload_application)
	WebManager.status_changed.connect(refresh_pwa)
	refresh_pwa()

func setup_updater() -> void:
	check_update_button.pressed.connect(UpdateManager.check_for_updates)
	view_update_button.pressed.connect(_on_view_update_pressed)
	UpdateManager.status_changed.connect(refresh_updater)
	refresh_updater()

## THEME EVENTS
func _on_theme_changed(new_theme: Theme, _dark_mode: bool) -> void:
	theme = new_theme
	install_dialog.theme = new_theme
	refresh_theme()

func refresh_theme() -> void:
	var dark := ThemeManager.is_dark_mode()
	theme_toggle.text = "Light mode" if dark else "Dark mode"
	theme_toggle.icon = ThemeManager.get_icon("light_mode" if dark else "dark_mode")
	dark_switch.set_pressed_no_signal(dark)
	illustration.texture = ThemeManager.get_illustration("welcome_hero")
	install_dialog.theme = theme
	check_update_button.icon = ThemeManager.get_icon("refresh")
	view_update_button.icon = ThemeManager.get_icon("download")

## PWA EVENTS
func _on_install_pressed() -> void:
	if WebManager.can_install():
		WebManager.request_install()
		return
	install_dialog.dialog_text = WebManager.get_install_instructions()
	install_dialog.popup_centered(Vector2i(440, 280))

func refresh_pwa() -> void:
	var status := WebManager.get_status()
	pwa_status.text = "\n".join([
		"Platform: " + ("Web" if status.web else "Native"),
		"Browser: " + status.browser,
		"Connection: " + ("Online" if status.online else "Offline"),
		"Offline cache: " + ("Ready" if status.offline_ready else "Not ready"),
		"Display: " + ("Standalone" if status.standalone else "Browser"),
		"Install prompt: " + ("Available" if status.install_available else "Unavailable"),
		"Secure context: " + ("Yes" if status.secure_context else "No")
	])
	if not status.error.is_empty():
		pwa_status.text += "\nError: " + status.error
	reload_button.disabled = not WebManager.is_web()
	refresh_install_button()

func refresh_install_button() -> void:
	install_button.disabled = not WebManager.is_web() or WebManager.is_standalone()
	if WebManager.is_standalone():
		install_button.text = "Application installed"
		install_button.icon = ThemeManager.get_icon("check")
	elif WebManager.can_install():
		install_button.text = "Install WeightLog"
		install_button.icon = ThemeManager.get_icon("install")
	else:
		install_button.text = "How to install WeightLog"
		install_button.icon = ThemeManager.get_icon("info")

## UPDATE EVENTS
func _on_view_update_pressed() -> void:
	update_dialog.call("show_update")

func refresh_updater() -> void:
	var status := UpdateManager.get_status()
	updater_status.text = "\n".join([
		"Current version: " + status.current_version,
		"Available version: " + (status.available_version if not status.available_version.is_empty() else "None"),
		"Update status: " + get_update_state(status),
		"Automatic checking: " + ("Enabled" if WebManager.is_web() else "Disabled")
	])
	if not status.error.is_empty():
		updater_status.text += "\nError: " + status.error
	check_update_button.disabled = not WebManager.is_web() or status.checking or status.applying
	view_update_button.disabled = not status.update_ready or status.applying
	check_update_button.text = "Checking..." if status.checking else "Check for updates"

func get_update_state(status: Dictionary) -> String:
	if status.applying:
		return "Restarting"
	if status.update_ready:
		return "Ready to install"
	if status.downloading:
		return "Downloading"
	if status.checking:
		return "Checking"
	if not status.error.is_empty():
		return "Check failed"
	if not WebManager.is_web():
		return "Native mode"
	if not WebManager.is_online():
		return "Offline"
	return "No pending update"
