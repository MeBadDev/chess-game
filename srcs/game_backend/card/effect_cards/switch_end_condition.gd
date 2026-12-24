extends EffectCard

func activate(game_state: GameState, _side: Piece.SIDE = Piece.SIDE.WHITE, params := {}, _targets: Dictionary = {}) -> GameState:
	var new_game_state :GameState= game_state.duplicate()
	
	var current_end_condition := new_game_state.end_condition.get_card_id()
	if CardCatalog.get_end_condition_ids().size() == 1:
		return new_game_state
	
	var random_end_condition :StringName= CardCatalog.get_end_condition_ids().pick_random()
	
	while random_end_condition == current_end_condition:
		random_end_condition = CardCatalog.get_end_condition_ids().pick_random()
	
	new_game_state.end_condition = CardCatalog.get_end_condition(random_end_condition)
	return new_game_state

func get_mana_cost() -> int:
	return 1

func get_card_id() -> StringName:
	return "switch_end_condition"

func get_card_name() -> String:
	return "Goalshift"

func get_card_description() -> String:
	return "Switch the current active End Condition to a random, different one."

func get_action_string() -> String:
	return "Replaced the old End Condition!"
