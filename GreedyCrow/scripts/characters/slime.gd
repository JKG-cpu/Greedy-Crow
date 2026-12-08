class_name Slime
extends CharacterBody2D

@export var speed: float = 350.0
@export var jump: float = 600.0
@export var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")

@export var detection_distance: float = 300.0
@export var attacking_distance: float = 120.0
var target_x: float = 0.0

enum State { IDLE, CHASE, WINDUP, JUMPING, COOLDOWN, STUNNED }
var current_state: State = State.IDLE
var health: float = 50.0

var player: Node2D = null

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
	player = get_tree().get_first_node_in_group("Crow")

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += gravity * delta

	if player == null:
		velocity.x = 0.0
		move_and_slide()
		return

	var distance_to_player := global_position.distance_to(player.global_position)

	match current_state:
		State.IDLE:
			velocity.x = 0.0
			if distance_to_player <= detection_distance:
				current_state = State.CHASE

		State.CHASE:
			var dir_x := signf(player.global_position.x - global_position.x)
			velocity.x = dir_x * speed
			
			if distance_to_player <= attacking_distance and is_on_floor():
				start_jump_windup()
			elif distance_to_player > detection_distance:
				current_state = State.IDLE

		State.WINDUP:
			velocity.x = 0.0

		State.JUMPING:
			if abs(target_x - global_position.x) <= 5.0:
				velocity.x = 0.0
			
			if is_on_floor() and velocity.y >= 0.0:
				velocity.x = 0.0
				start_cooldown()

		State.COOLDOWN:
			velocity.x = 0.0

		State.STUNNED:
			velocity.x = 0.0

	move_and_slide()
	update_animation()

func start_jump_windup() -> void:
	current_state = State.WINDUP
	await get_tree().create_timer(0.4).timeout
	
	if current_state != State.WINDUP or player == null:
		return
		
	current_state = State.JUMPING
	
	target_x = player.global_position.x
	
	velocity.y = -jump

	var airtime := (2.0 * jump) / gravity
	var distance_x := target_x - global_position.x
	velocity.x = distance_x / airtime

func start_cooldown() -> void:
	current_state = State.COOLDOWN
	await get_tree().create_timer(1.0).timeout
	if current_state == State.COOLDOWN:
		current_state = State.IDLE

func update_animation() -> void:
	if velocity.x != 0:
		anim.flip_h = velocity.x < 0

	match current_state:
		State.IDLE, State.COOLDOWN:
			anim.play(&"Idle")
		State.CHASE:
			anim.play(&"Walk")
		State.WINDUP, State.JUMPING:
			anim.play(&"Attack")
		State.STUNNED:
			anim.play(&"Hurt")

func attacked(amount: int) -> void:
	health -= amount
	current_state = State.STUNNED
	
	await get_tree().create_timer(0.4).timeout
	
	if health <= 0:
		queue_free()
		return
	
	current_state = State.IDLE
