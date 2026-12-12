extends Control

signal back_pressed

@onready var back_button: Button = $Panel/backButton


func _ready() -> void:
	back_button.pressed.connect(_on_back_pressed)


func open() -> void:
	show()
	back_button.grab_focus()


func _on_back_pressed() -> void:
	hide()
	back_pressed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return

	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_on_back_pressed()
