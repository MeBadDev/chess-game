extends EffectCard

func activate(game_state: GameState, side: Piece.SIDE = Piece.SIDE.WHITE, params:= {}, _targets: Dictionary = {}) -> GameState:
	var new_game_state := game_state.duplicate(true)
	var pawns :Array[Vector2i]= new_game_state.current_position.lookup_pieces(Piece.TYPE.PAWN, side)
	pawns.shuffle()
	
	var amount :int = params.get("amount", 2)
	for i in amount:
		var pos := pawns[i]
		new_game_state.current_position = new_game_state.current_position.remove_piece(pos)
		
		if i == 0:
			new_game_state.current_position = new_game_state.current_position.create_piece(pos, Piece.TYPE.QUEEN, side)
	return new_game_state

func get_mana_cost() -> int:
	return 0

func generate_params(_game_state :GameState, _side: Piece.SIDE, _rng: RandomNumberGenerator) -> Dictionary:
	return {
		"amount": _rng.randi_range(2, 5)
	}

func get_action_string() -> String:
	return "Sacrificed half of their pawns to summon a new queen!"

func get_card_id() -> StringName:
	return "sacrifice_pawns"

func get_card_name() -> String:
	return "Pawn Sacrifice!"

func get_card_description() -> String:
	return "Summon a new queen by sacrificing 2 to 5 pawns! The new queen will be summoned at a position previously occupied by a sacrificed pawn."

func get_formated_action_string(params: Dictionary) -> String:
	var amount :int= params.get("amount", 100)
	return "Exchanged %d pawns for a new queen!" % amount
