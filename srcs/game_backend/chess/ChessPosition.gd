extends RefCounted


class_name ChessPosition


var position :Dictionary[Piece.SIDE, Dictionary] = {}:
	set(new_pos):
		position = new_pos
		_sync_piece_ids()
		_rebuild_square_lookup()

var position_lookup_dict :Dictionary[Vector2i,Piece] = {}
var id_lookup_dict :Dictionary[Vector2i, int] = {}
var side_to_move :Piece.SIDE = Piece.SIDE.WHITE

var castling_right :Dictionary[Piece.SIDE, Dictionary] = {
	Piece.SIDE.WHITE: {
		Piece.BOARD_SIDE.KING_SIDE: true,
		Piece.BOARD_SIDE.QUEEN_SIDE: true,
	},
	Piece.SIDE.BLACK: {
		Piece.BOARD_SIDE.KING_SIDE: true,
		Piece.BOARD_SIDE.QUEEN_SIDE: true,
	}
}

# since only 1 pawn can be en passanted, we can store that as a single int
var _en_passant_possible :int = -1

var _next_piece_id := 1

func is_en_passant_possible(file: int) -> bool:
	return _en_passant_possible == file


func mark_en_passant_possible(file: int, possible: bool = true) -> void:
	if file < 0 or file > 7:
		push_error("Out of range!")
	
	if not possible:
		_en_passant_possible = -1
		return
	_en_passant_possible = file

func mark_en_passant_impossible() -> void:
	_en_passant_possible = -1




static func encode_arr_as_vec(arr: Array[String]) -> Array[Vector2i]:
	var vec_arr :Array[Vector2i] = []
	
	
	for pos in arr:
		vec_arr.append(encode_as_vec(pos))
	
	return vec_arr


static func encode_as_vec(square: String) -> Vector2i:
	if len(square) != 2:
		push_error("Length of square string must be 2!")
		return -Vector2i.ONE
	var x := square[0].unicode_at(0) - "a".unicode_at(0)
	var y := int(square[1]) - 1
	
	if x < 0 or x > 7 or y < 0 or y > 7:
		push_error("Out of range! got (%s, %s)" % [x, y])
		return -Vector2i.ONE

	return Vector2i(x, y)


static func get_rank(rank: int) -> Array[Vector2i]:
	if rank < 0 or rank > 7:
		push_error("Out of range!")
		return []
	var arr :Array[Vector2i] = []
	
	for i in 8:
		arr.append(Vector2i(i, rank))
	
	return arr

static func get_file(file: int) -> Array[Vector2i]:
	if file < 0 or file > 7:
		push_error("Out of range!")
		return []
	var arr :Array[Vector2i] = []
	
	for i in 8:
		arr.append(Vector2i(file, i))
	
	return arr


func _rebuild_square_lookup() -> void:
	var lookup: Dictionary[Vector2i, Piece] = {}

	for side: Piece.SIDE in position:
		var by_type: Dictionary = position[side]
		for type: Piece.TYPE in by_type:
			var squares: Array[Vector2i] = by_type[type]
			for square: Vector2i in squares:
				var piece_id :int= id_lookup_dict.get(square, -1)
				var piece := Piece.create(type, side, piece_id)
				lookup[square] = piece

	position_lookup_dict = lookup

func move_piece(from: Vector2i, to: Vector2i) -> ChessPosition:
	if not is_valid_square(from) or not is_valid_square(to):
		push_error("Position out of range: [%s, %s]" % [from, to])
		return _clone()
	
	var next_pos := _clone()
	var moving_piece := next_pos.get_piece_at_pos(from)
	if moving_piece == null:
		return next_pos
	
	var moving_id := moving_piece.piece_id
	var moving_type := moving_piece.piece_type
	var moving_side := moving_piece.piece_side
	
	next_pos._remove_piece_from_buckets(to)
	next_pos.id_lookup_dict.erase(to)
	next_pos._remove_piece_from_buckets(from)
	next_pos.id_lookup_dict.erase(from)
	next_pos._add_piece_to_buckets(to, moving_type, moving_side)
	next_pos.id_lookup_dict[to] = moving_id
	
	next_pos._sync_piece_ids()
	next_pos._rebuild_square_lookup()
	return next_pos
func change_piece_type(pos: Vector2i, new_type: Piece.TYPE) -> ChessPosition:
	var next_pos := _clone()
	var piece := next_pos.get_piece_at_pos(pos)
	if piece == null:
		return next_pos
	
	next_pos._remove_piece_from_buckets(pos)
	next_pos._add_piece_to_buckets(pos, new_type, piece.piece_side)
	next_pos._rebuild_square_lookup()
	return next_pos


func remove_piece(pos: Vector2i) -> ChessPosition:
	if not is_valid_square(pos):
		push_error("Position out of range: %s" % pos)
		return _clone()
	if get_piece_at_pos(pos) == null:
		return _clone()
	var next_pos := _clone()
	next_pos._remove_piece_from_buckets(pos)
	next_pos._sync_piece_ids()
	next_pos._rebuild_square_lookup()
	return next_pos


func create_piece(pos: Vector2i, piece_type: Piece.TYPE, piece_side: Piece.SIDE) -> ChessPosition:
	if not is_valid_square(pos):
		push_error("Position out of range: %s" % pos)
		return _clone()
	
	var next_pos := _clone()
	next_pos._remove_piece_from_buckets(pos)
	next_pos.id_lookup_dict.erase(pos)
	next_pos._add_piece_to_buckets(pos, piece_type, piece_side)
	next_pos._sync_piece_ids()
	next_pos._rebuild_square_lookup()
	return next_pos

static func is_valid_square(pos: Vector2i) -> bool:
	return pos.x >= 0 and pos.x <= 7 and pos.y >= 0 and pos.y <= 7


func serialize() -> Dictionary:
	return {
		"side_to_move": int(side_to_move),
		"position": position,
		"id_dict": id_lookup_dict,
		"next_id": _next_piece_id,
		"castling_right": castling_right,
		"en_passant": _en_passant_possible
	}

static func get_readable_square_name(square: Vector2i) -> String:
	if not ChessPosition.is_valid_square(square):
		return "INVALID"
	const x = ["a", "b", "c", "d", "e", "f", "g", "h"]
	
	return "%s%d" % [x[square.x], square.y + 1]

static func deserialize(data: Dictionary) -> ChessPosition:
	var new_position := ChessPosition.new()
	new_position.side_to_move = int(data.get("side_to_move", Piece.SIDE.WHITE)) as Piece.SIDE
	
	var id_dict :Dictionary= data.get("id_dict")
	new_position.id_lookup_dict = id_dict
	
	var next_id :int = data.get("next_id")
	new_position._next_piece_id = next_id
	
	var raw_position :Dictionary = data.get("position", {})
	var typed_position :Dictionary[Piece.SIDE, Dictionary] = {}
	for side_key: Piece.SIDE in raw_position:
		var raw_by_type :Dictionary = raw_position[side_key]
		var by_type :Dictionary = {}
		for type_key: Piece.TYPE in raw_by_type:
			by_type[int(type_key)] = raw_by_type[type_key]
		typed_position[int(side_key)] = by_type
	new_position.position = typed_position

	var raw_castling :Dictionary = data.get("castling_right", {})
	var typed_castling :Dictionary[Piece.SIDE, Dictionary] = {}
	for side_key:Piece.SIDE in raw_castling:
		var raw_rights :Dictionary = raw_castling[side_key]
		var rights :Dictionary = {}
		for board_side_key: Piece.SIDE in raw_rights:
			rights[int(board_side_key)] = bool(raw_rights[board_side_key])
		typed_castling[int(side_key)] = rights
	new_position.castling_right = typed_castling

	new_position._en_passant_possible = int(data.get("en_passant", -1))
	return new_position

func get_piece_at_pos(pos: Vector2i) -> Piece:
	var piece :Piece= position_lookup_dict.get(pos)
	return piece

func lookup_pieces(type: Piece.TYPE, side: Piece.SIDE) -> Array[Vector2i]:
	var squares :Array[Vector2i]= position.get(side, {}).get(type, [])
	return squares.duplicate()

func get_legal_moves(from: Vector2i) -> Array[Vector2i]:
	var piece := get_piece_at_pos(from)
	
	if piece == null:
		return []
	
	var piece_side := piece.piece_side
	var other_side := Piece.other_side(piece_side)
	var rank := from.y + 1
	#var file := from.x + 1
	
	var legal_moves :Array[Vector2i] = []
	if piece.piece_type == piece.TYPE.PAWN:
			if piece_side == Piece.SIDE.BLACK:
				var one_step := Vector2i(from.x, from.y - 1)
				var two_step := Vector2i(from.x, from.y - 2)
				if is_valid_square(one_step) and get_piece_at_pos(one_step) == null:
					legal_moves.append(one_step)
					if rank == 7 and is_valid_square(two_step) and get_piece_at_pos(two_step) == null:
						legal_moves.append(two_step)

				for dx: int in [-1, 1]:
					var capture_square := Vector2i(from.x + dx, from.y - 1)
					if is_valid_square(capture_square):
						var target_piece := get_piece_at_pos(capture_square)
						if target_piece != null and target_piece.piece_side == Piece.SIDE.WHITE:
							legal_moves.append(capture_square)

			elif piece_side == Piece.SIDE.WHITE:
				var one_step := Vector2i(from.x, from.y + 1)
				var two_step := Vector2i(from.x, from.y + 2)
				if is_valid_square(one_step) and get_piece_at_pos(one_step) == null:
					legal_moves.append(one_step)
					if rank == 2 and is_valid_square(two_step) and get_piece_at_pos(two_step) == null:
						legal_moves.append(two_step)

				for dx: int in [-1, 1]:
					var capture_square := Vector2i(from.x + dx, from.y + 1)
					if is_valid_square(capture_square):
						var target_piece := get_piece_at_pos(capture_square)
						if target_piece != null and target_piece.piece_side == Piece.SIDE.BLACK:
							legal_moves.append(capture_square)
	elif piece.piece_type == piece.TYPE.BISHOP:
		var directions :Array[Vector2i]= [
			Vector2i(-1, -1),
			Vector2i(1, -1),
			Vector2i(-1, 1),
			Vector2i(1, 1),
		]

		for dir in directions:
			var target_square := from + dir
			while is_valid_square(target_square):
				var piece_on_target := get_piece_at_pos(target_square)
				if piece_on_target == null:
					legal_moves.append(target_square)
				else:
					if piece_on_target.piece_side == other_side:
						legal_moves.append(target_square)
					break
				target_square += dir
	
	elif piece.piece_type == piece.TYPE.ROOK:
		var directions :Array[Vector2i]= [
			Vector2i(1, 0),
			Vector2i(0, 1),
			Vector2i(-1, 0),
			Vector2i(0, -1),
		]

		for dir in directions:
			var target_square := from + dir
			while is_valid_square(target_square):
				var piece_on_target := get_piece_at_pos(target_square)
				if piece_on_target == null:
					legal_moves.append(target_square)
				else:
					if piece_on_target.piece_side == other_side:
						legal_moves.append(target_square)
					break
				target_square += dir
	
	elif piece.piece_type == piece.TYPE.QUEEN:
		var directions :Array[Vector2i]= [
			Vector2i(1, 0),
			Vector2i(0, 1),
			Vector2i(-1, 0),
			Vector2i(0, -1),
			Vector2i(-1, -1),
			Vector2i(1, -1),
			Vector2i(-1, 1),
			Vector2i(1, 1),
		]

		for dir in directions:
			var target_square := from + dir
			while is_valid_square(target_square):
				var piece_on_target := get_piece_at_pos(target_square)
				if piece_on_target == null:
					legal_moves.append(target_square)
				else:
					if piece_on_target.piece_side == other_side:
						legal_moves.append(target_square)
					break
				target_square += dir
	
	elif piece.piece_type == piece.TYPE.KING:
		var directions :Array[Vector2i]= [
			Vector2i(1, 0),
			Vector2i(0, 1),
			Vector2i(-1, 0),
			Vector2i(0, -1),
			Vector2i(-1, -1),
			Vector2i(1, -1),
			Vector2i(-1, 1),
			Vector2i(1, 1),
		]
		
		for direction in directions:
			var target_pos :Vector2i= from + direction
			if is_valid_square(target_pos):
				var piece_on_pos := get_piece_at_pos(target_pos)
				if piece_on_pos == null or piece_on_pos and piece_on_pos.piece_side != piece_side:
					legal_moves.append(target_pos)
	
	elif piece.piece_type == piece.TYPE.KNIGHT:
		var targets :Array[Vector2i]= [
			Vector2i(1, 2),
			Vector2i(1, -2),
			Vector2i(-1, 2),
			Vector2i(-1, -2),
			Vector2i(2, 1),
			Vector2i(2, -1),
			Vector2i(-2, 1),
			Vector2i(-2, -1)
		]
		
		for target in targets:
			var target_pos :Vector2i= from + target
			if is_valid_square(target_pos):
				var piece_on_pos := get_piece_at_pos(target_pos)
				if piece_on_pos == null or piece_on_pos and piece_on_pos.piece_side != piece_side:
					legal_moves.append(target_pos)
	
	return legal_moves

func is_move_legal(from: Vector2i, to: Vector2i) -> bool:
	return (to in get_legal_moves(from))

func get_piece_id_at(pos: Vector2i) -> int:
	return id_lookup_dict.get(pos, -1)

func get_piece_position(id: int) -> Vector2i:
	for square in id_lookup_dict:
		if id_lookup_dict[square] == id:
			return square
	return Vector2i(-1, -1)

func _clone() -> ChessPosition:
	var copy := ChessPosition.new()
	copy.side_to_move = side_to_move
	copy._en_passant_possible = _en_passant_possible
	copy.castling_right = castling_right.duplicate(true)
	copy.id_lookup_dict = id_lookup_dict.duplicate(true)
	copy._next_piece_id = _next_piece_id
	var cloned_position: Dictionary[Piece.SIDE, Dictionary] = {}
	for side: Piece.SIDE in position:
		var inner_copy: Dictionary = {}
		var by_type: Dictionary = position[side]
		for type: Piece.TYPE in by_type:
			var squares: Array[Vector2i] = by_type[type]
			inner_copy[type] = squares.duplicate()
		cloned_position[side] = inner_copy

	copy.position = cloned_position
	return copy

func _sync_piece_ids() -> void:
	var occupied := get_occupied_squares()
	for square: Vector2i in id_lookup_dict.keys():
		if not occupied.has(square):
			id_lookup_dict.erase(square)
	
	for x in 8:
		for y in 8:
			var square := Vector2i(x, y)
			if occupied.has(square) and not id_lookup_dict.has(square):
				id_lookup_dict[square] = _next_piece_id
				_next_piece_id += 1
	
func _remove_piece_from_buckets(pos: Vector2i) -> void:
	for side: Piece.SIDE in position:
		var by_type: Dictionary = position[side]
		for type: Piece.TYPE in by_type:
			var squares: Array[Vector2i] = by_type[type]
			var index := squares.find(pos)
			if index != -1:
				squares.remove_at(index)
				return


func _add_piece_to_buckets(pos: Vector2i, piece_type: Piece.TYPE, piece_side: Piece.SIDE) -> void:
	if not position.has(piece_side):
		position[piece_side] = {}
	
	var by_type: Dictionary = position[piece_side]
	if not by_type.has(piece_type):
		var new_squares: Array[Vector2i] = []
		by_type[piece_type] = new_squares
	
	var squares: Array[Vector2i] = by_type[piece_type]
	if not squares.has(pos):
		squares.append(pos)

func get_occupied_squares() -> Dictionary[Vector2i, bool]:
	var occupied : Dictionary[Vector2i, bool] = {}
	for side: Piece.SIDE in position:
		var by_type: Dictionary = position[side]
		for type: Piece.TYPE in by_type:
			var squares :Array[Vector2i] = by_type[type]
			for square in squares:
				occupied[square] = true
	return occupied
