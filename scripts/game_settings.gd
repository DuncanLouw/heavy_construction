extends Node

const SAVE_PATH := "user://settings.cfg"

var mouse_sensitivity := 1.0
var pitch_limit_degrees := 100.0


func _ready() -> void:
	load_settings()


func save_settings() -> void:
	var config := ConfigFile.new()
	config.set_value("camera", "mouse_sensitivity", mouse_sensitivity)
	config.set_value("camera", "pitch_limit_degrees", pitch_limit_degrees)
	config.save(SAVE_PATH)


func load_settings() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK:
		return
	mouse_sensitivity = config.get_value("camera", "mouse_sensitivity", mouse_sensitivity)
	pitch_limit_degrees = config.get_value("camera", "pitch_limit_degrees", pitch_limit_degrees)
