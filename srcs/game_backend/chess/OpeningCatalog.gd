extends RefCounted
class_name OpeningCatalog

const OPENING_PATH := "res://srcs/game_backend/chess/starting_positions/"
static var _openings :Dictionary[StringName, GDScript] = {}

static func get_openings() -> Dictionary[StringName, GDScript]:
	if _openings.is_empty():
		var dir := DirAccess.open(OPENING_PATH)
		
		for file in dir.get_files():
			if not file.ends_with(".gd"):
				continue
		
			var script_path := OPENING_PATH.path_join(file)
			var script :GDScript= load(script_path)
			
			if script == null or script.is_abstract() or not script.can_instantiate():
				continue
			
			var raw_obj :Variant = script.new()
			
			if not raw_obj is OpeningPosition:
				continue
			
			var position_id := (raw_obj as OpeningPosition).get_opening_id()
			_openings[position_id] = script
	
	return _openings
static func has_opening(opening_id: StringName) -> bool:
	return get_openings().has(opening_id)


static func create(opening_id: StringName) -> OpeningPosition:
	var script :GDScript = get_openings().get(opening_id)
	if script == null:
		return null
	return script.new() as OpeningPosition


static func get_ids() -> Array[StringName]:
	var ids :Array[StringName] = []
	for opening_id: StringName in get_openings():
		ids.append(opening_id)
	return ids


static func pick_random_id() -> StringName:
	var ids := get_ids()
	return ids.pick_random()

static func get_by_id(id:StringName) -> OpeningPosition:
	return create(id)

static func list_for_choice() -> Array[Dictionary]:
	var entries :Array[Dictionary] = []
	for opening_id: StringName in get_openings():
		var opening := create(opening_id)
		if opening == null:
			continue
		entries.append({
			"id": opening_id,
			"name": opening.get_opening_name(),
			"description": opening.get_opening_description()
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
