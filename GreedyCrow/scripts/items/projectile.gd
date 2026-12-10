extends CharacterBody2D

@onready var pivot: Node2D = $Pivot
@onready var collision_shape: CollisionShape2D = $CollisionShape2D

@export var speed: float = 500.0
var direction: Vector2 = Vector2.RIGHT

func launch(initial_position: Vector2, target_direction: Vector2) -> void:
	for child in get_children():
		if child is VisibleOnScreenNotifier2D:
			child.screen_exited.connect(_on_screen_exited)
			break
	
	global_position = initial_position
	direction = target_direction.normalized()
	rotation = direction.angle()
	collision_shape.disabled = true

func _physics_process(delta: float) -> void:
	global_position += direction * speed * delta
	
	rotation += 25

func _on_screen_exited() -> void:
	queue_free()
