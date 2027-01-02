extends EndConditionCard

func check(_game_state: GameState, params :Dictionary) -> GameProgress.PROGRESS:
	var turns :int = int(params.get("turns", 10))
	var started_at :int = int(params.get("started_at", 0))
	var turns_passed := _game_state.moves_passed - started_at
	if turns_passed >= turns:
		return GameProgress.PROGRESS.DRAW_BY_END_CONDITION
	return GameProgress.PROGRESS.CONTINUE

func get_card_name() -> String:
	return "Force Draw!"

func generate_params(_game_state: GameState, _rng: RandomNumberGenerator) -> Dictionary:
	return {
		"turns": _rng.randi_range(5, 15),
		"started_at": _game_state.moves_passed
	}

func get_card_description() -> String:
	return "Force a draw in %s moves!" % mark_special("random int between 5 and 15")

func get_formated_description(params: Dictionary) -> String:
	var turns_left :int = params.get("turns_left", 5)
	return "Forced draw in %s moves! this card was made purely to annoy ur opponent if they're winning :)" % mark_special(str(turns_left))

func get_display_params(state_view: GameStateView, params: Dictionary) -> Dictionary:
	var display_param := params.duplicate(true)
	var turns :int = int(params.get("turns", 10))
	var started_at :int = int(params.get("started_at", 0))

	display_param["turns_left"] = maxi(turns - (state_view.moves_passed - started_at), 0)
	return display_param

func get_formatted_name(params: Dictionary) -> String:
	var turns :int = int(params.get("turns", 10))
	return "Draw in %d!" % turns
func get_card_id() -> StringName:
	return "force_stop_in_10"

func get_end_message(_side_won: Piece.SIDE, params: Dictionary) -> String:
	return "Forced draw after %s moves, LMAO" % params.get("turns")

func get_card_texture() -> Texture2D:
	return preload('res://srcs/assets/textures/cursor/kenney_cursor-pack/Vector/Outline/progress_CW_50.svg')
