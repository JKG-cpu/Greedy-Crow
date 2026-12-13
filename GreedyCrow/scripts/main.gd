# ---------------------------------
# This creates a SINGLE RUN
# Each new instantiation creates a
# player and starts the game
#
# Create this scene via `main.tscn`
# ---------------------------------

class_name Game
extends Node2D

const MAP_CHUNK_SCENE: PackedScene = preload("res://scenes/map_chunk.tscn")
const LAVA_SCENE: PackedScene = preload("res://scenes/rising_lava.tscn")
const PLAYER_SCENE: PackedScene = preload("res://scenes/characters/crow.tscn")
const GAME_OVER_SCENE: PackedScene = preload("res://scenes/ui/game_over.tscn")

@export var chunk_width: int = 200 # X Map Size
@export var chunk_height: int = 300 # Y Map Size

@onready var left_barrier: CollisionShape2D = $Barriers/Left
@onready var right_barrier: CollisionShape2D = $Barriers/Right
@onready var player_spawn: CollisionShape2D = $Spawn/Player
@onready var chunk_spawn: CollisionShape2D = $Spawn/Chunk
@onready var ground: TileMapLayer = $Ground

var highest_y_pixel: float = -20.0

func _ready() -> void:
	spawn_next_chunk()
	start_lava()
	spawn_player()
	
func spawn_next_chunk() -> TileMapLayer:
	# Ground
	generate_ground()
	
	# Map
	var new_chunk: MapChunk = MAP_CHUNK_SCENE.instantiate()
	new_chunk.global_position = chunk_spawn.global_position
	add_child(new_chunk)
	
	var layer: TileMapLayer = new_chunk.generate(chunk_width, chunk_height)
	new_chunk.spawn_objects()
	
	var tile_pixel_height: int = layer.tile_set.tile_size.y
	var chunk_pixel_height: float = chunk_height * tile_pixel_height
	
	highest_y_pixel -= chunk_pixel_height
	layer.position = Vector2(0, highest_y_pixel)

	return layer

func generate_ground() -> void:
	ground.clear()

	var ground_width := chunk_width
	var ground_height := 2

	for x in range(ground_width):
		for y in range(ground_height):
			var atlas_x := 1

			if x == 0:
				atlas_x = 0
			elif x == ground_width - 1:
				atlas_x = 2

			var atlas_y := 1 if y == 0 else 2

			ground.set_cell(
				Vector2i(x, y),
				0,
				Vector2i(atlas_x, atlas_y)
			)
	
	position_barriers()

func position_barriers() -> void:
	var tile_size := ground.tile_set.tile_size
	var map_width := chunk_width * tile_size.x

	var left_shape := WorldBoundaryShape2D.new()
	left_shape.normal = Vector2.UP
	left_shape.distance = 0
	left_barrier.shape = left_shape

	var right_shape := WorldBoundaryShape2D.new()
	right_shape.normal = Vector2.UP
	right_shape.distance = 0
	right_barrier.shape = right_shape

	left_barrier.rotation_degrees = 90
	right_barrier.rotation_degrees = 270

	left_barrier.position = Vector2(0, 0)
	right_barrier.position = Vector2(map_width, 0)
	
	left_barrier.disabled = false
	right_barrier.disabled = false

func start_lava() -> void:
	var tile_size := ground.tile_set.tile_size
	var map_width := chunk_width * tile_size.x
	var lava_height := 1000.0

	var lava_scene := LAVA_SCENE.instantiate()
	lava_scene.global_position = Vector2(chunk_spawn.global_position.x, chunk_spawn.global_position.y + 500)
	add_child(lava_scene)
	lava_scene.set_lava_size(map_width, lava_height)


func spawn_player() -> void:
	var player_scene := PLAYER_SCENE.instantiate()
	player_scene.global_position = player_spawn.global_position
	player_scene.game_won.connect(_game_won)
	add_child(player_scene)
	var camera := Camera2D.new()
	camera.zoom = Vector2(0.65, 0.65)
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 5.0
	player_scene.add_child(camera)
	camera.make_current()
	camera.reset_smoothing()

func _game_won(win: bool) -> void:
	var go_scene := GAME_OVER_SCENE.instantiate()
	
	go_scene.show_window(win)
	
	add_child(go_scene)
	
	$pauseLayer/overlay.hide()
	
	center_node(go_scene)

func center_node(node: Control) -> void:
	node.set_anchors_preset(Control.PRESET_CENTER)
	node.position = (get_viewport_rect().size - node.size) / 2.0
