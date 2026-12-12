class_name Coin
extends CharacterBody2D
var collected := false

func _ready() -> void:
	$pickupArea.area_entered.connect(_on_pickup_area_entered)

func _on_pickup_area_entered(area: Area2D) -> void:
	if collected:
		return
	# Actual scene hierarchy: Crow/Pivot/HurtBox
	var crow := area.get_parent().get_parent()
	if not crow.is_in_group("Crow") or not crow.has_method("collect_coin"):
		return
	if not crow.get("can_act"):
		return
	collected = true
	crow.call("collect_coin")
	queue_free()


func _on_pickup_area_area_entered(area: Area2D) -> void:
	pass # Replace with function body.
