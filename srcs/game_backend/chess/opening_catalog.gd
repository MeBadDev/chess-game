extends RefCounted
class_name OpeningCatalog


static var OPENINGS :Dictionary[StringName, GDScript] = {
	&"standard": OpeningPosition,
	&"fools_mate": FoolsMate,
	&"four_knights_italian": FourKnightsGame,
	&"najdorf_sicilian": SicilianNajdorf
}


static func has_opening(opening_id: StringName) -> bool:
	return OPENINGS.has(opening_id)


static func create(opening_id: StringName) -> OpeningPosition:
	var script :GDScript = OPENINGS.get(opening_id)
	if script == null:
		return null
	return script.new() as OpeningPosition


static func get_ids() -> Array[StringName]:
	var ids :Array[StringName] = []
	for opening_id: StringName in OPENINGS:
		ids.append(opening_id)
	return ids


static func pick_random_id() -> StringName:
	var ids := get_ids()
	return ids.pick_random()

static func get_by_id(id:StringName) -> OpeningPosition:
	return create(id)

static func list_for_choice() -> Array[Dictionary]:
	var entries :Array[Dictionary] = []
	for opening_id: StringName in OPENINGS:
		var opening := create(opening_id)
		if opening == null:
			continue
		entries.append({
			"id": opening_id,
			"name": opening.name,
			"description": opening.description
		})
	return entries

static func get_choices(rng_seed: int, opening_counts := 3) -> Array[StringName]:
	var rng := RandomNumberGenerator.new()
	rng.seed = rng_seed
	var choices :Array[StringName] = []
	
	
	var openings := get_ids()
	
	if openings.size() < opening_counts:
		push_error("You can't request that many openings!")
		return []
	for i in opening_counts:
		var random_opening :StringName = openings[rng.randi_range(0, openings.size() - 1)]
		while random_opening in choices:
			random_opening = openings[rng.randi_range(0, openings.size() - 1)]

		choices.append(random_opening)
	
	return choices
