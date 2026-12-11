extends Node2D

const MAP_CHUNK_SCENE: PackedScene = preload("res://scenes/map_chunk.tscn")
const LAVA_SCENE: PackedScene = preload("res://scenes/rising_lava.tscn")

@export var chunk_width: int = 40 # X Map Size
@export var chunk_height: int = 32 # Y Map Size

var highest_y_pixel: float = 0.0
var total_tiles_generated: int = 0

func _ready() -> void:
	#spawn_next_chunk()
	start_lava()
	
func spawn_next_chunk() -> TileMapLayer:
	var new_chunk: MapChunk = MAP_CHUNK_SCENE.instantiate()
		
	add_child(new_chunk)
	
	var layer: TileMapLayer = new_chunk.generate(chunk_width, chunk_height, total_tiles_generated)
	new_chunk.spawn_objects()
	
	var tile_pixel_height: int = layer.tile_set.tile_size.y
	var chunk_pixel_height: float = chunk_height * tile_pixel_height
	
	highest_y_pixel -= chunk_pixel_height
	layer.position = Vector2(0, highest_y_pixel)
	
	total_tiles_generated += chunk_height
	return layer

func start_lava() -> void:
	var lava_scene = LAVA_SCENE.instantiate()
	
	add_child(lava_scene)

	lava_scene.global_position = Vector2(100, 100)
