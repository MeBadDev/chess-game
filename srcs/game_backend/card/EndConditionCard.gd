@abstract extends Card
class_name EndConditionCard

@abstract func check(_game_state: GameState) -> GameProgress.PROGRESS

func get_card_texture() -> Texture2D:
	return preload("res://srcs/textures/pieces/White/King White Outline 288px.png")
