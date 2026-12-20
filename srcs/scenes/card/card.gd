extends Control
class_name VisualCard

var card :Card



@onready var card_title_label:Label = $Visual/BackSide/MarginContainer/VBoxContainer/Label
@onready var card_description_label :Label = $Visual/BackSide/MarginContainer/VBoxContainer/MarginContainer/Panel/MarginContainer/Label2
@onready var card_texture_rect :TextureRect = $Visual/BackSide/MarginContainer/VBoxContainer/TextureRect
@onready var mana_cost_display :HBoxContainer = $ManaCostDisplay
@onready var mana_cost_label :Label = $ManaCostDisplay/Label

func _get_configuration_warnings() -> PackedStringArray:
	var warnings :PackedStringArray = []
	if not card:
		warnings.append("`card` is not assigned!")
	return warnings

func _ready() -> void:
	_update()

func _update() -> void:
	if not is_node_ready():
		return
	if not card:
		return
	
	card_title_label.text = card.get_card_name()
	card_description_label.text = card.get_card_description()
	card_texture_rect.texture = card.get_card_texture()
	if card is EffectCard:
		mana_cost_label.text = "x%d" % (card as EffectCard).get_mana_cost()

func set_card(new_card: Card, display_mana_cost := false) -> void:
	if display_mana_cost and new_card is EffectCard:
		mana_cost_display.show()
	else:
		mana_cost_display.hide()
	
	card = new_card
	_update()
