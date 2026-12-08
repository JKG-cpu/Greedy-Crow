class_name MapChunk
extends TileMapLayer


# --- TileSet Settings ---
@export var source_id: int = 0
@export var top_row_y: int = 1


# --- Generation Settings ---
@export var vertical_gap: int = 4 # Amt of tiles between each platform, change depending on character jump
@export var minimum_platform_width: int = 2
@export var maximum_platform_width: int = 5 
@export var required_empty_space: int = 5 # Tile amount of empty space needed
@export var platform_height: int = 2 # How many layers per platform
@export var platforms_per_row: int = 2


@onready var entities: Node2D = $Entities
var rng := RandomNumberGenerator.new()
var spawn_points: Dictionary[Vector2i, SpawnTypes] = {}
enum SpawnTypes { MACHINE, ENEMY, CHEST, COINS, NONE }
var spawn_rates: Array[Dictionary] = [
	{"item": SpawnTypes.NONE, "weight": 40.0},
	{"item": SpawnTypes.COINS, "weight": 20.0},
	{"item": SpawnTypes.CHEST, "weight": 10.0},
	{"item": SpawnTypes.ENEMY, "weight": 20.0},
	{"item": SpawnTypes.MACHINE, "weight": 10.0}
]


func generate(width: int, height: int, _current_height: int = 0) -> TileMapLayer:
	# Use _current_height layer for stage changing (when player_pos.y > _current_height)
	
	clear()
	
	var y: int = height - 1
	while y >= 0:
		var lane_width: int = width / platforms_per_row
		
		for i in range(platforms_per_row):
			var lane_start: int = i * lane_width
			
			var lane_end: int = lane_start + lane_width - (1 if i < platforms_per_row - 1 else 0)
			var available_width: int = lane_end - lane_start
			
			if available_width < minimum_platform_width:
				continue
			
			var max_w: int = min(maximum_platform_width, available_width) 
			var plat_width := randi_range(minimum_platform_width, max_w)
			var starting_x := randi_range(lane_start, lane_end - plat_width)
			
			for x_offset in range(plat_width):
				for y_offset in range(platform_height):
					var cell_pos := Vector2i(starting_x + x_offset, y + y_offset)
					var atlas_coords := _get_platform_atlas_coords(x_offset, plat_width, y_offset)
					set_cell(cell_pos, source_id, atlas_coords)
				
					if y_offset == 0:
						spawn_points[cell_pos] = _get_spawn_tag(x_offset, plat_width)
		
		y -= vertical_gap
		var amts := _randomize_platform_amount(width)
		minimum_platform_width = amts.x
		maximum_platform_width = amts.y
	
	return self


func _get_platform_atlas_coords(x_idx: int, total_w: int, y_idx: int) -> Vector2i:
	var atlas_x: int = 1
	if x_idx == 0:
		atlas_x = 0
	
	elif x_idx == total_w - 1:
		atlas_x = 2
	
	else:
		atlas_x = 1
	
	var atlas_y: int = top_row_y
	if y_idx == 0:
		atlas_y = top_row_y
	
	else:
		atlas_y = top_row_y + 1
	
	return Vector2i(atlas_x, atlas_y)


func _randomize_platform_amount(width: int) -> Vector2i:
	return Vector2i(2, randi_range(4, width - required_empty_space))


func _get_spawn_tag(x_idx: int, total_width: int) -> SpawnTypes:
	var total_weight := 0.0
	for rate in spawn_rates:
		total_weight += rate["weight"]

	var roll := rng.randf_range(0.0, total_weight)
	var cumulative := 0.0

	for rate in spawn_rates:
		cumulative += rate["weight"]
		if roll <= cumulative:
			return rate["item"]

	return spawn_rates[-1]["item"]


func spawn_objects() -> void:
	for cell_pos in spawn_points:
		var spawn_type := spawn_points[cell_pos]
		
		# INFO: Wait for Coins + Enemies are created before testing
		# Iterate through each part time to spawn
