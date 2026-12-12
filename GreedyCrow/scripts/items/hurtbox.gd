class_name Hurtbox
extends Area2D

signal hit_recieved(damage: float, hitbox: Hitbox)

func _ready() -> void:
	area_entered.connect(_on_area_entered)

func _on_area_entered(area: Area2D) -> void:
	if area is Hitbox:
		hit_recieved.emit(area.damage, area)
		if area is Projectile:
			area.delete()
