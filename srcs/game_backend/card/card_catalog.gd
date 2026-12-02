extends RefCounted
class_name CardCatalog


const DEFAULT_EFFECT_TYPE :StringName = &"effect_card"
const DEFAULT_END_CONDITION_TYPE :StringName = &"checkmate"

static var _definitions :Dictionary[StringName, Card] = {}


static func _ensure_loaded() -> void:
	if not _definitions.is_empty():
		return

	var effect_card := EffectCard.new()
	effect_card.type_id = DEFAULT_EFFECT_TYPE
	effect_card.name = "Effect Card"
	effect_card.description = "A generic effect card."
	effect_card.mana_cost = 1
	_definitions[DEFAULT_EFFECT_TYPE] = effect_card

	var end_condition := EndConditionCard.new()
	end_condition.type_id = DEFAULT_END_CONDITION_TYPE
	end_condition.name = "Checkmate"
	end_condition.description = "Win by checkmating the opponent."
	_definitions[DEFAULT_END_CONDITION_TYPE] = end_condition


static func get_card(type_id: StringName) -> Card:
	_ensure_loaded()
	return _definitions.get(type_id)


static func get_effect_card(type_id: StringName) -> EffectCard:
	return get_card(type_id) as EffectCard


static func get_end_condition(type_id: StringName) -> EndConditionCard:
	return get_card(type_id) as EndConditionCard


static func get_default_end_condition() -> EndConditionCard:
	return get_end_condition(DEFAULT_END_CONDITION_TYPE)


static func build_default_deck() -> Array[StringName]:
	var deck :Array[StringName] = []
	deck.resize(15)
	deck.fill(DEFAULT_EFFECT_TYPE)
	return deck


static func get_end_condition_ids() -> Array[StringName]:
	_ensure_loaded()
	var ids :Array[StringName] = []
	for type_id: StringName in _definitions:
		if _definitions[type_id] is EndConditionCard:
			ids.append(type_id)
	return ids
