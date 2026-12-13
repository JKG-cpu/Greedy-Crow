extends Control


func _ready() -> void:
	center_node($settingsMenu)
	center_node($creditsMenu)

func center_node(node: Control) -> void:
	node.set_anchors_preset(Control.PRESET_LEFT_WIDE)
	node.position = (get_viewport_rect().size - node.size) / 2.0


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
