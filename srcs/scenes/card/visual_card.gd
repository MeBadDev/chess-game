extends Control
class_name VisualCard




@onready var card_title_label:Label = $Visual/BackSide/MarginContainer/VBoxContainer/Label
@onready var card_description_label :RichTextLabel = $Visual/BackSide/MarginContainer/VBoxContainer/MarginContainer/Panel/MarginContainer/Label2
@onready var card_texture_rect :TextureRect = $Visual/BackSide/MarginContainer/VBoxContainer/TextureRect
@onready var mana_cost_display :HBoxContainer = $ManaCostDisplay
@onready var mana_cost_label :Label = $ManaCostDisplay/Label

var current_card :Card
var display_with_params := true
var _mouse_hovering := false
signal clicked

func _ready() -> void:
	mouse_entered.connect(func() -> void: _mouse_hovering = true)
	mouse_exited.connect(func() -> void: _mouse_hovering = false)

func _gui_input(event: InputEvent) -> void:
	if not _mouse_hovering:
		return
	
	if Input.is_action_just_pressed(&'clicked'):
		clicked.emit()
func _update(card: Card, params := {}) -> void:
	current_card = card
	if not is_node_ready():
		return
	if not card:
		return
	if display_with_params:
		card_title_label.text = card.get_formatted_name(params)
		card_description_label.text = card.get_formated_description(params)
	else:
		card_title_label.text = card.get_card_name()
		card_description_label.text = card.get_card_description()
	card_texture_rect.texture = card.get_card_texture()
	
	$Visual.set_deferred("size", size)
	if card is EffectCard:
		mana_cost_label.text = "x%d" % (card as EffectCard).get_mana_cost()

func set_card(new_card: Card, display_mana_cost := false, params := {}) -> void:
	current_card = new_card
	if display_mana_cost and new_card is EffectCard:
		mana_cost_display.show()
	else:
		mana_cost_display.hide()
	
	_update(new_card, params)
