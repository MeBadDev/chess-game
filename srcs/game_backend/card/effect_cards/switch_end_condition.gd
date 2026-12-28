extends EffectCard

func activate(game_state: GameState, _side: Piece.SIDE = Piece.SIDE.WHITE, _params := {}, _targets: Dictionary = {}) -> GameState:
	var new_game_state :GameState= game_state.duplicate()
	
	if CardCatalog.get_end_condition_ids().size() <= 1:
		return new_game_state
	
	var current_end_condition :StringName = new_game_state.end_condition.type_id if new_game_state.end_condition else &""
	new_game_state.end_condition = new_game_state.roll_end_condition(current_end_condition)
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
