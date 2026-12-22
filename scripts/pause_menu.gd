extends CanvasLayer

@onready var setting_menu: VBoxContainer = $Background/CenterContainer/SettingsMenu
@onready var main_buttons: VBoxContainer = $Background/CenterContainer/MainButtons

func _ready() -> void:
	hide()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("escape"):
		if visible and not setting_menu.visible:
			resume()
		else:
			pause()


func pause() -> void:
	show()
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func resume() -> void:
	hide()
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func settings() -> void:
	main_buttons.hide()
	setting_menu.show()


func _on_settings_menu_closed() -> void:
	main_buttons.show()


func quit() -> void:
	get_tree().quit()
