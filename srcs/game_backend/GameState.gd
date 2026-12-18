extends Resource
class_name GameState


const PROGRESS := GameProgress.PROGRESS
@export_storage var current_progress :GameProgress.PROGRESS = GameProgress.PROGRESS.CONTINUE
@export_storage var current_position :ChessPosition
@export_storage var end_condition :EndConditionCard
@export_storage var current_side := Piece.SIDE.WHITE
@export_storage var chess_move_left_this_turn := 1
@export_storage var moves_passed := 0
@export_storage var deck :Array[int] = []
@export_storage var cards :Dictionary[int, CardInstance] = {}
@export_storage var hand :Dictionary[Piece.SIDE, Array] = {
	Piece.SIDE.WHITE: [],
	Piece.SIDE.BLACK: []
}
@export_storage var mana :Dictionary[Piece.SIDE, int] = {
	Piece.SIDE.WHITE: 0,
	Piece.SIDE.BLACK: 0
}

@export_storage var _next_card_instance_id := 1


func add_card(type_id: StringName) -> CardInstance:
	var instance := CardInstance.new()
	instance.instance_id = _next_card_instance_id
	_next_card_instance_id += 1
	instance.type_id = type_id
	cards[instance.instance_id] = instance
	return instance


func add_card_to_deck(type_id: StringName) -> int:
	var instance := add_card(type_id)
	deck.append(instance.instance_id)
	return instance.instance_id


func add_card_to_hand(type_id: StringName, side: Piece.SIDE) -> int:
	var instance := add_card(type_id)
	hand[side].append(instance.instance_id)
	return instance.instance_id


func draw(side: Piece.SIDE, amount: int) -> void:
	for i in amount:
		if deck.is_empty():
			return
		var instance_id :int = deck.pop_back()
		hand[side].append(instance_id)


func get_card_instance(instance_id: int) -> CardInstance:
	return cards.get(instance_id)


func has_card_in_hand(side: Piece.SIDE, instance_id: int) -> bool:
	return hand[side].has(instance_id)


func remove_card_from_hand(side: Piece.SIDE, instance_id: int) -> bool:
	var index :int = hand[side].find(instance_id)
	if index == -1:
		return false
	hand[side].remove_at(index)
	return true


func get_hand_entries(side: Piece.SIDE) -> Array[Dictionary]:
	var entries :Array[Dictionary] = []
	for instance_id: int in hand[side]:
		var instance :CardInstance = cards.get(instance_id)
		if instance:
			entries.append(instance.serialize())
	return entries


func serialize_for(viewer_side: Piece.SIDE, revealed: Array[Dictionary] = []) -> Dictionary:
	var opponent := Piece.other_side(viewer_side)
	return {
		"viewer": int(viewer_side),
		"current_side": int(current_side),
		"progress": int(current_progress),
		"position": current_position.serialize() if current_position else {},
		"end_condition": end_condition.get_card_id() if end_condition else &"",
		"move_left": chess_move_left_this_turn,
		"mana": [mana[Piece.SIDE.WHITE], mana[Piece.SIDE.BLACK]],
		"hand": get_hand_entries(viewer_side),
		"opponent_hand_count": hand[opponent].size(),
		"deck_count": deck.size(),
		"revealed": revealed
	}
