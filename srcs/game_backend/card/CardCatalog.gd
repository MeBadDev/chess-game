extends RefCounted
class_name CardCatalog


const DEFAULT_EFFECT_TYPE :StringName = &"plus_2_mana"
const DEFAULT_END_CONDITION_TYPE :StringName = &"king_capture"


static var _effect_card_id :Dictionary[StringName, GDScript] = {
	&"plus_2_mana": Plus2Mana,
	&"one_extra_turn": OneExtraMove
}

static var _end_condition_card_id: Dictionary[StringName, GDScript] = {
	&"force_stop_in_10": ForceStopIn10,
	&"king_capture": KingCapture
}



static func get_effect_card(type_id: StringName) -> EffectCard:
	return _effect_card_id.get(type_id).new()


static func get_end_condition(type_id: StringName) -> EndConditionCard:
	return _end_condition_card_id.get(type_id).new()

static func get_default_end_condition() -> EndConditionCard:
	return get_end_condition(DEFAULT_END_CONDITION_TYPE)

static func default_deck() -> Array[StringName]:
	var deck :Array[StringName] = []
	for i in range(8):
		deck.append(&"plus_2_mana")
	for i in range(7):
		deck.append(&"one_extra_turn")
	
	return deck


static func get_end_condition_ids() -> Array[StringName]:
	return _end_condition_card_id.keys()
