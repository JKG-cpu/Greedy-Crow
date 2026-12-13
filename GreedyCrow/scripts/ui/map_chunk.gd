class_name MapChunk
extends TileMapLayer

# --- TileSet Settings ---
@export var source_id: int = 0
@export var top_row_y: int = 1

# --- Generation Settings ---
@export var vertical_gap: int = 2
@export var minimum_platform_width: int = 4
@export var maximum_platform_width: int = 8
@export var required_empty_space: int = 1
@export var platform_height: int = 2
@export var platforms_per_row: int = 2

@onready var entities: Node2D = $Entities
var rng := RandomNumberGenerator.new()
var spawn_points: Dictionary[Vector2i, SpawnTypes] = {}
enum SpawnTypes { MACHINE, ENEMY, CHEST, COINS, NONE }
var spawn_rates: Array[Dictionary] = [
	{"item": SpawnTypes.NONE, "weight": 50.0},
	{"item": SpawnTypes.COINS, "weight": 20.0},
	{"item": SpawnTypes.CHEST, "weight": 10.0},
	{"item": SpawnTypes.ENEMY, "weight": 20.0},
	#{"item": SpawnTypes.MACHINE, "weight": 10.0}
]

var enemies: Array[PackedScene] = [
	preload("res://scenes/characters/ogre.tscn"),
	preload("res://scenes/characters/egg.tscn")
]

# Generation
func generate(width: int, height: int) -> TileMapLayer:
	clear()
	spawn_points.clear()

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
			var platform_has_entity := false

			for x_offset in range(plat_width):
				for y_offset in range(platform_height):
					var cell_pos := Vector2i(starting_x + x_offset, y + y_offset)
					var atlas_coords := _get_platform_atlas_coords(x_offset, plat_width, y_offset)
					set_cell(cell_pos, source_id, atlas_coords)

					if y_offset == 0:
						var chosen := _get_spawn_tag(x_offset, plat_width, platform_has_entity)
						spawn_points[cell_pos] = chosen
						if chosen == SpawnTypes.ENEMY:
							platform_has_entity = true

		y -= vertical_gap
		var amts := _randomize_platform_amount(width)
		minimum_platform_width = amts.x
		maximum_platform_width = amts.y

	return self

# Platforms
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
	var available_width := width / platforms_per_row

	var max_width := available_width - required_empty_space

	max_width = clampi(max_width, minimum_platform_width, maximum_platform_width)

	var min_width := randi_range(
		minimum_platform_width,
		max_width
	)

	return Vector2i(min_width, max_width)

# Spawning
func _get_spawn_tag(x_idx: int, total_width: int, has_entity: bool) -> SpawnTypes:
	if x_idx == 0 or x_idx == total_width - 1:
		return SpawnTypes.NONE
	
	var total_weight := 0.0
	for rate in spawn_rates:
		if has_entity and rate["item"] == SpawnTypes.ENEMY:
			continue
		total_weight += rate["weight"]

	var roll := rng.randf_range(0.0, total_weight)
	var cumulative := 0.0

	for rate in spawn_rates:
		if has_entity and rate["item"] == SpawnTypes.ENEMY:
			continue
		cumulative += rate["weight"]
		if roll <= cumulative:
			return rate["item"]

	return SpawnTypes.NONE

func spawn_objects() -> void:
	for cell_pos in spawn_points:
		var spawn_type := spawn_points[cell_pos]
		if spawn_type == SpawnTypes.NONE:
			continue

		var instance: Node2D = null

		match spawn_type:
			SpawnTypes.ENEMY:
				var enemy_scene: PackedScene = enemies.pick_random()
				instance = enemy_scene.instantiate()

			SpawnTypes.COINS:
				instance = preload("res://scenes/items/coin.tscn").instantiate()

		if instance:
			var spawn_cell := cell_pos + Vector2i(0, -1)
			instance.position = map_to_local(spawn_cell)
			entities.add_child(instance)
