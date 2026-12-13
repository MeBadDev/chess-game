extends CanvasLayer
class_name GameOverUI

@onready var reason_label :Label = $ColorRect/MarginContainer/VBoxContainer/Label2

func display(ended_because: GameProgress.PROGRESS) -> void:
	show()
	reason_label.text = GameProgress.READABLE_STRINGS[ended_because]
