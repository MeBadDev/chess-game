extends CanvasLayer
class_name CardContainer
signal card_play_requested(instance_id: int)

@onready var hbox := $CardContainer/HBoxContainer2/HBoxContainer
@onready var input_blocker := $InputBlocker

var currently_visible := false
var card_scene :PackedScene= load("res://srcs/scenes/card/card.tscn")


func _ready() -> void:
	hbox.visible = currently_visible
	input_blocker.visible = currently_visible


func render_hand(entries: Array[Dictionary]) -> void:
	for child in hbox.get_children():
		child.queue_free()
	
	for entry: Dictionary in entries:
		var type_id := StringName(entry.get("type", &""))
		var instance_id := int(entry.get("id", -1))
		var param := Dictionary(entry.get("params", {}))
		var card := CardCatalog.get_effect_card(type_id)
		if card == null:
			continue
	
		var card_node := card_scene.instantiate() as VisualCard
		card_node.set_meta("instance_id", instance_id)
		card_node.gui_input.connect(_on_card_gui_input.bind(card_node))
		hbox.add_child(card_node)
		card_node.set_card(card, true, param)


func _on_card_gui_input(event: InputEvent, card_node: VisualCard) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed():
		card_play_requested.emit(int(card_node.get_meta("instance_id", -1)))
		toggle_visibility()

func fade_in() -> void:
	hbox.visible = true
	input_blocker.visible = true
	
	var tween := create_tween()
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_CUBIC)
	
	tween.tween_property(input_blocker, "modulate", Color.WHITE, 0.15)
	var cards := hbox.get_children()
	for i in cards.size():
		var card := cards[i]
		card.offset_transform_position = Vector2(0, 275)
		tween.parallel().tween_property(card, "offset_transform_position", Vector2.ZERO, 0.2).set_delay(i * 0.1)
	currently_visible = true
		
func fade_out() -> void:
	var tween := create_tween()
	tween.set_ease(Tween.EASE_OUT)
	tween.set_trans(Tween.TRANS_CUBIC)
	
	tween.tween_property(input_blocker, "modulate", Color.TRANSPARENT, 0.15)

	var cards := hbox.get_children()
	for i in cards.size():
		var card := cards[i]
		card.offset_transform_position = Vector2(0, 0)
		tween.parallel().tween_property(card, "offset_transform_position", Vector2(0, 275), 0.2).set_delay(i * 0.1)
	
	await tween.finished
	hbox.visible = false
	currently_visible = false
	input_blocker.visible = false

func toggle_visibility() -> void:
	currently_visible = !currently_visible
	
	
	$CardContainer/HBoxContainer2/Show.text = "HIDE CARDS..." if currently_visible else "SHOW CARDS!"
	
	if currently_visible:
		fade_in()
	else:
		fade_out()

func _on_show_pressed() -> void:
	toggle_visibility()
