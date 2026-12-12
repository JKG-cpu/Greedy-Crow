class_name Phoenix
extends CharacterBody2D

@export var speed = 300.0

@export var attacking_distance_x: float = 5.0
@export var attacking_distance_y: float = 200.0
@export var detection_distance: float = 400.0
@export var idle_move_distance: float = 100.0

enum Direction { LEFT, RIGHT, UP, DOWN}
var last_move_direction: Direction = Direction.LEFT
var idle_target_position: Vector2 = Vector2.ZERO

enum State { IDLE, CHASE, ATTACK }
var current_state: State = State.IDLE
var max_health: float = 500.0
var health: float
var is_attacking: bool = false
var can_attack: bool = true
var attack_cd: float = 10.5

var can_act: bool = false

var player: Node2D = null

@onready var anim: AnimatedSprite2D = $Pivot/AnimatedSprite2D
@onready var attack_box: Area2D = $Pivot/AttackBox
@onready var hurt_box: Area2D = $Pivot/HurtBox

const ATTACK_SCENE = preload("res://scenes/characters/phoenix_attack.tscn")

func _ready() -> void:
	player = get_tree().get_first_node_in_group("Crow")
	
	hurt_box.hit_recieved.connect(_take_damage)
	
func _physics_process(delta: float) -> void:
	if not can_act:
		velocity = Vector2.ZERO
		return
	
	if player == null:
		player = get_tree().get_first_node_in_group("Crow")
		_idle(delta)
		return
	
	var distance_to_player = global_position.distance_to(player.global_position)
	
	if not is_attacking:
		if _check_distance() and can_attack:
			current_state = State.ATTACK
		elif distance_to_player <= detection_distance and can_attack:
			current_state = State.CHASE
		else:
			current_state = State.IDLE
	
	match current_state:
		State.IDLE:
			velocity = Vector2.ZERO
			_idle(delta)
		
		State.CHASE:
			var target_pos = Vector2(player.global_position.x, player.global_position.y - (attacking_distance_y * 0.5))
			var direction = global_position.direction_to(target_pos)
			velocity = direction * speed
			
		State.ATTACK:
			velocity = Vector2.ZERO
			_attack()
	
	_update_animation()
	move_and_slide()

func _check_distance() -> bool:
	var diff_x = abs(global_position.x - player.global_position.x)
	var diff_y = player.global_position.y - global_position.y
	
	return diff_x <= attacking_distance_x and diff_y > 0.0 and diff_y <= attacking_distance_y

func _update_animation() -> void:
	match current_state:
		State.IDLE:
			anim.play(&"Idle")
		
		State.CHASE:
			anim.play(&"Idle")
			
		State.ATTACK:
			# TODO: Create the Phoenix Attack Scene
			anim.play(&"Attack")

func _idle(_delta: float) -> void:
	if idle_target_position.is_equal_approx(global_position) or idle_target_position == Vector2.ZERO:
		var moves := Direction.values()
		moves.erase(last_move_direction)
		last_move_direction = moves.pick_random()
	
		await get_tree().create_timer(1).timeout
	
		match last_move_direction:
			Direction.LEFT:
				idle_target_position = Vector2(global_position.x - idle_move_distance, global_position.y)
			Direction.RIGHT:
				idle_target_position = Vector2(global_position.x + idle_move_distance, global_position.y)
			Direction.UP:
				idle_target_position = Vector2(global_position.x, global_position.y - idle_move_distance)
			Direction.DOWN:
				idle_target_position = Vector2(global_position.x, global_position.y + idle_move_distance)
	
	var distance_to_target = global_position.distance_to(idle_target_position)
	if distance_to_target > 1.0:
		velocity = global_position.direction_to(idle_target_position) * speed
	else:
		global_position = idle_target_position
		velocity = Vector2.ZERO

func _get_floor_point(starting_point: Vector2, max_distance: float = 200.0) -> Vector2:
	var target_point = starting_point + Vector2(0, max_distance)

	var space_state = get_world_2d().direct_space_state
	
	var query = PhysicsRayQueryParameters2D.create(starting_point, target_point)
	
	query.collision_mask = 1
	
	var result = space_state.intersect_ray(query)
	if result:
		return result.position
	
	return target_point

func _attack() -> void:
	if is_attacking and not can_attack:
		return
	
	is_attacking = true
	idle_target_position = Vector2.ZERO
	
	var beam_scene: Node2D = ATTACK_SCENE.instantiate()
	
	add_child(beam_scene)
	
	var box_shape: CollisionShape2D = attack_box.get_node("CollisionShape2D")
	var half_height: float = (box_shape.shape.size.y * box_shape.global_scale.y) / 2.0
	var beam_starting_point: Vector2 = box_shape.global_position - Vector2(0, half_height)
	var beam_ending_point: Vector2 = _get_floor_point(beam_starting_point)
	beam_scene.setup_points(beam_starting_point, beam_ending_point)
	
	await get_tree().create_timer(0.5).timeout
	
	current_state = State.IDLE
	is_attacking = false
	beam_scene.queue_free()
	
	can_attack = false
	await get_tree().create_timer(attack_cd).timeout
	can_attack = true

func _take_damage(amount: float, _area: Area2D) -> void:
	health -= amount
	
	if health <= 0:
		can_act = false
		velocity = Vector2.ZERO
		anim.play("Death")
		
		await get_tree().create_timer(10).timeout
		
		queue_free()
