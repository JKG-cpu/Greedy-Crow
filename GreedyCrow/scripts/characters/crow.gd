extends CharacterBody2D


signal coin_collected(total: int)
signal game_won(yes: bool)

@export var speed: float = 250.0
@export var jump: float = 450.0
var max_health: float = 100.0
var health: float
var has_jumped: bool = false
var can_act: bool = true
var coins: int = 0
var tile_size: int = 16
var winning_level: int = 200
var current_level: int = 0 # Calculate for tiles
var start_y: float = 0.0

@onready var anim: AnimatedSprite2D = $Pivot/AnimatedSprite2D
@onready var pivot: Node2D = $Pivot
@onready var hurtbox: Hurtbox = $Pivot/HurtBox
@onready var projectile_area: Area2D = $Pivot/Projectile

@onready var projectile_scene: PackedScene = preload("res://scenes/items/projectile.tscn")

enum State { IDLE, WALK, JUMP, SHOOT }
var current_state: State = State.IDLE

func _ready() -> void:
	health = max_health
	start_y = global_position.y
	hurtbox.hit_recieved.connect(_take_damage)
	projectile_area.disable_mode = CollisionObject2D.DISABLE_MODE_KEEP_ACTIVE

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

	if not can_act:
		velocity.x = 0.0
		move_and_slide()
		return

	if Input.is_action_just_pressed("player_jump") and is_on_floor():
		velocity.y = -jump

	var direction := Input.get_axis("player_left", "player_right")
	if direction:
		velocity.x = direction * speed
		
		if direction < 0:
			pivot.scale.x = -1
		elif direction > 0:
			pivot.scale.x = 1
		
	else:
		velocity.x = move_toward(velocity.x, 0, speed)

	move_and_slide()

	if Input.is_action_just_pressed(&"player_shoot"):
		shoot()
		current_state = State.SHOOT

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
		State.SHOOT:
			anim.play(&"Shoot")

	calc_current_level()

func _take_damage(dmg: float, _hitbox: Hitbox) -> void:
	health -= dmg
	
	
	if health <= 0:
		can_act = false
		game_won.emit(false)
		anim.play(&"Death")
		
		await get_tree().create_timer(10.0).timeout
		
		queue_free()


func shoot() -> void:
	var spawn_pos: Vector2 = global_position
	var aim_dir: Vector2 = spawn_pos.direction_to(get_global_mouse_position())
	if aim_dir.is_zero_approx():
		aim_dir = Vector2.RIGHT

	var projectile := projectile_scene.instantiate()
	get_tree().current_scene.add_child(projectile)
	projectile.launch(spawn_pos, aim_dir)
	
	
func collect_coin() -> void:
	if not can_act:
		return
	coins += 1
	coin_collected.emit(coins)

func calc_current_level() -> void:
	if not can_act:
		return
		
	var distance_climbed: float = start_y - global_position.y
	current_level = int(distance_climbed / tile_size)
	
	if current_level >= winning_level:
		can_act = false
		game_won.emit(true)
