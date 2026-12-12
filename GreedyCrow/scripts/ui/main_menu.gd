extends Control


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.



# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass



func _on_play_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/game.tscn")


func _on_quit_button_pressed() -> void:
	get_tree().quit()
	



func _on_settings_button_pressed() -> void:
	$menu_buttons.hide()
	$settingsMenu.open()


func _on_settings_menu_back_pressed() -> void:
	$menu_buttons.show()
	$menu_buttons/settingsButton.grab_focus()

func _on_credits_button_pressed() -> void:
	$menu_buttons.hide()
	$creditsMenu.open()


func _on_credits_menu_back_pressed() -> void:
	$menu_buttons.show()
	$menu_buttons/creditsButton.grab_focus()
