extends Control
class_name VisualCard




@onready var card_title_label:Label = $Visual/BackSide/MarginContainer/VBoxContainer/Label
@onready var card_description_label :RichTextLabel = $Visual/BackSide/MarginContainer/VBoxContainer/MarginContainer/Panel/MarginContainer/Label2
@onready var card_texture_rect :TextureRect = $Visual/BackSide/MarginContainer/VBoxContainer/TextureRect
@onready var mana_cost_display :HBoxContainer = $ManaCostDisplay
@onready var mana_cost_label :Label = $ManaCostDisplay/Label


func _update(card: Card, params := {}) -> void:
	if not is_node_ready():
		return
	if not card:
		return
	
	card_title_label.text = card.get_formatted_name(params)
	card_description_label.text = card.get_formated_description(params)
	card_texture_rect.texture = card.get_card_texture()
	if card is EffectCard:
		mana_cost_label.text = "x%d" % (card as EffectCard).get_mana_cost()

func set_card(new_card: Card, display_mana_cost := false, params := {}) -> void:
	if display_mana_cost and new_card is EffectCard:
		mana_cost_display.show()
	else:
		mana_cost_display.hide()
	
	_update(new_card, params)
