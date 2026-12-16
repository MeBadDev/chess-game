extends EffectCard
class_name Plus2Mana

func _init() -> void:
	name = "2 Mana"
	description = "prototype card, instantly gives you 2 more mana"
	mana_cost = 0

func activate(game_state: GameState, _side: Piece.SIDE = Piece.SIDE.WHITE, _targets: Dictionary = {}) -> GameState:
	var new_game_state := game_state.duplicate()
	new_game_state.mana[_side] += 2
	return new_game_state
