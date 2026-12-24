extends EffectCard

func activate(game_state: GameState, side: Piece.SIDE = Piece.SIDE.WHITE, params := {}, _targets: Dictionary = {}) -> GameState:
	var new_game_state :GameState= game_state.duplicate()	
	var opponent := Piece.other_side(side)
	
	var own_hand := new_game_state.hand[side]
	var opponent_hand := new_game_state.hand[opponent]
	
	if own_hand.is_empty() or opponent_hand.is_empty():
		new_game_state.mana[side] += get_mana_cost()
		return new_game_state
	
	var random_self_instance :int= own_hand.pick_random()
	var random_opponent_instance :int= opponent_hand.pick_random()
	
	var self_type := new_game_state.get_card_from_id(random_self_instance).type_id
	var opponent_type := new_game_state.get_card_from_id(random_opponent_instance).type_id
	
	if self_type == opponent_type:
		new_game_state.mana[side] += 3 + get_mana_cost()
		return new_game_state
	
	new_game_state.remove_card_from_hand(side, random_self_instance)
	new_game_state.remove_card_from_hand(opponent, random_opponent_instance)
	
	new_game_state.add_card_to_hand(opponent_type, side, true)
	new_game_state.add_card_to_hand(self_type, opponent, true)
	return new_game_state

func get_mana_cost() -> int:
	return 2

func get_action_string() -> String:
	return "swapped a card!"

func get_card_id() -> StringName:
	return "random_swap_card"

func get_card_description() -> String:
	return """
	Randomly choose a card from each player's hand and swap them.
	If both cards are the same type, cancel the swap and gain 3 mana instead.
	""".dedent().strip_edges()

func get_card_name() -> String:
	return "Switcheroo"
