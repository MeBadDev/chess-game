extends CanvasLayer
class_name CardContainer
signal card_play_requested(instance_id: int)

@onready var hbox := $CardContainer/HBoxContainer2/HBoxContainer
@onready var input_blocker := $InputBlocker

var currently_visible := false
var card_scene := preload("res://srcs/scenes/card/card.tscn")


func _ready() -> void:
	hbox.visible = currently_visible
	input_blocker.visible = currently_visible


func render_hand(entries: Array[Dictionary]) -> void:
	for child in hbox.get_children():
		child.queue_free()
	
	for entry: Dictionary in entries:
		var type_id := StringName(entry.get("type", &""))
		var card_definition := CardCatalog.get_effect_card(type_id)
		if card_definition == null:
			continue
		
		var card_node := card_scene.instantiate() as VisualCard
		card_node.card = card_definition
		card_node.set_meta("instance_id", int(entry.get("id", -1)))
		card_node.gui_input.connect(_on_card_gui_input.bind(card_node))
		hbox.add_child(card_node)


func _on_card_gui_input(event: InputEvent, card_node: VisualCard) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed():
		card_play_requested.emit(int(card_node.get_meta("instance_id", -1)))

func _on_show_pressed() -> void:
	currently_visible = !currently_visible
	$CardContainer/HBoxContainer2/Show.text = "HIDE CARDS..." if currently_visible else "SHOW CARDS!"
	hbox.visible = currently_visible
	input_blocker.visible = currently_visible
