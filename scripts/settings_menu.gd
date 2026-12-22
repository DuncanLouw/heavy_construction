extends VBoxContainer

signal closed

@onready var sensitivity_slider: HSlider = %SensitivitySlider
@onready var sensitivity_value: Label = %SensitivityValue
@onready var tilt_slider: HSlider = %TiltSlider
@onready var tilt_value: Label = %TiltValue


func _ready() -> void:
	sensitivity_slider.value = GameSettings.mouse_sensitivity
	tilt_slider.value = GameSettings.pitch_limit_degrees
	_update_labels()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("escape") and visible:
		_on_back_button_pressed()
		get_viewport().set_input_as_handled()


func _on_sensitivity_slider_value_changed(value: float) -> void:
	GameSettings.mouse_sensitivity = value
	_update_labels()


func _on_tilt_slider_value_changed(value: float) -> void:
	GameSettings.pitch_limit_degrees = value
	_update_labels()


func _on_back_button_pressed() -> void:
	GameSettings.save_settings()
	hide()
	closed.emit()


func _update_labels() -> void:
	sensitivity_value.text = "%.1f" % GameSettings.mouse_sensitivity
	tilt_value.text = "%d°" % GameSettings.pitch_limit_degrees
