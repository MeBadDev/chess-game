extends Control
class_name VisualChessPiece

var piece :Piece:
	set(new_piece):
		piece = new_piece
		_update()
@export var piece_size := 64

@onready var texture_rect :TextureRect = $TextureRect

const PIECE_HOVER_SFX :AudioStream = preload('res://srcs/assets/sounds/sfx/kenney_interface-sounds/Audio/tick_002.ogg')


var fade_in_time := 0.08
var fade_out_time := 0.15
var player: AudioStreamPlayer
var is_mouse_hovering := false:
	set(new_state):
		if new_state == is_mouse_hovering:
			return
		var tween := create_tween()
		if new_state == true:
			if player:
				player.stream = PIECE_HOVER_SFX
				player.pitch_scale = randf_range(0.92, 1.08)
				player.volume_db = randf_range(-2.0, -0.5)
				player.play()
			z_index = 10
			tween.parallel().tween_property(texture_rect, "scale", Vector2.ONE * 1.4, fade_in_time)
			tween.parallel().tween_property(texture_rect, "rotation_degrees", randf_range(-40, 40), fade_in_time)
		else:
			z_index = 0
			tween.parallel().tween_property(texture_rect, "scale", Vector2.ONE, fade_out_time)
			tween.parallel().tween_property(texture_rect, "rotation_degrees", 0, fade_in_time)
		
		is_mouse_hovering = new_state

const PIECE_TEXTURE := {
	Piece.SIDE.WHITE:
		{
			Piece.TYPE.PAWN: preload("res://srcs/assets/textures/pieces/White/Pawn White Outline 288px.png"),
			Piece.TYPE.ROOK: preload("res://srcs/assets/textures/pieces/White/Rook White Outline 288px.png"),
			Piece.TYPE.KNIGHT: preload("res://srcs/assets/textures/pieces/White/Knight White Outline 288px.png"),
			Piece.TYPE.BISHOP: preload("res://srcs/assets/textures/pieces/White/Bishop White Outline 288px.png"),
			Piece.TYPE.QUEEN: preload("res://srcs/assets/textures/pieces/White/Queen White Outline 288px.png"),
			Piece.TYPE.KING: preload("res://srcs/assets/textures/pieces/White/King White Outline 288px.png"),
		},
	Piece.SIDE.BLACK:
		{
			Piece.TYPE.PAWN: preload("res://srcs/assets/textures/pieces/Black/Pawn Black Outline 288px.png"),
			Piece.TYPE.ROOK: preload("res://srcs/assets/textures/pieces/Black/Rook Black Outline 288px.png"),
			Piece.TYPE.KNIGHT: preload("res://srcs/assets/textures/pieces/Black/Knight Black Outline 288px.png"),
			Piece.TYPE.BISHOP: preload("res://srcs/assets/textures/pieces/Black/Bishop Black Outline 288px.png"),
			Piece.TYPE.QUEEN: preload("res://srcs/assets/textures/pieces/Black/Queen Black Outline 288px.png"),
			Piece.TYPE.KING: preload("res://srcs/assets/textures/pieces/Black/King Black Outline 288px.png"),
		},
	Piece.SIDE.NEITHER:{
		Piece.TYPE.DUCK: preload('res://srcs/assets/textures/pieces/brick.png')}
}

func _ready() -> void:
	_update()
	if Engine.is_editor_hint():
		return
	mouse_entered.connect(func() -> void: is_mouse_hovering = true)
	mouse_exited.connect(func() -> void: is_mouse_hovering = false)


func tween_jump() -> void:
	var tween := get_tree().create_tween()
	var jump_target := Vector2(0, -24)
	
	tween.parallel().tween_property(texture_rect, "scale", Vector2.ONE, fade_out_time)
	tween.parallel().tween_property(texture_rect, "rotation_degrees", 0, fade_in_time)
	
	tween.parallel().tween_property(texture_rect, "offset_transform_position", jump_target, 0.08) \
		.set_trans(Tween.TRANS_QUAD) \
		.set_ease(Tween.EASE_OUT)

	tween.tween_property(texture_rect, "offset_transform_position", Vector2.ZERO, 0.08) \
		.set_trans(Tween.TRANS_QUAD) \
		.set_ease(Tween.EASE_IN)

func tween_reject() -> void:
	texture_rect.pivot_offset = texture_rect.size / 2.0
	
	var tween := create_tween()
	var amount := deg_to_rad(55.0)
	
	texture_rect.offset_transform_rotation = 0.0
	tween.tween_property(texture_rect, ^"offset_transform_scale", Vector2.ONE * 0.9, 0.08)
	tween.parallel().tween_property(texture_rect, ^"offset_transform_rotation", -amount, 0.08) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(texture_rect, ^"offset_transform_rotation", amount * 0.65, 0.12) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(texture_rect, ^"offset_transform_rotation", -amount * 0.35, 0.10) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(texture_rect, ^"offset_transform_rotation", amount * 0.15, 0.09) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(texture_rect, ^"offset_transform_rotation", 0.0, 0.08) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(texture_rect, ^"offset_transform_scale", Vector2.ONE, 0.08)

func _update() -> void:

	if not texture_rect:
		return
	size = Vector2.ONE * piece_size
	pivot_offset = size / 2
	texture_rect.custom_maximum_size = Vector2.ONE * piece_size
	texture_rect.pivot_offset = size / 2
	if not piece:
		return
	

	var piece_texture :Texture2D= PIECE_TEXTURE[piece.piece_side][piece.piece_type]
	texture_rect.texture = piece_texture
