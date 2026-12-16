@tool
extends EndConditionCard
class_name ForceStopIn10

func _init() -> void:
	name = "Stalemate in 10!"
	description = "Prototype card, force stalemate after 10 moves!"
	type_id = "force_stop_in_10"

func check(_game_state: GameState) -> GameProgress.PROGRESS:
	if _game_state.moves_passed > 10:
		return GameProgress.PROGRESS.STALEMATE
	return GameProgress.PROGRESS.CONTINUE
