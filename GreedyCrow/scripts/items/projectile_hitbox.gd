class_name Projectile
extends Hitbox

func delete() -> void:
	if owner:
		owner.queue_free()
	else:
		print("No owner for this current projectile!!!")
