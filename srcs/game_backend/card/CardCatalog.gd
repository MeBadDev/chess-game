extends RefCounted
class_name CardCatalog


const DEFAULT_EFFECT_TYPE :StringName = &"plus_2_mana"
const DEFAULT_END_CONDITION_TYPE :StringName = &"king_capture"


const EFFECT_CARD_DIR := "res://srcs/game_backend/card/effect_cards/"
const END_CONDITION_CARD_DIR := "res://srcs/game_backend/card/end_condition_cards/"
static var _effect_card_id :Dictionary[StringName, EffectCard] = {}

static var _end_condition_card_id: Dictionary[StringName, EndConditionCard] = {}

static func get_effect_cards() -> Dictionary[StringName, EffectCard]:
	if _effect_card_id.is_empty():
		var dir := DirAccess.open(EFFECT_CARD_DIR)
		
		for file in dir.get_files():
			if not file.ends_with(".gd"):
				continue
		
			var script_path := EFFECT_CARD_DIR.path_join(file)
			var script :GDScript= load(script_path)
			if script == null or script.is_abstract() or not script.can_instantiate():
				continue
			
			var raw_obj :Variant = script.new()
			
			if not raw_obj is EffectCard:
				continue
			
			var id := (raw_obj as EffectCard).get_card_id()
			_effect_card_id[id] = raw_obj
	
	return _effect_card_id

static func get_end_condition_cards() -> Dictionary[StringName, EndConditionCard]:
	if _end_condition_card_id.is_empty():
		var dir := DirAccess.open(END_CONDITION_CARD_DIR)
		
		for file in dir.get_files():
			if not file.ends_with(".gd"):
				continue
		
			var script_path := END_CONDITION_CARD_DIR.path_join(file)
			var script :GDScript= load(script_path)
			if script == null or script.is_abstract() or not script.can_instantiate():
				continue
			
			var raw_obj :Variant = script.new()
			
			if not raw_obj is EndConditionCard:
				continue
			
			var id := (raw_obj as EndConditionCard).get_card_id()
			_end_condition_card_id[id] = raw_obj
	
	return _end_condition_card_id

static func get_effect_card(type_id: StringName) -> EffectCard:
	return get_effect_cards().get(type_id)

static func get_end_condition(type_id: StringName) -> EndConditionCard:
	return get_end_condition_cards().get(type_id)

static func get_default_end_condition() -> EndConditionCard:
	return get_end_condition(DEFAULT_END_CONDITION_TYPE)

static func default_deck() -> Array[EffectCard]:
	var deck :Array[EffectCard] = []
	for _i in range(15):
		var random_id :StringName= get_effect_card_ids().pick_random()
		deck.push_back(get_effect_card(random_id))
	return deck


static func get_end_condition_ids() -> Array[StringName]:
	return get_end_condition_cards().keys()

static func get_effect_card_ids() -> Array[StringName]:
	return get_effect_cards().keys()
