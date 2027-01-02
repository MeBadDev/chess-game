extends Resource
class_name GameState


const PROGRESS := GameProgress.PROGRESS
@export_storage var current_progress :GameProgress.PROGRESS = GameProgress.PROGRESS.CONTINUE
@export_storage var current_position :ChessPosition
@export_storage var end_condition :EndConditionCardInstance
@export_storage var current_side := Piece.SIDE.WHITE
@export_storage var chess_move_left_this_turn := 1
@export_storage var moves_passed := 0
@export_storage var deck :Array[int] = []
@export_storage var cards :Dictionary[int, EffectCardInstance] = {}
@export_storage var hand :Dictionary[Piece.SIDE, Array] = {
	Piece.SIDE.WHITE: [],
	Piece.SIDE.BLACK: []
}
@export_storage var mana :Dictionary[Piece.SIDE, int] = {
	Piece.SIDE.WHITE: 0,
	Piece.SIDE.BLACK: 0
}
@export_storage var appeared_end_condition :Array[int]

@export_storage var _next_effect_instance_id := 1
@export_storage var _next_end_condition_instance_id := 1
var _rng := RandomNumberGenerator.new()

func _init() -> void:
	_rng.seed = randi()
func add_card(type_id: StringName, instance_id := -1) -> EffectCardInstance:
	var instance := EffectCardInstance.new()
	if instance_id == -1:
		instance.instance_id = _next_effect_instance_id
		_next_effect_instance_id += 1
	else:
		instance.instance_id = instance_id
	instance.type_id = type_id
	cards[instance.instance_id] = instance
	return instance


func add_card_to_deck(type_id: StringName) -> int:
	var instance := add_card(type_id)
	deck.append(instance.instance_id)
	return instance.instance_id


func add_card_to_hand(type_id: StringName, side: Piece.SIDE, generate_params := false, instance_id: int = -1) -> int:
	var instance := add_card(type_id, instance_id)
	hand[side].append(instance.instance_id)
	
	if generate_params:
		var card := CardCatalog.get_effect_card(type_id)
		instance.params = card.generate_params(self, side, _rng)
	
	
	return instance.instance_id


func draw(side: Piece.SIDE, amount: int) -> void:
	for i in amount:
		if deck.is_empty():
			return
		var instance_id :int = deck.pop_back()
		var instance := get_card_instance(instance_id)
		if instance:
			var card := CardCatalog.get_effect_card(instance.type_id)
			instance.params = card.generate_params(self, side, _rng)
		hand[side].append(instance_id)


func get_card_instance(instance_id: int) -> EffectCardInstance:
	return get_card_from_id(instance_id)


func has_card_in_hand(side: Piece.SIDE, instance_id: int) -> bool:
	return hand[side].has(instance_id)


func remove_card_from_hand(side: Piece.SIDE, instance_id: int) -> bool:
	var index :int = hand[side].find(instance_id)
	if index == -1:
		return false
	hand[side].remove_at(index)
	return true

func get_card_from_id(id: int) -> EffectCardInstance:
	var instance :EffectCardInstance = cards.get(id, null)
	return instance

func get_hand_entries(side: Piece.SIDE) -> Array[Dictionary]:
	var entries :Array[Dictionary] = []
	for instance_id: int in hand[side]:
		var instance :EffectCardInstance = get_card_from_id(instance_id)
		if instance:
			entries.append(instance.serialize())
	return entries

func create_end_condition(type_id: StringName) -> EndConditionCardInstance:
	var card := CardCatalog.get_end_condition(type_id)
	if not card:
		return null
	
	var instance := EndConditionCardInstance.new()
	instance.type_id = type_id
	instance.params = card.generate_params(self, _rng)
	instance.instance_id = _next_end_condition_instance_id
	_next_end_condition_instance_id += 1
	
	
	return instance


func roll_end_condition(exclude_type_id: StringName = &"") -> EndConditionCardInstance:
	var ids := CardCatalog.get_end_condition_ids()
	if exclude_type_id != &"" and ids.size() > 1:
		ids.erase(exclude_type_id)
	var chosen_id :StringName = ids.pick_random()
	return create_end_condition(chosen_id)
