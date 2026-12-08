extends Control


@onready var board :ChessboardVisualizer = $Board
@onready var card_container = $CardContainer
@onready var black_openings_menu :CanvasLayer = $BlackSelectOpenings
@onready var white_openings_menu :CanvasLayer = $WhiteSelectOpenings

@onready var game_over_menu: GameOverUI = $GameOverUI
var opening_displayer :PackedScene = preload("res://srcs/scenes/game/opening_displayer/opening_dispalyer.tscn")

var local_side :Piece.SIDE = Piece.SIDE.WHITE
var current_state :Dictionary = {}
var selected_square := Vector2i(-1, -1)


func _ready() -> void:
	Networking.game_opening_choice.connect(_on_opening_choice)
	Networking.game_state_updated.connect(_on_state_updated)
	Networking.game_error.connect(_on_game_error)
	Networking.game_ended.connect(_on_game_ended)
	board.square_clicked.connect(_on_square_clicked)
	card_container.card_play_requested.connect(_on_card_play_requested)

	Networking.send_game_action(&"request_state")

func set_opening_menu_state(visible: bool):
	if local_side == Piece.SIDE.BLACK:
		black_openings_menu.visible = visible
	else:
		white_openings_menu.visible = visible

func _on_opening_choice(openings: Array[StringName]) -> void:
	_build_opening_buttons(openings)
	set_opening_menu_state(true)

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

func _on_state_updated(state: Dictionary, event: StringName, _event_data: Dictionary) -> void:
	current_state = state
	local_side = state["viewer"]
	_apply_state(state)
	if event == &"opening_chosen":
		set_opening_menu_state(false)
	var game_phrase :GamePhase.PHASE = int(state.get("phase", -1))
	
	if (game_phrase == GamePhase.PHASE.CHOOSE_OPENING):
		set_opening_menu_state(true)
	
	if local_side == Piece.SIDE.BLACK:
		board.flipped = true

func _apply_state(state: Dictionary) -> void:
	if state.is_empty():
		print('no state')
		return
	
	var position_data :Dictionary = state.get("position", {})
	if not position_data.is_empty():
		board.render_position(ChessPosition.deserialize(position_data))
	
	card_container.render_hand(state.get("hand", []))
	

func _on_square_clicked(pos: Vector2i) -> void:
	if current_state.is_empty():
		return
	if int(current_state.get("current_side", -1)) != int(local_side):
		return
	
	if selected_square == Vector2i(-1, -1):
		selected_square = pos
		return
	
	if pos == selected_square:
		selected_square = Vector2i(-1, -1)
		return
	
	Networking.send_game_action(&"play_move", {
		"from": selected_square,
		"to": pos
	})
	selected_square = Vector2i(-1, -1)


func _on_card_play_requested(instance_id: int) -> void:
	if current_state.is_empty():
		return
	if int(current_state.get("current_side", -1)) != int(local_side):
		return
	Networking.send_game_action(&"play_card", {
		"instance_id": instance_id,
		"targets": {}
	})


func _on_game_error(code: StringName, message: String) -> void:
	push_warning("Game error `%s`: %s" % [code, message])


func _on_game_ended(progress: int, state: Dictionary) -> void:
	current_state = state
	_apply_state(state)
	
	game_over_menu.display(progress)
