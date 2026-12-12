extends Node

const SAVE_PATH := "user://settings.cfg"
const DEFAULT_VOLUME := 80.0
const DEFAULT_FULLSCREEN := false
const MIN_LINEAR_VOLUME := 0.0001

var volume: float = DEFAULT_VOLUME
var fullscreen: bool = DEFAULT_FULLSCREEN


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	load_settings()
	set_volume(volume)

	if not OS.has_feature("web"):
		set_fullscreen(fullscreen)


func set_volume(value: float) -> void:
	volume = clampf(value, 0.0, 100.0)
	var bus_index := AudioServer.get_bus_index("Master")

	if bus_index == -1:
		push_warning("Master audio bus not found.")
		return

	AudioServer.set_bus_mute(bus_index, is_zero_approx(volume))
	AudioServer.set_bus_volume_db(bus_index, linear_to_db(maxf(volume / 100.0, MIN_LINEAR_VOLUME)))


func set_fullscreen(enabled: bool) -> void:
	var target_mode := (
		DisplayServer.WINDOW_MODE_FULLSCREEN if enabled
		else DisplayServer.WINDOW_MODE_WINDOWED
	)
	DisplayServer.window_set_mode(target_mode)

	var current_mode := DisplayServer.window_get_mode()
	fullscreen = current_mode in [
		DisplayServer.WINDOW_MODE_FULLSCREEN,
		DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN,
	]


func save_settings() -> void:
	var config := ConfigFile.new()
	config.set_value("audio", "volume", volume)
	config.set_value("display", "fullscreen", fullscreen)

	var err := config.save(SAVE_PATH)
	if err != OK:
		push_error("Failed to save settings to '%s': %s" % [SAVE_PATH, error_string(err)])


func load_settings() -> void:
	var config := ConfigFile.new()
	var err := config.load(SAVE_PATH)

	if err == ERR_FILE_NOT_FOUND:
		return
	if err != OK:
		push_warning("Failed to load settings from '%s': %s" % [SAVE_PATH, error_string(err)])
		return

	volume = config.get_value("audio", "volume", DEFAULT_VOLUME) as float
	fullscreen = config.get_value("display", "fullscreen", DEFAULT_FULLSCREEN) as bool
