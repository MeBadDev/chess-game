@tool
extends Control
class_name VisualCard

@export var card :Card




@onready var card_title_label:Label = $Visual/BackSide/MarginContainer/VBoxContainer/Label
@onready var card_description_label :Label = $Visual/BackSide/MarginContainer/VBoxContainer/MarginContainer/Panel/Label2


func _get_configuration_warnings() -> PackedStringArray:
	var warnings :PackedStringArray = []
	if not card:
		warnings.append("`card` is not assigned!")
	return warnings

func _ready() -> void:
	card.changed.connect(_update)

	_update()

func _update() -> void:
	if not is_node_ready():
		return
	
	card_title_label.text = card.name
	card_description_label.text = card.description

func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		return

func set_card(new_card: Card) -> void:
	card = new_card
	_update()
