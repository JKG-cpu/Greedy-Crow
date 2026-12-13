extends Control

signal back_pressed

@onready var volume_slider: HSlider = $Panel/Content/volumerow/volumeSlider
@onready var value_label: Label = $Panel/Content/volumerow/valueLabel
@onready var fullscreen_toggle: CheckButton = $Panel/Content/fullscreenRow/fullscreenToggle
@onready var back_button: Button = $Panel/backButton


func _ready() -> void:
	volume_slider.value_changed.connect(_on_volume_changed)
	fullscreen_toggle.toggled.connect(_on_fullscreen_toggled)
	back_button.pressed.connect(_on_back_pressed)

func toggle_pause() -> void:
	var is_paused = !get_tree().paused
	get_tree().paused = is_paused
	visible = is_paused

func open() -> void:
	volume_slider.set_value_no_signal(SettingsManager.volume)
	value_label.text = "%d%%" % int(SettingsManager.volume)
	fullscreen_toggle.set_pressed_no_signal(SettingsManager.fullscreen)

	show()
	volume_slider.grab_focus()
	
	toggle_pause()

func _on_volume_changed(value: float) -> void:
	SettingsManager.set_volume(value)
	value_label.text = "%d%%" % int(value)


func _on_fullscreen_toggled(enabled: bool) -> void:
	SettingsManager.set_fullscreen(enabled)


func _on_back_pressed() -> void:
	SettingsManager.save_settings()
	hide()
	back_pressed.emit()
	
	toggle_pause()


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		
		if visible:
			_on_back_pressed()
		else:
			open()
