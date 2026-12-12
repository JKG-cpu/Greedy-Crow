class_name Ogre
extends CharacterBody2D

@export var speed: float = 230.0
@export var detection_distance: float = 300.0
@export var attacking_distance: float = 20.0

enum State { IDLE, CHASE, ATTACK, STUNNED }
var current_state: State = State.IDLE
var max_health: float = 200.0
var health: float

var player: Node2D = null
var can_act: bool = true

@onready var pivot: Node2D = $Pivot
@onready var anim: AnimatedSprite2D = $Pivot/AnimatedSprite2D
@onready var hurtbox: Hurtbox = $Pivot/HurtBox

func _ready() -> void:
	current_state = State.IDLE
	health = max_health
	hurtbox.hit_recieved.connect(_attacked)
	
	player = get_tree().get_first_node_in_group("Crow")

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += get_gravity().y * delta
	
	if current_state == State.STUNNED or player == null:
		player = get_tree().get_first_node_in_group("Crow")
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
			velocity.x = 0.0
		
		State.CHASE:
			var dir_x := signf(player.global_position.x - global_position.x)
			velocity.x = dir_x * speed
		
		State.ATTACK:
			velocity.x = 0.0
			attack_action()
		
		State.STUNNED:
			velocity = Vector2.ZERO
	
	move_and_slide()
	update_animation()

func update_animation() -> void:
	if velocity.x != 0:
		if velocity.x < 0:
			pivot.scale.x = -1
		elif velocity.x > 1:
			pivot.scale.x = 1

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

func _attacked(amount: float, _hitbox: Hitbox) -> void:
	health -= amount
	
	current_state = State.STUNNED
	
	if health <= 0:
		anim.play(&"Death")
		await get_tree().create_timer(5.0).timeout
		queue_free()
		return
	
	await get_tree().create_timer(0.4).timeout
	
	current_state = State.IDLE
