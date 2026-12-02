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

@export var opening_position:= OpeningPosition.new():
	set(new_opening_pos):
		opening_position = new_opening_pos
		_update_ui()

@export var disable_child_input := false
@export var disable_self_input := false
@onready var background_grid :GridContainer = $Background

var is_mouse_hovering := false
var square_scene := preload("res://srcs/scenes/board/square.tscn")
var piece_node_scene := preload("res://srcs/scenes/pieces/ChessPiece.tscn")

signal clicked
signal square_clicked(pos: Vector2i)
signal updated

func _on_mouse_entered():
	var hovered_control :Control = get_viewport().gui_get_hovered_control()
	if hovered_control == self:
		is_mouse_hovering = true

func _ready() -> void:
	_update_ui()
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(func(): is_mouse_hovering = false)

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed():
			print("clicked!")
			clicked.emit()

func _free_all_child(node: Node):
	if not node:
		return
	for childs in node.get_children():
		childs.queue_free()

func _update_background_squares():
	if not background_grid:
		return
	_free_all_child(background_grid)
	custom_minimum_size = Vector2.ONE * square_size * 8
	custom_maximum_size = Vector2.ONE * square_size * 8
	for x in 8:
		for y in 8:
			var new_square :ChessboardSquare = square_scene.instantiate()
			background_grid.add_child(new_square)
			var square_color := dark_square_color
			var is_light_square := ((x + y) % 2 == 0)

			if is_light_square:
				square_color = light_square_color
			
			if disable_child_input:
				new_square.mouse_filter = Control.MOUSE_FILTER_IGNORE
			new_square.set_meta("board_pos", Vector2i(x, 7 - y))
			new_square.gui_input.connect(_on_square_gui_input.bind(Vector2i(x, 7 - y)))
			new_square.setup(square_size, square_color)


func _on_square_gui_input(event: InputEvent, board_pos: Vector2i) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed():
		square_clicked.emit(board_pos)

func _setup_starting_position():
	render_position(opening_position)


func render_position(chess_position: ChessPosition) -> void:
	if get_node_or_null("Pieces") == null:
		return
	_free_all_child($Pieces)
	if chess_position == null:
		return
	
	for side: Piece.SIDE in chess_position.position:
		for types: Piece.TYPE in chess_position.position[side]:
			for pos: Vector2i in chess_position.position[side][types]:
				create_piece(types, side, pos)

func create_piece(piece_type: Piece.TYPE, piece_side: Piece.SIDE, piece_pos: Vector2i):
	if get_node_or_null("Pieces") == null:
		return
	var piece := Piece.create(piece_type, piece_side)
	var piece_node :VisualChessPiece= piece_node_scene.instantiate()
	piece_node.piece_size = square_size
	piece_node.piece = piece
	piece_node.position = Vector2(piece_pos.x * square_size, (7 - piece_pos.y) * square_size)
	piece_node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	$Pieces.add_child(piece_node)

func _update_ui():
	_update_background_squares()
	_setup_starting_position()
	updated.emit()
	
	if disable_self_input:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
