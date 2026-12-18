extends EndConditionCard

func check(_game_state: GameState) -> GameProgress.PROGRESS:
	var position := _game_state.current_position
	
	var black_king_gone := position.lookup_piece(Piece.TYPE.KING, Piece.SIDE.BLACK).is_empty()
	var white_king_gone := position.lookup_piece(Piece.TYPE.KING, Piece.SIDE.WHITE).is_empty()
	
	if white_king_gone and black_king_gone:
		return GameProgress.PROGRESS.DRAW_BY_MIRACLE
	
	if white_king_gone:
		return GameProgress.PROGRESS.BLACK_WIN_BY_KING_CAPTURE
	
	if black_king_gone:
		return GameProgress.PROGRESS.WHITE_WIN_BY_KING_CAPTURE
	
	return GameProgress.PROGRESS.CONTINUE

func get_card_name() -> String:
	return "Capture The King!"

func get_card_description() -> String:
	return "Capture the opponent king to win!"

func get_card_id() -> StringName:
	return "king_capture"
