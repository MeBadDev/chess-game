@abstract extends Card
class_name EndConditionCard

@abstract func check(_game_state: GameState, _params :Dictionary) -> GameProgress.PROGRESS

@abstract func get_end_message(side_won: Piece.SIDE, _params :Dictionary) -> String

func generate_params(_game_state: GameState, _rng: RandomNumberGenerator) -> Dictionary:
	return {}

func get_card_texture() -> Texture2D:
	return preload("res://srcs/assets/textures/pieces/White/King White Outline 288px.png")

func get_display_params(state_view: GameStateView, params: Dictionary) -> Dictionary:
	return params
