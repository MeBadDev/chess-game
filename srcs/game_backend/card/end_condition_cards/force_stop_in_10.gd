extends EndConditionCard

func check(_game_state: GameState) -> GameProgress.PROGRESS:
	if _game_state.moves_passed > 10:
		return GameProgress.PROGRESS.DRAW
	return GameProgress.PROGRESS.CONTINUE

func get_card_name() -> String:
	return "Stalemate in 10!"

func get_card_description() -> String:
	return "Prototype card, force stalemate after 10 moves!"

func get_card_id() -> StringName:
	return "force_stop_in_10"

func get_end_message(_side_won: Piece.SIDE) -> String:
	return "Forced draw, LMAO"
