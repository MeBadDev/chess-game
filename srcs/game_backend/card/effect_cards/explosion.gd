extends EffectCard



func activate(game_state: GameState, side: Piece.SIDE = Piece.SIDE.WHITE, params := {}, _targets: Dictionary = {}) -> GameState:
	var target_square :Vector2i = params.get("target", Vector2i.ZERO)
	
	var new_state :GameState = game_state.duplicate(true)
	for x in range(target_square.x - 1, target_square.x + 2):
		for y in range(target_square.y - 1, target_square.y + 2):
			var pos := Vector2i(x, y)
			if not ChessPosition.is_valid_square(pos):
				continue
			
			var piece_at_square := new_state.current_position.get_piece_at_pos(pos)
			if piece_at_square and piece_at_square.piece_type == Piece.TYPE.KING:
				continue
			
			new_state.current_position = new_state.current_position.remove_piece(pos)
	
	return new_state

func get_mana_cost() -> int:
	return 1

func get_action_string() -> String:
	return "awa"

func get_formated_description(params: Dictionary) -> String:
	var target_square :Vector2i = params.get("target", Vector2i.ZERO)
	var readable_name := ChessPosition.get_readable_square_name(target_square)
	return "Nuke %s and the surrounding 3x3 area. Kings are immune to explosions." % mark_special(readable_name)

func get_formated_action_string(params: Dictionary) -> String:
	var target_square :Vector2i = params.get("target", Vector2i.ZERO)
	var readable_name := ChessPosition.get_readable_square_name(target_square)
	
	return "nuked %s!" % readable_name
func get_card_description() -> String:
	return "Nuke a random 3x3 area! Kings are immune to explosions so you can't instant win :)"

func get_card_id() -> StringName:
	return "nuke_random_square"

func get_card_name() -> String:
	return "Explosion!"

func generate_params(_game_state :GameState, _side: Piece.SIDE, _rng: RandomNumberGenerator) -> Dictionary:
	var target_square := Vector2i(
		_rng.randi_range(0, 7),
		_rng.randi_range(0, 7)
	)
	
	return {
		"target": target_square
	}

func get_card_texture() -> Texture2D:
	return preload('res://srcs/assets/textures/cursor/kenney_cursor-pack/Vector/Outline/tool_bomb.svg')
