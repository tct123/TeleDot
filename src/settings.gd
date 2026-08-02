extends Node
# TODO: Error handling

const PATH: String = "user://settings.cfg"

var font_size: int = 50
var scroll_speed: int = 4
var prompt_width: int = 65 ## Percentage of the screen.
var h_mirror: bool = false
var v_mirror: bool = true



func _ready() -> void:
	load_settings()


func load_settings() -> void:
	var config: ConfigFile = ConfigFile.new()
	if config.load(PATH) == OK:
		font_size = config.get_value("settings", "font_size", font_size)
		scroll_speed = config.get_value("settings", "scroll_speed", scroll_speed)
		prompt_width = config.get_value("settings", "prompt_width", prompt_width)
		h_mirror = config.get_value("settings", "h_mirror", h_mirror)
		v_mirror = config.get_value("settings", "v_mirror", v_mirror)


func save_settings() -> void:
	var config: ConfigFile = ConfigFile.new()
	config.set_value("settings", "font_size", font_size)
	config.set_value("settings", "scroll_speed", scroll_speed)
	config.set_value("settings", "prompt_width", prompt_width)
	config.set_value("settings", "h_mirror", h_mirror)
	config.set_value("settings", "v_mirror", v_mirror)
	var _err: int = config.save(PATH)
