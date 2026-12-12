class_name PhoenixAttack
extends Node2D

@onready var beam: Sprite2D = $Beam
@onready var blast: Sprite2D = $Blast
@onready var collision_box: CollisionShape2D = $Hitbox/CollisionShape2D

@export var scale_x: float = 20

func _ready() -> void:
	var current_width = beam.region_rect.size.x if beam.region_enabled else beam.get_width()
	beam.scale.x = scale_x / current_width
	blast.scale.x = scale_x / current_width

	collision_box.shape = collision_box.shape.duplicate()
	collision_box.shape.size = Vector2(5.0, collision_box.shape.size.y)

func setup_points(beam_starting_point: Vector2, blast_ending_point: Vector2) -> void:
	var blast_raw_h = blast.region_rect.size.y if blast.region_enabled else blast.texture.get_height()
	var blast_final_h = blast_raw_h * blast.scale.y

	blast.global_position = blast_ending_point - Vector2(0, blast_final_h / 2.0)

	var beam_raw_h = beam.region_rect.size.y if beam.region_enabled else beam.texture.get_height()
	var beam_target_h = max(1.0, (blast_ending_point.y - blast_final_h) - beam_starting_point.y)
	beam.scale.y = beam_target_h / beam_raw_h
	beam.global_position = beam_starting_point + Vector2(0, beam_target_h / 2.0)

	$Hitbox.position = Vector2.ZERO
	$Hitbox.scale = Vector2.ONE
	collision_box.scale = Vector2.ONE

	var total_height = abs(blast_ending_point.y - beam_starting_point.y)
	collision_box.shape.size = Vector2(scale_x, total_height)
	collision_box.global_position = (beam_starting_point + blast_ending_point) / 2.0
