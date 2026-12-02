extends Card
class_name EndConditionCard

func check(_game_state: GameState) -> GameProgress.PROGRESS:
	return GameProgress.PROGRESS.CONTINUE
