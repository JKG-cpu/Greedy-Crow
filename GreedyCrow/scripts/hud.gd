extends CanvasLayer

@onready var health_bar: ProgressBar = $Control/healthPanel/healthBar
@onready var height_label: Label = $Control/HeightPanel/heightLabel
@onready var coin_label: Label = $Control/coinPanel/coinLabel
@onready var pause_button: Button = $Control/Button
@export var pause_menu: Control

var is_paused_by_hud := false
var tracked_player: Node2D
var start_y: float = 0.0
var best_height_px: float = 0.0

func _process(_delta: float) -> void:
	var crow := get_tree().get_first_node_in_group("Crow") as Node2D
	if not is_instance_valid(crow):
		return 
	if tracked_player != crow:
		tracked_player = crow
		start_y = crow.global_position.y
		best_height_px = 0.0
	health_bar.max_value = float(crow.get("max_health"))
	health_bar.value = clampf(float(crow.get("health")), 0.0, health_bar.max_value)
	coin_label.text = str(crow.get("coins"))
	best_height_px = maxf(best_height_px, start_y - crow.global_position.y)
	height_label.text = "%d tiles" % floori(best_height_px / 16.0)


func _ready() -> void:
	pause_button.pressed.connect(pause_menu.open)
