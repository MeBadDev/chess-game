extends OpeningPosition

func get_opening_name() -> String:
	return "Bongcloud Countergambit: Hotbox Variation"

func get_opening_description() -> String:
	return "Forced draw by threefold repetition if both players are gentlemens!"

func get_opening_id() -> StringName:
	return &"bongcloud_hotbox"

func _init() -> void:
	position = {
		Piece.SIDE.WHITE: {
			Piece.TYPE.PAWN: encode_arr_as_vec(["a2", "b2", "c2", "d2", "e4", "f2", "g2", "h2"]),
			Piece.TYPE.ROOK: encode_arr_as_vec(["a1", "h1"]),
			Piece.TYPE.KNIGHT: encode_arr_as_vec(["b1", "g1"]),
			Piece.TYPE.BISHOP: encode_arr_as_vec(["c1", "f1"]),
			Piece.TYPE.KING: encode_arr_as_vec(["e2"]),
			Piece.TYPE.QUEEN: encode_arr_as_vec(["d1"])
		},
		Piece.SIDE.BLACK: {
			Piece.TYPE.PAWN: encode_arr_as_vec(["a7", "b7", "c7", "d7", "e5", "f7", "g7", "h7"]),
			Piece.TYPE.ROOK: encode_arr_as_vec(["a8", "h8"]),
			Piece.TYPE.KNIGHT: encode_arr_as_vec(["b8", "g8"]),
			Piece.TYPE.BISHOP: encode_arr_as_vec(["c8", "f8"]),
			Piece.TYPE.KING: encode_arr_as_vec(["e7"]),
			Piece.TYPE.QUEEN: encode_arr_as_vec(["d8"])
		}
	}
