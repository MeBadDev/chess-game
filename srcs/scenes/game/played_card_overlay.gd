extends CanvasLayer
@onready var title_label :Label= $ColorRect/VBoxContainer/Label
@onready var card_displayer :VisualCard = $ColorRect/VBoxContainer/Card
@onready var description_label :Label = $ColorRect/VBoxContainer/Label2
@onready var color_rect :ColorRect = $ColorRect
@onready var display_progress:ColorRect = $ColorRect/ProgressBar

func _ready() -> void:
	hide()
	Networking.game_state_updated.connect(_on_game_state_updated)


func _on_game_state_updated(state: Dictionary, event: StringName, event_data: Dictionary) -> void:
	if event != &"card_played":
		return
	
	var type_id :StringName= event_data.get("type_id", &"")
	var card := CardCatalog.get_effect_card(type_id)
	
	var current_side :Piece.SIDE = state.get("current_side", -1)
	var local_side :Piece.SIDE= state.get("viewer", -1)
	
	display(card, current_side == local_side)
func display(played_card: EffectCard, self_played := false) -> void:
	show()

	if self_played:
		title_label.text = "You played:"
	else:
		title_label.text = "Your opponent played:"
	card_displayer.set_card(played_card)
	description_label.text = "...and %s" % played_card.get_action_string().to_lower()
	
	color_rect.modulate = Color.TRANSPARENT
	card_displayer.offset_transform_position = Vector2(0, 500)
	description_label.offset_transform_position = Vector2(0, 300)
	display_progress.size.x = get_window().size.x
	var tween := create_tween()
	tween.tween_property(color_rect, "modulate", Color.WHITE, 0.5)
	tween.parallel().tween_property(card_displayer, "offset_transform_position", Vector2.ZERO, 0.3)
	tween.tween_property(description_label, "offset_transform_position", Vector2.ZERO, 0.25)
	var display_progress_height := display_progress.size.y
	
	tween.tween_property(display_progress, "size", Vector2(0, display_progress_height), 3)
	
	tween.tween_property(color_rect, "modulate", Color.TRANSPARENT, 0.5)
	tween.parallel().tween_property(card_displayer, "offset_transform_position", Vector2(0, 500), 0.3)
	tween.tween_property(description_label, "offset_transform_position", Vector2(0, 300), 0.25)
	
	await tween.finished
	hide()
