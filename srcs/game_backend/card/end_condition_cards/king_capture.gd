@tool

extends EndConditionCard
class_name KingCapture

func _init() -> void:
	name = "Capture The King!"
	description = "Capture the opponent king to win!"
	type_id = "king_capture"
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
