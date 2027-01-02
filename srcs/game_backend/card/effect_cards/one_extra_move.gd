extends EffectCard

func activate(game_state: GameState, _side: Piece.SIDE = Piece.SIDE.WHITE, params := {}, _targets: Dictionary = {}) -> GameState:
	var new_game_state := game_state.duplicate()
	new_game_state.chess_move_left_this_turn += 1
	return new_game_state

func get_card_id() -> StringName:
	return "one_extra_move"

func get_card_name() -> String:
	return "Extra Move!"

func get_card_description() -> String:
	return "Gives you one more Chess Move!"

func get_mana_cost() -> int:
	return 1

func get_action_string() -> String:
	return "Got an extra move!"
