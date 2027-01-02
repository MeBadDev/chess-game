extends EffectCard

func attempt_get_empty_square(pos: ChessPosition) -> Vector2i:
	var empty_square := Vector2i(
		randi_range(0, 7),
		randi_range(0, 7)
	)
	
	while pos.get_piece_at_pos(empty_square) != null:
		empty_square = Vector2i(
		randi_range(0, 7),
		randi_range(0, 7)
	)
	
	return empty_square
func activate(game_state: GameState, side: Piece.SIDE = Piece.SIDE.WHITE, params:= {}, _targets: Dictionary = {}) -> GameState:
	var new_game_state :GameState= game_state.duplicate(true)
	var pos := new_game_state.current_position
	new_game_state.current_position = pos.create_piece(
		attempt_get_empty_square(pos),
		Piece.TYPE.DUCK,
		Piece.SIDE.NEITHER
	)
	
	return new_game_state

func get_mana_cost() -> int:
	return 1

func get_action_string() -> String:
	return "summoned a... brick???"

func get_card_id() -> StringName:
	return "summon_brick"

func get_card_name() -> String:
	return "Brick Summon"

func get_card_description() -> String:
	return "Summons a literal brick on a random, empty square. The only way to remove a brick is by bombing it."
