extends RefCounted
class_name GameStateView

var viewer : Piece.SIDE
var current_side : Piece.SIDE
var progress: GameProgress.PROGRESS
var position :ChessPosition
var end_condition_id: StringName
var chess_move_left_this_turn: int = 0
var mana :Dictionary[Piece.SIDE, int] = {
	Piece.SIDE.WHITE: 0,
	Piece.SIDE.BLACK: 0
}
## hand is an Array of serialized CardInstance
var hand :Array[Dictionary]
var opponent_hand_count: int
var deck_count: int
var revealed: Dictionary[Piece.SIDE, Dictionary]
var phase: GamePhase.PHASE

func serialize() -> Dictionary[String, Variant]:
	return {
		"viewer": int(viewer),
		"current_side": int(current_side),
		"progress": int(progress),
		"position": position.serialize() if position else {},
		"end_condition_id": end_condition_id,
		"chess_move_left_this_turn": chess_move_left_this_turn,
		"mana": mana,
		"hand": hand,
		"opponent_hand_count": opponent_hand_count,
		"deck_count": deck_count,
		"phase": phase
	}

static func create_from_state(state: GameState, for_side: Piece.SIDE) -> GameStateView:
	var opponent := Piece.other_side(for_side)
	var view := GameStateView.new()
	
	view.viewer = for_side
	view.current_side = state.current_side
	view.progress = state.current_progress
	view.position = state.current_position
	view.end_condition_id = state.end_condition.get_card_id()
	view.chess_move_left_this_turn = state.chess_move_left_this_turn
	view.mana = {
		Piece.SIDE.WHITE: state.mana[Piece.SIDE.WHITE],
		Piece.SIDE.BLACK: state.mana[Piece.SIDE.BLACK]
	}
	view.hand = state.get_hand_entries(for_side)
	view.opponent_hand_count = state.hand[opponent].size()
	view.deck_count = state.deck.size()
	
	return view
static func deserialize(raw_data: Dictionary) -> GameStateView:
	var view := GameStateView.new()
	view.viewer = raw_data.get("viewer")
	view.current_side = raw_data.get("current_side")
	view.progress = raw_data.get("progress")
	view.position = ChessPosition.deserialize(raw_data.get("position"))
	view.end_condition_id = raw_data.get("end_condition_id")
	view.chess_move_left_this_turn = raw_data.get("chess_move_left_this_turn")
	
	view.mana = raw_data.get("mana")
	view.hand = raw_data.get("hand")
	view.opponent_hand_count = raw_data.get("opponent_hand_count")
	view.deck_count = raw_data.get("deck_count")
	view.phase = raw_data.get("phase")
	
	return view
