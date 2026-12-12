extends Control

@onready var sky: TextureRect = $sky
@onready var mountains: TextureRect = $mountains
@onready var volcano: TextureRect = $volcano
@onready var walls: TextureRect = $walls
@onready var clouds: TextureRect = $clouds
@onready var tint: ColorRect = $tint

var start_y: float = 0.0
var initialized := false
var phase := 0.0

func _process(delta: float) -> void:
	var crow := get_tree().get_first_node_in_group("Crow") as Node2D
	var camera := get_viewport().get_camera_2d()
	if not is_instance_valid(crow) or camera == null:
		return
	if not initialized:
		start_y = crow.global_position.y
		initialized = true

	phase += delta
	var h := maxf(0.0, start_y - crow.global_position.y)
	var mid := smoothstep(200.0, 1000.0, h)
	var high := smoothstep(1000.0, 2400.0, h)
	var view := get_viewport_rect().size
	var focus := camera.get_screen_center_position()
	var drift := clampf((focus.x - 768.0) / 768.0, -1.0, 1.0)

	place_layer(sky, view, 1.04, Vector2.ZERO)
	place_layer(mountains, view, 1.12, Vector2(-drift * 18.0, mid * 8.0))
	place_layer(volcano, view, 1.18, Vector2(-drift * 30.0, mid * 14.0))
	place_layer(walls, view, 1.10, Vector2(-drift * 10.0, 0))
	place_layer(clouds, view, 1.18, Vector2(-drift * 23.0 + sin(phase * 0.16) * 10.0, -high * 12.0))

	mountains.modulate.a = lerpf(0.85, 0.30, high)
	volcano.modulate.a = lerpf(1.0, 0.0, mid)
	walls.modulate.a = 0.55 * (1.0 - smoothstep(80.0, 450.0, h))
	clouds.modulate.a = lerpf(0.25, 1.0, mid)
	tint.color = Color(0.20, 0.13, 0.36, high * 0.30)

func place_layer(layer: TextureRect, view: Vector2,
		overscan: float, shift: Vector2) -> void:
	# Cover the whole viewport while preserving the 320:180 proportions.
	var art_size := layer.texture.get_size()
	var factor := maxf(view.x / art_size.x, view.y / art_size.y) * overscan
	layer.size = art_size * factor
	var room := (layer.size - view) * 0.5
	var safe_shift := Vector2(clampf(shift.x, -room.x, room.x),
		clampf(shift.y, -room.y, room.y))
	layer.position = -room + safe_shift
