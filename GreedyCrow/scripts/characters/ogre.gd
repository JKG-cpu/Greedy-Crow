class_name Ogre
extends CharacterBody2D

@export var speed: float = 250.0
@export var detection_distance: float = 300.0
@export var attacking_distance: float = 60.0

enum State { IDLE, CHASE, ATTACK, STUNNED }
var current_state: State = State.IDLE
var health: float = 200.0

var player: Node2D = null
var can_act: bool = true

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
	current_state = State.IDLE
	
	player = get_tree().get_first_node_in_group("Crow")

func _physics_process(_delta: float) -> void:
	if current_state == State.STUNNED or player == null:
		player = get_tree().get_first_node_in_group("Crow")
		velocity = Vector2.ZERO
		move_and_slide()
		update_animation()
		return
	
	# Check player distance
	var distance_to_player := global_position.distance_to(player.global_position)
	
	if current_state != State.ATTACK:
		if distance_to_player <= attacking_distance:
			current_state = State.ATTACK
		elif distance_to_player <= detection_distance:
			current_state = State.CHASE
		else:
			current_state = State.IDLE
	
	match current_state:
		State.IDLE:
			velocity = Vector2.ZERO
		
		State.CHASE:
			var direction := global_position.direction_to(player.global_position)
			velocity = direction * speed
		
		State.ATTACK:
			velocity = Vector2.ZERO
			attack_action()
	
	move_and_slide()
	update_animation()

func update_animation() -> void:
	if velocity.x != 0:
		anim.flip_h = velocity.x < 0

	match current_state:
		State.IDLE:
			anim.play(&"Idle")
		State.CHASE:
			anim.play(&"Walk")
		State.ATTACK:
			anim.play(&"Attack")
		State.STUNNED:
			anim.play(&"Hurt")

func attack_action() -> void:
	if not can_act:
		return

	can_act = false
	
	await get_tree().create_timer(1.2).timeout
	can_act = true
	if current_state == State.ATTACK:
		current_state = State.IDLE

func attacked(amount: int) -> void:
	health -= amount
	current_state = State.STUNNED
	
	await get_tree().create_timer(0.4).timeout
	
	if health <= 0:
		queue_free()
		return
	
	current_state = State.IDLE
