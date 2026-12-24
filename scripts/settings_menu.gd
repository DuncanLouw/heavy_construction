extends VBoxContainer

signal closed

@onready var sensitivity_slider: HSlider = %SensitivitySlider
@onready var sensitivity_value: Label = %SensitivityValue
@onready var tilt_slider: HSlider = %TiltSlider
@onready var tilt_value: Label = %TiltValue
@onready var save_settings_button: Button = %SaveSettingsButton


func open() -> void:
	sensitivity_slider.value = GameSettings.mouse_sensitivity
	tilt_slider.value = GameSettings.pitch_limit_degrees
	_update_labels()
	show()


func _on_sensitivity_slider_value_changed(_value: float) -> void:
	_update_labels()


func _on_tilt_slider_value_changed(_value: float) -> void:
	_update_labels()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("escape") and visible:
		_on_back_button_pressed()
		get_viewport().set_input_as_handled()

func _on_back_button_pressed() -> void:
	hide()
	closed.emit()


func _on_save_settings_button_pressed() -> void:
	GameSettings.mouse_sensitivity = sensitivity_slider.value
	GameSettings.pitch_limit_degrees = tilt_slider.value
	GameSettings.save_settings()
	save_settings_button.text = "Saved!"


func _update_labels() -> void:
	sensitivity_value.text = "%.1f" % sensitivity_slider.value
	tilt_value.text = "%d°" % tilt_slider.value
	save_settings_button.text = "Save"
