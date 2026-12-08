extends CharacterBody2D


@export var speed: float = 300.0
@export var jump: float = 450.0
var health: float = 100.0
var has_jumped: bool = false

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D

enum State { IDLE, WALK, JUMP }
var current_state: State = State.IDLE

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

	if Input.is_action_just_pressed("player_jump") and is_on_floor():
		velocity.y = -jump

	var direction := Input.get_axis("player_left", "player_right")
	if direction:
		velocity.x = direction * speed
		anim.flip_h = direction < 0
	else:
		velocity.x = move_toward(velocity.x, 0, speed)

	move_and_slide()

	if not is_on_floor():
		current_state = State.JUMP
	elif direction != 0:
		current_state = State.WALK
	else:
		current_state = State.IDLE

	match current_state:
		State.IDLE:
			anim.play(&"Idle")
		State.WALK:
			anim.play(&"Walk")
		State.JUMP:
			anim.play(&"Jump")


func take_damage(amt: float) -> void:
	health -= amt
	
	# INFO: Restart game signal
	if health <= 0:
		pass
