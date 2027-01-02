extends Control

@onready var tab_grid_container: Dictionary[int, GridContainer] = {
	0: $'VBoxContainer/MarginContainer/HBoxContainer2/TabContainer/Effect Cards/HBoxContainer/MarginContainer/ScrollContainer/HBoxContainer/GridContainer',
	1: $'VBoxContainer/MarginContainer/HBoxContainer2/TabContainer/End Condition Cards/HBoxContainer/MarginContainer/ScrollContainer/HBoxContainer/GridContainer'
}
@onready var large_displayer:VisualCard = $VBoxContainer/MarginContainer/HBoxContainer2/MarginContainer/VBoxContainer/Card
const CARD_SIZE := Vector2i(200, 280)

func cards_to_display(tab_index : int) -> Array[Card]:
	if tab_index == 0:
		var ids :=  CardCatalog.get_effect_card_ids()
		var cards :Array[Card] = []
		for id in ids:
			cards.append(CardCatalog.get_effect_card(id))
		return cards
	else:
		var ids :=  CardCatalog.get_end_condition_ids()
		var cards :Array[Card] = []
		for id in ids:
			cards.append(CardCatalog.get_end_condition(id))
		return cards

func create_card() -> VisualCard:
	var card_displayer_scene :PackedScene= load("res://srcs/scenes/card/card.tscn")
	var card_displayer :VisualCard= card_displayer_scene.instantiate()
	card_displayer.custom_minimum_size = CARD_SIZE
	card_displayer.custom_maximum_size = CARD_SIZE
	card_displayer.size = CARD_SIZE
	card_displayer.display_with_params = false
	card_displayer.clicked.connect(on_card_displayer_clicked.bind(card_displayer))
	
	return card_displayer

func create_fake() -> Control:
	var control := Control.new()
	control.size = CARD_SIZE
	return control

func free_all_child(node: Node) -> void:
	for childs in node.get_children():
		childs.queue_free()
		
func on_card_displayer_clicked(displayer: VisualCard) -> void:
	var card := displayer.current_card
	large_displayer.set_card(card)

func _on_tab_container_tab_changed(tab: int) -> void:
	var grid := tab_grid_container[tab]
	free_all_child(grid)
	
	var cards := cards_to_display(tab)
	var fakes_to_create := ((cards.size() + 2) / 3) * 3 - cards.size()
	
	for card in cards:
		var card_displayer := create_card()
		grid.add_child(card_displayer)
		card_displayer.set_card(card)
	
	for _fakes in fakes_to_create:
		grid.add_child(create_fake())

func _ready() -> void:
	_on_tab_container_tab_changed(0)


func _on_back_button_pressed() -> void:
	var main_menu := load("res://srcs/scenes/menus/main_menu/MainMenu.tscn")
	get_tree().change_scene_to_packed(main_menu)
