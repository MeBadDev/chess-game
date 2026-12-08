extends EffectCard
class_name OneExtraMove

func _init() -> void:
	name = "Extra Move"
	description = "prototype card, gives you one more move"

func activate(game_state: GameState, _side: Piece.SIDE = Piece.SIDE.WHITE, _targets: Dictionary = {}) -> GameState:
	var new_game_state := game_state.duplicate()
	new_game_state.chess_move_left_this_turn += 1
	return new_game_state
