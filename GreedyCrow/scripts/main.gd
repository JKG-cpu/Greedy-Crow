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

@export var chunk_width: int = 800 # X Map Size
@export var chunk_height: int = 250 # Y Map Size

@onready var player_spawn: CollisionShape2D = $Spawn/Player
@onready var chunk_spawn: CollisionShape2D = $Spawn/Chunk

var highest_y_pixel: float = 0.0

func _ready() -> void:
	spawn_next_chunk()
	start_lava()
	spawn_player()
	
func spawn_next_chunk() -> TileMapLayer:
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

func start_lava() -> void:
	var lava_scene = LAVA_SCENE.instantiate()
	lava_scene.global_position = Vector2(chunk_spawn.global_position.x, chunk_spawn.global_position.y + 500)
	add_child(lava_scene)

func spawn_player() -> void:
	var player_scene := PLAYER_SCENE.instantiate()
	
	player_scene.global_position = player_spawn.global_position
	
	add_child(player_scene)
	
	var camera = Camera2D.new()
	
	player_scene.add_child(camera)
