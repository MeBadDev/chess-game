@tool
extends EditorPlugin

var action_name := &"check_scripts"

func _enter_tree() -> void:
	# Initialization of the plugin goes here.
	InputMap.add_action(action_name)
	var event_space := InputEventKey.new()
	event_space.ctrl_pressed = true
	event_space.physical_keycode = KEY_B
	InputMap.action_add_event(action_name, event_space)

func _exit_tree() -> void:
	# Clean-up of the plugin goes here.
	InputMap.erase_action(action_name)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed(action_name):
		_start_scene()

func _start_scene() -> void:
	EditorInterface.play_custom_scene("res://load_all_scripts.tscn")
