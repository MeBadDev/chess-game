extends RefCounted
class_name Piece


enum SIDE {
	WHITE,
	BLACK,
	NEITHER
}

enum TYPE {
	PAWN,
	ROOK,
	KNIGHT,
	BISHOP,
	KING,
	QUEEN,
	DUCK
}

enum BOARD_SIDE {
	KING_SIDE,
	QUEEN_SIDE
}

const VALUE :Dictionary[TYPE, int] = {
	TYPE.PAWN: 1,
	TYPE.ROOK: 5,
	TYPE.KNIGHT: 3,
	TYPE.BISHOP: 3,
	TYPE.QUEEN: 9
}

const SIDE_STRING :Dictionary[SIDE, String] = {
	SIDE.WHITE: "White",
	SIDE.BLACK: "Black",
	SIDE.NEITHER: "Neither"
}
@export var piece_type: TYPE

@export var piece_side: SIDE

var piece_id := -1


static func other_side(side: Piece.SIDE) -> Piece.SIDE:
	return Piece.SIDE.BLACK if side == Piece.SIDE.WHITE else Piece.SIDE.WHITE

static func create(type: TYPE, side: SIDE, id := -1) -> Piece:
	var new_piece := Piece.new()
	new_piece.piece_type = type
	new_piece.piece_side = side
	new_piece.piece_id = id
	
	return new_piece
