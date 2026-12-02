extends RefCounted
class_name Room

@export_storage var id := -1
@export_storage var name := "Awesome Room"
@export_storage var owner : Profile
@export_storage var players :Array[Profile]
@export_storage var player_limit: int = 2
@export_storage var config :Dictionary = RoomConfig.default()

static func create(room_owner: Profile, room_name :String, room_limit: int, room_config :Dictionary = {}) -> Room:
	var room := Room.new()
	room.owner = room_owner
	room.name = room_name
	room.player_limit = room_limit
	room.config = RoomConfig.sanitize(room_config)
	room.players.append(room_owner)
	return room	

func has_player(peer_id: int) -> bool:
	for player in players:
		if player.peer_id == peer_id:
			return true
	return false

func remove_player(peer_id: int) -> void:
	for i in players.size():
		if players[i].peer_id == peer_id:
			players.remove_at(i)
			return

func serialize() -> Dictionary:
	return {
		"id": id,
		"name": name,
		"owner": owner.serialize(),
		"players": Profile.serialize_array(players),
		"player_limit": player_limit,
		"config": config
	}
	
static func deserialize(dict: Dictionary) -> Room:
	var room := Room.new()
	
	room.id = dict.get("id", -1)
	room.name = dict.get("name", "Awesome Room")
	room.owner = Profile.deserialize(dict.get("owner"))
	room.players = Profile.deserialize_array(dict.get("players", []))
	room.player_limit = dict.get("player_limit", 2)
	room.config = RoomConfig.sanitize(dict.get("config", {}))
	
	return room
