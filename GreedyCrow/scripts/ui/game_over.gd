extends Control

func show_window(win: bool = false) -> void:
	var text: String = "Congrats! You won!"
	
	if win == false:
		text = "Aww, you lost!"
	
	$NinePatchRect/MarginContainer/VSplitContainer/Label.text = text

func _on_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main.tscn")
