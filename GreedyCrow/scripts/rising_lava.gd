extends Area2D

var tile_size: float = 32.0
var current_lava_speed: float = 1.0 * tile_size
var lava_increase_speed: float = 1.5

@onready var color_rect = $ColorRect
@onready var sprite = $Sprite2D
@onready var collision_shape = $CollisionShape2D

func increase_lava_speed() -> void:
	current_lava_speed += lava_increase_speed

func decrease_lava_speed() -> void:
	current_lava_speed -= lava_increase_speed

func _ready() -> void:
	area_entered.connect(_on_area_entered)

func _physics_process(delta: float) -> void:	
	position.y -= current_lava_speed * delta

func _on_area_entered(area: Area2D) -> void:
	if area is Hurtbox:
		area.hit_recieved.emit(10000000, null) # Insta Kill

func set_lava_size(width: float, height: float) -> void:
	if color_rect:
		color_rect.position = Vector2.ZERO
		color_rect.size = Vector2(width, height)

	if sprite and sprite.texture:
		var tex_size = sprite.texture.get_size()
		sprite.centered = false
		sprite.position = Vector2.ZERO
		sprite.scale.x = width / tex_size.x

	if collision_shape and collision_shape.shape is RectangleShape2D:
		var rect_shape = collision_shape.shape as RectangleShape2D
		rect_shape.size = Vector2(width, height)
		collision_shape.position = Vector2(width * 0.5, height * 0.5)
