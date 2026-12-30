
extends Control
class_name MessageDialog

## SIGNALS
signal confirmed
signal dismissed

## SETTINGS
@export var dialog_width: float = 400.0
@export var animation_duration: float = 0.18

## NODE REFERENCES
@onready var panel: PanelContainer = $SafeArea/Center/Panel
@onready var dialog_icon: TextureRect = %DialogIcon
@onready var title_label: Label = %TitleLabel
@onready var message_label: Label = %MessageLabel
@onready var confirm_button: Button = %ConfirmButton

## STATE
var tween: Tween
var closing: bool = false

## INITIALIZATION
func _ready() -> void:
	confirm_button.pressed.connect(_on_confirmed)
	resized.connect(refresh_layout)
	refresh_layout()
	hide()

## LAYOUT
func refresh_layout() -> void:
	var available_width := maxf(size.x - 48.0, 0.0)
	var width := minf(dialog_width, available_width)

	panel.custom_minimum_size.x = width
	panel.reset_size()

## OPEN
func open(
	title: String,
	message: String,
	icon: Texture2D = null,
	button_text: String = "Continue"
) -> void:
	if tween and tween.is_running():
		tween.kill()

	closing = false
	title_label.text = title
	message_label.text = message
	dialog_icon.texture = icon
	dialog_icon.visible = icon != null
	confirm_button.text = button_text
	confirm_button.disabled = false

	ThemeManager.apply_theme(self)

	show()
	refresh_layout()

	modulate.a = 0.0

	tween = create_tween()
	tween.set_trans(Tween.TRANS_CUBIC)
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(
		self, "modulate:a", 1.0,
		animation_duration
	)

	confirm_button.grab_focus()

## CLOSE
func close() -> void:
	if closing or not visible:
		return

	closing = true
	confirm_button.disabled = true

	if tween and tween.is_running():
		tween.kill()

	tween = create_tween()
	tween.tween_property(
		self, "modulate:a", 0.0,
		animation_duration
	)

	await tween.finished

	hide()
	modulate.a = 1.0
	closing = false
	dismissed.emit()

## INPUT
func _input(event: InputEvent) -> void:
	if not visible or closing:
		return

	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close()

## CALLBACKS
func _on_confirmed() -> void:
	confirmed.emit()
	close()
