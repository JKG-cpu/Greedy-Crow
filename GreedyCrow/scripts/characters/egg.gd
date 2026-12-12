class_name PhoenixEgg
extends CharacterBody2D

@export var hatching_distance: float = 150.0
var player_seen: bool = false
@export var max_health: float = 50.0
var health: float

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision_hitbox: CollisionShape2D = $CollisionShape2D
@onready var hurt_box: Area2D = $HurtBox

var player: Node2D = null

@onready var phoenix_scene: PackedScene = preload("res://scenes/characters/phoenix.tscn")

# Start hatching the egg when the player gets to close
# Disable hitbox on final frame of hatching + Spawn Phoenix

func _ready() -> void:
	hurt_box.hit_recieved.connect(_take_damage)
	
	anim.play(&"Idle")
	
	player = get_tree().get_first_node_in_group("Crow")
	
	health = max_health

func _physics_process(_delta: float) -> void:
	if player == null:
		player = get_tree().get_first_node_in_group("Crow")
		return

	var distance_to_player = global_position.distance_to(player.global_position)

	if distance_to_player <= hatching_distance:
		player_seen = true
	
	if player_seen and not anim.animation == "Hatching":
		anim.play(&"Hatching")
		anim.animation_finished.connect(_spawn_phoenix)

func _spawn_phoenix() -> void:
	collision_hitbox.disabled = true
	
	var scene := phoenix_scene.instantiate()
	get_parent().add_child(scene)
	
	scene.global_position = global_position
	
	queue_free()

func _take_damage(amount: float, _area: Area2D) -> void:
	health -= amount
	
	if health <= 0:
		if anim.animation == "Death":
			return
		anim.play(&"Death")
		anim.animation_finished.connect(queue_free)
