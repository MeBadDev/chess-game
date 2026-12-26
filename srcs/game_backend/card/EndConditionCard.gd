@abstract extends Card
class_name EndConditionCard

@abstract func check(_game_state: GameState) -> GameProgress.PROGRESS

@abstract func get_end_message(side_won: Piece.SIDE) -> String

func get_card_texture() -> Texture2D:
	return preload("res://srcs/assets/textures/pieces/White/King White Outline 288px.png")
