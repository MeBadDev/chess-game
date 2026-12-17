extends Control
var circle_range := 5

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	_float()



func _float() -> void:
	var duration := randf_range(1, 1.5)
	var start_angle := randf_range(0.0, TAU)
	
	var tween := create_tween().set_loops()
	tween.set_trans(Tween.TRANS_LINEAR)
	tween.tween_method(
		func(angle: float) -> void:
			offset_transform_position = Vector2(cos(angle), sin(angle)) * circle_range,
		start_angle,
		start_angle + TAU,
		duration
	)
