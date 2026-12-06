class_name MapChunk
extends TileMapLayer

# --- TileSet Settings ---
@export var terrain_set: int = 0
@export var default_terrain: int = 0
@export var high_height_terrain: int = 1

# --- Generation Settings ---
@export var vertical_gap: int = 4 # Amt of tiles between each platform, change depending on character jump
# TODO: Create func to randomize the amt and platforms per row based on size of map
@export var minimum_platform_width: int = 2
@export var maximum_platform_width: int = 5 
@export var platforms_per_row: int = 2

@onready var entities: Node2D = $Entities

func generate(width: int, height: int, current_height: int = 0) -> TileMapLayer:
	clear()
	
	var cells_by_terrain: Dictionary = {}
	
	var y: int = height - 1
	while y >= 0:
		var world_height := current_height + (height - y)
		var terrain_id := _pick_tile_for_height(world_height)
		
		if not cells_by_terrain.has(terrain_id):
			cells_by_terrain[terrain_id] = []
		
		for i in range(platforms_per_row):
			var plat_width := randi_range(minimum_platform_width, maximum_platform_width)
			var starting_x := randi_range(0, max(0, width - plat_width))
			
			for offset in range(plat_width):
				if not cells_by_terrain.has(terrain_id):
					var new_list: Array[Vector2i] = []
					cells_by_terrain[terrain_id] = new_list
				cells_by_terrain[terrain_id].append(Vector2i(starting_x + offset, y))
				
		y -= vertical_gap

	for terrain_id in cells_by_terrain:
		set_cells_terrain_connect(cells_by_terrain[terrain_id], terrain_set, terrain_id)
	
	return self

func _pick_tile_for_height(world_height: int) -> int:
	# TODO: Check world height to change stage
	# IE: if world_height > Y: return nxt_stage_terrain
	return default_terrain
