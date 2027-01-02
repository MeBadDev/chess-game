extends RefCounted
class_name CardInputSpec

enum Type {
	NONE,
	PIECE_TYPE,
	SQUARE,
	BOARD_PIECE_ID,
	HAND_CARD,
	EFFECT_CARD_TYPE,
	KNOWN_END_CONDITION,
	END_CONDITION_TYPES
}

enum SelectionFilter {
	OWN_PIECE,
	ENEMY_PIECE,
	BOTH
}

var type: Type
var prompt :String
var min_select_count := 1
var max_select_count := 1
var selection_filter: SelectionFilter
var allowed_piece_types: Array[Piece.TYPE] = []


func serialize() -> Dictionary:
	return {
		"type": type,
		"prompt": prompt,
		"min_count": min_select_count,
		"max_count": max_select_count,
		"filter": selection_filter,
		"allowed_piece_types": allowed_piece_types
	}

static func deserialize(data: Dictionary) -> CardInputSpec:
	var spec := CardInputSpec.new()
	spec.type = data.get("type", Type.NONE)
	spec.prompt = data.get("prompt", "") 
	spec.min_select_count = data.get("min_count", 1)
	spec.max_select_count = data.get("max_count", 1)
	spec.selection_filter = data.get("filter", SelectionFilter.BOTH)
	spec.allowed_piece_types = data.get("allowed_piece_types", [])
	
	return spec
