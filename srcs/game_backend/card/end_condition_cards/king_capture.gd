extends EndConditionCard

func check(_game_state: GameState, _params :Dictionary) -> GameProgress.PROGRESS:
	var position := _game_state.current_position
	
	var black_king_gone := position.lookup_pieces(Piece.TYPE.KING, Piece.SIDE.BLACK).is_empty()
	var white_king_gone := position.lookup_pieces(Piece.TYPE.KING, Piece.SIDE.WHITE).is_empty()
	
	if white_king_gone and black_king_gone:
		return GameProgress.PROGRESS.DRAW
	
	if white_king_gone:
		return GameProgress.PROGRESS.BLACK_WIN_BY_END_CONDITION
	
	if black_king_gone:
		return GameProgress.PROGRESS.WHITE_WIN_BY_END_CONDITION
	
	return GameProgress.PROGRESS.CONTINUE

func get_card_name() -> String:
	return "Capture The King!"

func get_card_description() -> String:
	return "Capture the opponent king to win!"

func get_card_id() -> StringName:
	return "king_capture"

func get_end_message(side_won: Piece.SIDE, _params: Dictionary) -> String:
	return "%s captured the King!" % Piece.SIDE_STRING[side_won]
