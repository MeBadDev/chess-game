extends EffectCard



func activate(game_state: GameState, side: Piece.SIDE = Piece.SIDE.WHITE, params := {}, _targets: Dictionary = {}) -> GameState:
	var new_game_state := game_state.duplicate()
	new_game_state.mana[side] += 3
	new_game_state.chess_move_left_this_turn -= 1
	return new_game_state

func get_card_id() -> StringName:
	return "skip_for_mana"

func get_card_name() -> String:
	return "Mana Concentrator"

func get_card_description() -> String:
	return "Gain 3 mana at the cost of skipping one turn."

func get_mana_cost() -> int:
	return 0

func get_action_string() -> String:
	return "Skipped a turn, gaining 3 manas!"
