@abstract extends Card
class_name EffectCard


@abstract func activate(game_state: GameState, side: Piece.SIDE = Piece.SIDE.WHITE, params:= {}, _targets: Dictionary = {}) -> GameState

@abstract func get_mana_cost() -> int

@abstract func get_action_string() -> String

func get_card_texture() -> Texture2D:
	return preload("res://srcs/assets/textures/ui_icons/Purple Lighting 2nd Outline 64px.png")

func get_formated_action_string(params: Dictionary) -> String:
	return get_action_string()

func generate_params(_game_state :GameState, _side: Piece.SIDE, _rng: RandomNumberGenerator) -> Dictionary:
	return {}

func get_input_specs(_side: Piece.SIDE, _params: Dictionary) -> Array[CardInputSpec]:
	return []
