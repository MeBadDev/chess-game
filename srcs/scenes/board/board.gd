@tool
extends Control
class_name ChessboardVisualizer
@export var square_size := 32:
	set(new_value):
		square_size = new_value
		_update_ui()

@export var dark_square_color :Color:
	set(new_color):
		dark_square_color = new_color
		_update_ui()

@export var light_square_color :Color:
	set(new_color):
		light_square_color = new_color
		_update_ui()

var default_position :OpeningPosition = StandardPosition.new():
	set(new_opening_pos):
		default_position = new_opening_pos
		_update_ui()

var flipped := false:
	set(new_state):
		if new_state == flipped:
			return
		
		flipped = new_state
		_update_ui()
@export var disable_child_input := false
@export var disable_self_input := false
@export var enable_sfx := false
var player :AudioStreamPlayer
@onready var background_grid :GridContainer = $Background

var _current_position :ChessPosition = null

var is_mouse_hovering := false
var square_scene := preload("res://srcs/scenes/board/square/square.tscn")
var piece_node_scene := preload("res://srcs/scenes/board/pieces/ChessPiece.tscn")

signal clicked
signal square_clicked(pos: Vector2i)
signal updated

var pieces :Dictionary[Vector2i, VisualChessPiece] = {}

func _on_mouse_entered() -> void:
	var hovered_control :Control = get_viewport().gui_get_hovered_control()
	if hovered_control == self:
		is_mouse_hovering = true
func _exit_tree() -> void:
	AudioManager.give_back_stream_player(player)
func _ready() -> void:
	_update_ui()
	
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(func() -> void: is_mouse_hovering = false)
	
	if Engine.is_editor_hint():
		return
	if enable_sfx and not player:
		player = AudioManager.request_stream_player(false)
func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mouse_button_event :InputEventMouseButton = event
		if mouse_button_event.button_index == MOUSE_BUTTON_LEFT and mouse_button_event.is_pressed():
			clicked.emit()

func _free_all_child(node: Node) -> void:
	if not node:
		return
	for childs in node.get_children():
		childs.queue_free()

func _update_background_squares() -> void:
	if not background_grid:
		return
	_free_all_child(background_grid)
	custom_minimum_size = Vector2.ONE * square_size * 8
	custom_maximum_size = Vector2.ONE * square_size * 8
	for row in 8:
		for col in 8:
			var board_pos := display_to_real(Vector2i(col, row))
			
			var new_square :ChessboardSquare = square_scene.instantiate()
			background_grid.add_child(new_square)
			
			var is_light_square := (board_pos.x + board_pos.y) % 2 == 1
			var square_color := light_square_color if is_light_square else dark_square_color
			
			if disable_child_input:
				new_square.mouse_filter = Control.MOUSE_FILTER_IGNORE
			
			new_square.square_pos_on_board = board_pos
			new_square.gui_input.connect(_on_square_gui_input.bind(board_pos))
			new_square.mouse_entered.connect(
				func() -> void:
					if pieces.get(board_pos):
						pieces[board_pos].is_mouse_hovering = true
			)
			new_square.mouse_exited.connect(
				func() -> void:
					if pieces.get(board_pos):
						pieces[board_pos].is_mouse_hovering = false
			)
			new_square.setup(square_size, square_color)


func _on_square_gui_input(event: InputEvent, board_pos: Vector2i) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed():
		square_clicked.emit(board_pos)

func display_to_real(display_coord: Vector2i) -> Vector2i:
	return Vector2i(7 - display_coord.x, display_coord.y) if flipped else Vector2i(display_coord.x, 7 - display_coord.y)

func real_to_display(real_coord: Vector2i) -> Vector2i:
	return Vector2i(7 - real_coord.x, real_coord.y) if flipped else Vector2i(real_coord.x, 7 - real_coord.y)

func render_position(chess_position: ChessPosition) -> void:
	_current_position = chess_position
	_draw_position(chess_position)

func _draw_position(chess_position: ChessPosition) -> void:
	pieces = {}
	if get_node_or_null("Pieces") == null:
		return
	_free_all_child($Pieces)
	if chess_position == null:
		return
	
	for side: Piece.SIDE in chess_position.position:
		for types: Piece.TYPE in chess_position.position[side]:
			for pos: Vector2i in chess_position.position[side][types]:
				var piece := chess_position.get_piece_at_pos(pos)
				if piece:
					create_piece(piece, pos)

func create_piece(piece: Piece, piece_pos: Vector2i) -> void:
	if get_node_or_null("Pieces") == null:
		return
	var piece_node :VisualChessPiece = piece_node_scene.instantiate()
	piece_node.piece_size = square_size
	piece_node.piece = piece
	piece_node.position = real_to_display(piece_pos) * square_size
	piece_node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	piece_node.player = player
	$Pieces.add_child(piece_node)
	pieces[piece_pos] = piece_node

func _update_ui() -> void:
	_update_background_squares()
	updated.emit()
	render_position(_current_position)
	if disable_self_input:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
