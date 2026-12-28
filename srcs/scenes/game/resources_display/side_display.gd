extends Control

@onready var turn_label :RichTextLabel = %TurnLabel
@onready var card_displayer :VisualCard = %Card

var _tween: Tween

var _current_end_condition :Dictionary = {}

@warning_ignore_start("int_as_enum_without_match")
var _current_side :Piece.SIDE = -1 as Piece.SIDE
var local_side :Piece.SIDE = -1 as Piece.SIDE
@warning_ignore_restore("int_as_enum_without_match")


func _ready() -> void:
	Networking.game_state_updated.connect(_on_game_state_updated)

func _on_game_state_updated(state: GameStateView, _event: StringName, _event_data: Dictionary) -> void:
	local_side = state.viewer
	
	if _current_side != state.current_side:
		_on_game_turn_changed(state.current_side)
		_current_side = state.current_side
	
	var condition := EndConditionCardInstance.deserialize(state.end_condition)
	var params := condition.params
	var card := CardCatalog.get_end_condition(condition.type_id)
	params = card.get_display_params(state, params)
	if card == null:
		return
	
	card_displayer.set_card(card, false, params)
	_current_end_condition = state.end_condition

func _on_game_turn_changed(side: Piece.SIDE) -> void:
	if _tween and _tween.is_running():
		_tween.kill()
	
	_tween = create_tween()
	if side == local_side:
		turn_label.text = "[wave]It's your turn![/wave]"
		_tween.tween_property(turn_label,"offset_transform_scale", Vector2.ONE, 0.25)
	else:
		turn_label.text = "Waiting for opponent..."
		_tween.tween_property(turn_label, "offset_transform_scale", Vector2.ONE * 0.7, 0.25)
