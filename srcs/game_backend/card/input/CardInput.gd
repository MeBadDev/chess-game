extends RefCounted
class_name CardInput

var _selected :Array
var _specs: CardInputSpec

var SELECTION_TYPE: Dictionary[CardInputSpec.Type, Variant] = {
	CardInputSpec.Type.PIECE_TYPE: Piece.TYPE,
	CardInputSpec.Type.SQUARE: TYPE_VECTOR2I,
	CardInputSpec.Type.BOARD_PIECE_ID: TYPE_INT,
	CardInputSpec.Type.HAND_CARD: TYPE_INT,
	CardInputSpec.Type.EFFECT_CARD_TYPE: TYPE_STRING_NAME,
	CardInputSpec.Type.KNOWN_END_CONDITION: TYPE_INT,
	CardInputSpec.Type.END_CONDITION_TYPES: TYPE_STRING_NAME
}

func select(obj: Variant) -> void:
	if _specs.type == CardInputSpec.Type.NONE:
		return
	if _selected.size() >= _specs.max_select_count:
		return
	
	if not is_correct_type(obj):
		return
	
	if obj in _selected:
		return
	
	_selected.append(obj)

func remove_from_selection(obj: Variant) -> void:
	_selected.erase(obj)

func get_selected() -> Array:
	return _selected.duplicate()

func is_valid(view: GameStateView) -> bool:

	if _specs.type == CardInputSpec.Type.NONE:
		return true
	
	if _selected.size() < _specs.min_select_count or _selected.size() > _specs.max_select_count:
		return false
	
	for i in _selected.size():
		var item :Variant = _selected[i]
		if not is_correct_type(item):
			return false
	
		if _specs.type == CardInputSpec.Type.SQUARE:
			var pos :Vector2i = item
			if not ChessPosition.is_valid_square(pos):
				return false
		
		elif _specs.type == CardInputSpec.Type.BOARD_PIECE_ID:
			var piece_id :int = item
			var side := view.viewer
			var current_position := view.position
			
			var piece_pos := current_position.get_piece_position(piece_id)
			
			if not ChessPosition.is_valid_square(piece_pos):
				return false
			
			var piece := current_position.get_piece_at_pos(piece_pos)
			if not piece:
				return false
			
			if _specs.selection_filter == _specs.SelectionFilter.OWN_PIECE:
				if piece.piece_side != side:
					return false
			
			elif _specs.selection_filter == _specs.SelectionFilter.ENEMY_PIECE:
				if piece.piece_side != Piece.other_side(side):
					return false
		elif _specs.type == CardInputSpec.Type.HAND_CARD:
			var card_id :int = item
			var cards := view.hand
			
			if not is_card_in_hand(card_id, cards):
				return false
		
		elif _specs.type == CardInputSpec.Type.EFFECT_CARD_TYPE:
			var type_id :String = String(item)
			if CardCatalog.get_effect_card(type_id) == null:
				return false
		
		elif _specs.type == CardInputSpec.Type.END_CONDITION_TYPES:
			var type_id :String = String(item)
			if CardCatalog.get_end_condition(type_id) == null:
				return false
	
	return true

static func create(specs: CardInputSpec) -> CardInput:
	var input := CardInput.new()
	input._specs = specs
	
	return input

func serialize() -> Dictionary:
	return {
		"specs": _specs.serialize(),
		"selection": _selected
	}

static func deserialize(data: Dictionary) -> CardInput:
	var specs :CardInputSpec = CardInputSpec.deserialize(
		data.get("specs", {})
	)
	
	var input := create(specs)
	var selections :Array[Variant] = data.get("selection")
	var seen := []
	for item: Variant in selections:
		if item in seen:
			continue
		seen.append(item)
	return input

func is_card_in_hand(card_id: int, hand: Array[Dictionary]) -> bool:
	for card_data in hand:
		var card := EffectCardInstance.deserialize(card_data)
		if card.instance_id == card_id:
			return true
	
	return false

func is_correct_type(obj: Variant) -> bool:
	var supposed_type :Variant = SELECTION_TYPE[_specs.type]
	
	# check if is custom enum
	if typeof(supposed_type) == TYPE_DICTIONARY:
		return typeof(obj) == TYPE_INT and obj in supposed_type.values()
	
	# check if is built in type
	elif supposed_type is Variant.Type:
		return typeof(obj) == supposed_type
	
	# check if is a custom class
	else:
		return is_instance_of(obj, supposed_type)
	return false
