extends Control


@onready var board :ChessboardVisualizer = $BoardContainer/Board
@onready var card_container :CardContainer = $CardContainer
@onready var black_openings_menu :CanvasLayer = $BlackSelectOpenings
@onready var white_openings_menu :CanvasLayer = $WhiteSelectOpenings

@onready var game_over_menu: GameOverUI = $GameOverUI
@onready var legal_move_indicate_storer := $BoardContainer/Board/LegalMoveIndicator

@onready var played_card_overlay :StateUpdateOverlay = $PlayedCardOverlay
@onready var end_condition_update_overlay :StateUpdateOverlay = $EndConditionUpdateOverlay

var opening_displayer :PackedScene = preload("res://srcs/scenes/game/opening_displayer/OpeningDisplayer.tscn")
var legal_move_indicator :PackedScene = preload("res://srcs/scenes/board/legal_move_indicator/LegalMoveIndicator.tscn")

var local_side :Piece.SIDE = Piece.SIDE.WHITE
var current_state :GameStateView
var selected_square := Vector2i(-1, -1)
var current_position :ChessPosition

signal mana_count_changed(mana: int)
signal turn_changed(side: Piece.SIDE, local_side: Piece.SIDE)

var _current_mana: int = -1
var _current_end_condition_id := -1

# audio for picking up pieces
const PIECE_SELECT_SFX :Array[AudioStream] = [
	preload('res://srcs/assets/sounds/sfx/kenney_interface-sounds/Audio/select_001.ogg'),
	preload('res://srcs/assets/sounds/sfx/kenney_interface-sounds/Audio/select_002.ogg'),
]

# assign to -1 because leaving it unassigned defaults to Piece.SIDE.WHITE which is not what we want
@warning_ignore("int_as_enum_without_match")
var _current_side :Piece.SIDE = -1 as Piece.SIDE
func _ready() -> void:
	Networking.game_opening_choice.connect(_on_opening_choice)
	Networking.game_state_updated.connect(_on_state_updated)
	Networking.game_error.connect(_on_game_error)
	Networking.game_ended.connect(_on_game_ended)
	board.square_clicked.connect(_on_square_clicked)
	card_container.card_play_requested.connect(_on_card_play_requested)

	Networking.send_game_action(&"request_state")

func set_opening_menu_state(make_visible: bool) -> void:
	if local_side == Piece.SIDE.BLACK:
		black_openings_menu.visible = make_visible
	else:
		white_openings_menu.visible = make_visible

func _on_opening_choice(openings: Array[StringName]) -> void:
	_build_opening_buttons(openings)

func _build_opening_buttons(openings: Array[StringName]) -> void:
	var container := %OpeningDisplayContainer as HBoxContainer
	for child in container.get_children():
		child.queue_free()
	
	for opening_id: StringName in openings:
		var displayer: OpeningDisplay = opening_displayer.instantiate()
		container.add_child(displayer)
		
		displayer.display_position_id(opening_id)
		
		if local_side == Piece.SIDE.BLACK:
			displayer.board_flipped = true
		
		displayer.clicked.connect(_on_opening_selected)

func _on_opening_selected(opening_id: StringName) -> void:
	Networking.send_game_action(&"choose_opening", {"opening_id": opening_id})
	if local_side == Piece.SIDE.BLACK:
		black_openings_menu.hide()
	else:
		white_openings_menu.hide()

func indicate_move_legal(square_pos: Vector2i) -> void: 
	var indicator :Control = legal_move_indicator.instantiate()
	legal_move_indicate_storer.add_child(indicator)
	indicator.position = board.real_to_display(square_pos) * board.square_size

func clear_indicators() -> void:
	for child in legal_move_indicate_storer.get_children():
		child.queue_free()
	
func _on_state_updated(state: GameStateView, event: StringName, event_data: Dictionary) -> void:
	current_state = state
	local_side = state.viewer
	_apply_state(state)
	
	if state.phase == GamePhase.PHASE.CHOOSE_OPENING:
		end_condition_update_overlay.display(state, event, event_data)
		await end_condition_update_overlay.finished
		set_opening_menu_state(true)
	if event == &"opening_chosen":
		set_opening_menu_state(false)
	
	if local_side == Piece.SIDE.BLACK:
		board.flipped = true
	
	var current_side :Piece.SIDE = state.current_side

	
	if _current_side != current_side:
		turn_changed.emit(current_side, local_side)
		_current_side = current_side
	
	var end_condition := EndConditionCardInstance.deserialize(state.end_condition)
	var end_condition_updated := (end_condition.instance_id) != _current_end_condition_id
	if event == &"card_played":
		played_card_overlay.display(state, event, event_data)
		if end_condition_updated:
			await played_card_overlay.finished
			end_condition_update_overlay.display(state, event, event_data)
	
	_current_end_condition_id = end_condition.instance_id
func _apply_state(state: GameStateView) -> void:
	var game_phrase := state.phase
	
	

	var chess_pos := state.position
	current_position = chess_pos
	board.render_position(current_position)
	
	var hand := state.hand
	card_container.render_hand(hand)
	
	var mana_count := state.mana[local_side]
	if _current_mana != mana_count:
		_current_mana = mana_count
		mana_count_changed.emit(mana_count)

func _on_first_selection(pos: Vector2i) -> void:
	clear_indicators()
	AudioManager.play(PIECE_SELECT_SFX.pick_random())
	selected_square = pos
	
	if not current_position.get_piece_at_pos(pos):
		selected_square = Vector2i(-1, -1)
		return
	
	var piece_on_square :VisualChessPiece = board.pieces.get(pos)
	if piece_on_square:
		piece_on_square.tween_jump()
	
	if piece_on_square.piece.piece_side != local_side:
		selected_square = Vector2i(-1, -1)
		return
	
	
	var legal_moves_for_piece := current_position.get_legal_moves(selected_square)
	for moves in legal_moves_for_piece:
		indicate_move_legal(moves)
	return


func _on_square_clicked(pos: Vector2i) -> void:
	if current_state == null:
		return
	var selecting_new_square := (selected_square == Vector2i(-1, -1))
	
	
	if current_state.current_side != local_side:
		clear_indicators()
		var piece :VisualChessPiece= board.pieces.get(pos)
		if piece:
			piece.tween_jump()
		return
	
	if selecting_new_square:
		_on_first_selection(pos)
		return
	
	
	if pos == selected_square:
		selected_square = Vector2i(-1, -1)
		_on_first_selection(pos)
		return
	var is_move_legal := current_position.is_move_legal(selected_square, pos)
	
	if is_move_legal:
		Networking.send_game_action(&"play_move", {
			"from": selected_square,
			"to": pos
		})
		clear_indicators()
		selected_square = Vector2i(-1, -1)
	else:
		var first_selected_piece :VisualChessPiece = board.pieces.get(selected_square)
		first_selected_piece.tween_reject()
		clear_indicators()
		selected_square = Vector2i(-1, -1)
func _on_card_play_requested(instance_id: int) -> void:
	if current_state == null:
		return
	if current_state.current_side != local_side:
		return
	Networking.send_game_action(&"play_card", {
		"instance_id": instance_id,
		"targets": {}
	})


func _on_game_error(code: StringName, message: String) -> void:
	push_warning("Game error `%s`: %s" % [code, message])


func _on_game_ended(progress: GameProgress.PROGRESS, state: GameStateView) -> void:
	current_state = state
	_apply_state(state)
	
	var ended_by_condition :Array[GameProgress.PROGRESS] = [
		GameProgress.PROGRESS.WHITE_WIN_BY_END_CONDITION,
		GameProgress.PROGRESS.BLACK_WIN_BY_END_CONDITION,
		GameProgress.PROGRESS.DRAW_BY_END_CONDITION
	]
	
	if progress in ended_by_condition:
		var side_won := GameProgress.side_won(progress)
	
		var condition := EndConditionCardInstance.deserialize(state.end_condition)
		var end_condition := CardCatalog.get_end_condition(condition.type_id)
		if end_condition:
			game_over_menu.display_with_condition(end_condition, condition.params, side_won)
	else:
		var win_msg :Dictionary[GameProgress.PROGRESS, String] = {
			GameProgress.PROGRESS.WHITE_WIN_BY_RESIGNATION: "Black resigned",
			GameProgress.PROGRESS.BLACK_WIN_BY_RESIGNATION: "White Resigned",
			GameProgress.PROGRESS.WHITE_WIN_ON_TIME: "White won on time",
			GameProgress.PROGRESS.BLACK_WIN_ON_TIME: "Black won on time",
			GameProgress.PROGRESS.DRAW: "It's a draw!",
			GameProgress.PROGRESS.ABORTED: "Game aborted!"
		}
		
		game_over_menu.display(win_msg[progress])
	
	Networking.leave_active_game()


func _on_selected_opening_card_revealed() -> void:
	set_opening_menu_state(true)
