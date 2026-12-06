extends Node2D

const MAP_CHUNK_SCENE: PackedScene = preload("res://scenes/map_chunk.tscn")

@export var chunk_width: int = 16 # X Map Size
@export var chunk_height: int = 32 # Y Map Size

var highest_y_pixel: float = 0.0
var total_tiles_climbed: int = 0

func _ready() -> void:
	# TEST: Spawning Chunks on top of eachother
	# Spawn First chunk
	spawn_next_chunk()
	
	# Spawn second chunk
	spawn_next_chunk()
	
func spawn_next_chunk() -> TileMapLayer:
	var new_chunk: MapChunk = MAP_CHUNK_SCENE.instantiate()
	
	add_child(new_chunk)
	
	var layer: TileMapLayer = new_chunk.generate(chunk_width, chunk_height, total_tiles_climbed)
	
	var tile_pixel_height: int = layer.tile_set.tile_size.y
	var chunk_pixel_height: float = chunk_height * tile_pixel_height
	
	highest_y_pixel -= chunk_pixel_height
	layer.position = Vector2(0, highest_y_pixel)
	
	total_tiles_climbed += chunk_height
	return layer
