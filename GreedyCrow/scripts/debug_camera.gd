class_name DebugCamera
extends Camera2D

@export var move_speed: float = 600.0
@export var fast_mulitplier: float = 2.5
@export var zoom_step: float = 0.1
@export var min_zoom: float = 0.1
@export var max_zoom: float = 4.0

var _is_dragging: bool = false

func _process(delta: float) -> void:
	var input_dir := Vector2.ZERO
	input_dir.x = Input.get_axis("dcam_left", "dcam_right")
	input_dir.y = Input.get_axis("dcam_up", "dcam_down")
	
	var speed := move_speed
	if Input.is_action_pressed("dcam_speed"):
		speed *= fast_mulitplier
	
	position += input_dir.normalized() * (speed / zoom.x) * delta

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP and event.pressed:
			_change_zoom(zoom_step)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN and event.pressed:
			_change_zoom(-zoom_step)
		elif event.button_index == MOUSE_BUTTON_MIDDLE:
			_is_dragging = event.pressed
	
	elif event is InputEventMouseMotion and _is_dragging:
		position -= event.relative / zoom
	
func _change_zoom(amount: float) -> void:
	var new_zoom := clampf(zoom.x + amount, min_zoom, max_zoom)
	zoom = Vector2(new_zoom, new_zoom)
