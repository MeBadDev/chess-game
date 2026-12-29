extends CanvasLayer
signal revealed

@onready var card_displayer :VisualCard = $ColorRect/VBoxContainer/Card
@onready var title_label :Label = $ColorRect/VBoxContainer/Label
@onready var progress_bar :ColorRect= $ColorRect/ProgressBar
func _ready() -> void:
	Networking.game_state_updated.connect(game_state_updated)

func game_state_updated(view: GameStateView, _event: StringName, _event_data: Dictionary) -> void:
	if view.phase != GamePhase.PHASE.CHOOSE_OPENING:
		return
	
	var instance := EndConditionCardInstance.deserialize(view.end_condition)
	var card := CardCatalog.get_end_condition(instance.type_id)
	var params := instance.params
	params = card.get_display_params(view, params)
	
	reveal(card, params)

func reveal(card: Card, params: Dictionary) -> void:
	show()
	$ColorRect.modulate = Color.TRANSPARENT
	progress_bar.size.x = get_viewport().get_visible_rect().size.x
	title_label.offset_transform_position = Vector2(0, -500)
	card_displayer.offset_transform_scale = Vector2.ZERO
	var progress_bar_height := progress_bar.size.y
	var tween := create_tween()
	card_displayer.set_card(card, false, params)
	tween.tween_property($ColorRect, ^"modulate", Color.WHITE, 0.5)
	tween.parallel().tween_property(card_displayer, ^"offset_transform_scale", Vector2.ONE, 0.5)
	tween.parallel().tween_property(title_label, ^"offset_transform_position", Vector2.ZERO, 0.2)
	tween.parallel().tween_property(progress_bar, ^"size", Vector2(0, progress_bar_height), 2)
	tween.tween_property(title_label, ^"offset_transform_position", Vector2(0, -500), 0.2)
	tween.parallel().tween_property(card_displayer, ^"offset_transform_scale", Vector2.ZERO, 0.2)

	tween.tween_property($ColorRect, "modulate", Color.TRANSPARENT, 0.5)

	await tween.finished
	hide()
	revealed.emit()
