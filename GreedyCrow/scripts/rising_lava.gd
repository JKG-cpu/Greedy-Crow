extends Area2D

var tile_size: float = 32.0
var current_lava_speed: float = 1.0 * tile_size
var lava_increase_speed: float = 1.5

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
