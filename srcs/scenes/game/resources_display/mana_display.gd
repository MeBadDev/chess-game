extends MarginContainer

@onready var mana_count_label :Label = $HBoxContainer/Label

var _displayed_mana :int = 0
var _tween :Tween


func _update_mana_count(target: int) -> void:
	if _tween and _tween.is_valid():
		_tween.kill()
	if _displayed_mana == target:
		return

	_tween = create_tween()
	_tween.tween_method(_set_label_display, _displayed_mana, target, 1) \
		.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)


func _set_label_display(value: int) -> void:
	_displayed_mana = value
	mana_count_label.text = "x%d" % value


func _on_game_mana_count_changed(mana: int) -> void:
	_update_mana_count(mana)
