extends EndConditionCard
class_name ForceStopIn10

func check(_game_state: GameState) -> GameProgress.PROGRESS:
	if _game_state.moves_passed > 10:
		return GameProgress.PROGRESS.STALEMATE
	return GameProgress.PROGRESS.CONTINUE
