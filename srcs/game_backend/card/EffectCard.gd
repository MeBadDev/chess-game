@tool
@abstract extends Card
class_name EffectCard


@export var mana_cost := 1

@abstract func activate(game_state: GameState, _side: Piece.SIDE = Piece.SIDE.WHITE, _targets: Dictionary = {}) -> GameState
