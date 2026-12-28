extends CanvasLayer
class_name GameOverUI

@onready var reason_label :Label = $ColorRect/MarginContainer/VBoxContainer/Label2

func _ready() -> void:
	hide()
	
func display_with_condition(last_end_condition:EndConditionCard, params: Dictionary, side_won: Piece.SIDE) -> void:
	display(last_end_condition.get_end_message(side_won, params))

func display(reason_text: String) -> void:
	show()
	reason_label.text = reason_text


func _on_game_end_button_pressed() -> void:
	get_tree().change_scene_to_file("res://srcs/scenes/menus/networking_lobby/MultiplayerList.tscn")
