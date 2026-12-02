@tool
extends PanelContainer
class_name OpeningDisplay
var is_mouse_hovering := false

signal clicked(opener_id: StringName)

@onready var board :ChessboardVisualizer = $MarginContainer/OpeningDispalyer/Board

@onready var opening_name_label :Label = $MarginContainer/OpeningDispalyer/OpeningName
@onready var opening_description_label :Label = $MarginContainer/OpeningDispalyer/OpeningDescription

@export var position_id:StringName:
	set(new_position):
		position_id = new_position
		display_position = OpeningCatalog.get_by_id(position_id)
		if not board:
			return
		board.opening_position = display_position
		board._update_ui()

var display_position :OpeningPosition= null
func _ready() -> void:
	mouse_entered.connect(func(): is_mouse_hovering = true)
	mouse_exited.connect(func(): is_mouse_hovering = false)
	
	board.updated.connect(board_updated)
	board_updated()

func _gui_input(event: InputEvent) -> void:
	if not is_mouse_hovering:
		return
	
	if not event is InputEventMouseButton:
		return
	
	event = event as InputEventMouseButton
	if event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed():
		print('clicked')
		clicked.emit(position_id)


func board_updated():
	if board == null:
		return
	
	if board.opening_position == null:
		return
	
	display_position = OpeningCatalog.get_by_id(position_id)
	var new_board_name := board.opening_position.name
	var new_board_description := board.opening_position.description
	
	opening_name_label.custom_minimum_size.x = board.square_size * 8
	opening_name_label.custom_maximum_size.x = board.square_size * 8
	
	opening_description_label.custom_minimum_size.x = board.square_size * 8
	opening_description_label.custom_maximum_size.x = board.square_size * 8
	
	opening_name_label.text = new_board_name
	opening_description_label.text = new_board_description
