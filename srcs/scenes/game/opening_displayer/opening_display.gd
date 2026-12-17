extends PanelContainer
class_name OpeningDisplay
var is_mouse_hovering := false

signal clicked(opener_id: StringName)

@onready var board :ChessboardVisualizer = $MarginContainer/OpeningDispalyer/Board

@onready var opening_name_label :Label = $MarginContainer/OpeningDispalyer/OpeningName
@onready var opening_description_label :Label = $MarginContainer/OpeningDispalyer/OpeningDescription

var board_flipped := false:
	set(flipped):
		if flipped == board_flipped:
			return
		
		board_flipped = flipped
		board.flipped = board_flipped
var _position_id :StringName


func _ready() -> void:
	mouse_entered.connect(func() -> void: is_mouse_hovering = true)
	mouse_exited.connect(func() -> void: is_mouse_hovering = false)

func _gui_input(event: InputEvent) -> void:
	if not is_mouse_hovering:
		return
	
	if not event is InputEventMouseButton:
		return
	
	event = event as InputEventMouseButton
	if event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed():
		print('clicked')
		clicked.emit(_position_id)


func display_position_id(position_id: StringName) -> void:
	if board == null:
		return
	
	_position_id = position_id
	var display_position := OpeningCatalog.get_by_id(position_id)
	var new_board_name := display_position.get_opening_name()
	var new_board_description := display_position.get_opening_description()
	
	board.render_position(display_position)
	
	opening_name_label.custom_minimum_size.x = board.square_size * 8
	opening_name_label.custom_maximum_size.x = board.square_size * 8
	
	opening_description_label.custom_minimum_size.x = board.square_size * 8
	opening_description_label.custom_maximum_size.x = board.square_size * 8
	
	opening_name_label.text = new_board_name
	opening_description_label.text = new_board_description
