
extends Control

## NODE REFERENCES
@onready var update_icon: TextureRect = %UpdateIcon
@onready var version_label: Label = %VersionLabel
@onready var title_label: Label = %TitleLabel
@onready var description_label: Label = %DescriptionLabel
@onready var release_notes: Label = %ReleaseNotes
@onready var update_button: Button = %UpdateButton
@onready var later_button: Button = %LaterButton

## INITIALIZATION
func _ready() -> void:
	hide()
	ThemeManager.apply_theme(self)
	ThemeManager.theme_changed.connect(_on_theme_changed)
	UpdateManager.update_available.connect(_on_update_available)
	UpdateManager.status_changed.connect(_on_status_changed)
	update_button.pressed.connect(_on_update_pressed)
	later_button.pressed.connect(_on_later_pressed)
	refresh_theme()
	if UpdateManager.should_notify():
		show_update()

## THEME
func _on_theme_changed(new_theme: Theme, _dark_mode: bool) -> void:
	theme = new_theme
	refresh_theme()

func refresh_theme() -> void:
	update_icon.texture = ThemeManager.get_icon("refresh")
	update_icon.modulate = title_label.get_theme_color("font_color")
	update_button.icon = ThemeManager.get_icon("refresh")

## DIALOG
func show_update() -> void:
	if not UpdateManager.has_update():
		return
	refresh_content()
	show()
	update_button.grab_focus()

func refresh_content() -> void:
	version_label.text = "v" + UpdateManager.available_version
	title_label.text = UpdateManager.release_title
	if title_label.text.is_empty():
		title_label.text = "Application update"
	description_label.text = "A new version of WeightLog is ready."
	var lines: Array[String] = []
	for note in UpdateManager.release_notes:
		lines.append("• " + note)
	release_notes.text = "\n".join(lines)
	if lines.is_empty():
		release_notes.text = "Application improvements and fixes."
	update_button.disabled = UpdateManager.applying
	later_button.disabled = UpdateManager.applying
	update_button.text = "Restarting..." if UpdateManager.applying else "Update and restart"

## EVENTS
func _on_update_available(_version: String) -> void:
	show_update()

func _on_status_changed() -> void:
	if visible:
		refresh_content()

func _on_update_pressed() -> void:
	UpdateManager.apply_update()

func _on_later_pressed() -> void:
	UpdateManager.defer_update()
	hide()
