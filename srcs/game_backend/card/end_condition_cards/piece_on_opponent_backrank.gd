extends EndConditionCard

func check(_game_state: GameState, _params: Dictionary) -> GameProgress.PROGRESS:
	var new_game_state :GameState = _game_state.duplicate()
	var position := new_game_state.current_position
	
	var white_king_pos := position.lookup_pieces(Piece.TYPE.KING, Piece.SIDE.WHITE)
	var black_king_pos := position.lookup_pieces(Piece.TYPE.KING, Piece.SIDE.BLACK)
	
	for pos in white_king_pos:
		if pos.y == 7:
			return GameProgress.PROGRESS.WHITE_WIN_BY_END_CONDITION
	
	for pos in black_king_pos:
		if pos.y == 0:
			return GameProgress.PROGRESS.BLACK_WIN_BY_END_CONDITION
	
	return GameProgress.PROGRESS.CONTINUE

func get_end_message(side_won: Piece.SIDE, _params: Dictionary) -> String:
	return "%s brought their king to opponent back rank!" % Piece.SIDE_STRING[side_won]

func get_card_id() -> StringName:
	return &"king_to_backrank"

func get_card_name() -> String:
	return "King on back rank"

func get_card_description() -> String:
	return """Place your King on the opponent's back rank!

"If the King doesn't lead, how can he expect his subordinates to follow?" """
