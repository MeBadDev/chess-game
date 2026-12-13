extends ServerPlugin
class_name RoomsPlugin

var rooms :Dictionary[int, Room] = {}
var peer_room :Dictionary[int, int] = {}
var profile_plugin :PlayerProfilePlugin
var game_plugin :GamePlugin
var _next_room_id := 1

func _init() -> void:
	plugin_name = "Rooms Manager"
	plugin_description = "Manages rooms"
	plugin_channels = ["room"]
	plugin_id = &"rooms"

func plugin_inited() -> void:
	server.get_channel("room").connect(_room_channel_message_received)
	server.peer_disconnected.connect(_on_peer_disconnected)
	profile_plugin = server.plugins["profiles"]
	game_plugin = server.plugins["game"]

func _on_peer_disconnected(peer_id: int, _code: int, _reason: String) -> void:
	_leave_room(peer_id)

func send_room_list_to_peer(peer: int) -> void:
	server.send_to_peer(peer, Packet.create("room", {
		"action": "list",
		"list": _serialized_room_list()
	}))

func _serialized_room_list() -> Array[Dictionary]:
	var serialized_rooms :Array[Dictionary] = []
	for room: Room in rooms.values():
		serialized_rooms.append(room.serialize())
	return serialized_rooms

func _broadcast_room_list() -> void:
	server.broadcast(Packet.create("room", {
		"action": "list",
		"list": _serialized_room_list()
	}))

func _broadcast_to_room(room: Room, packet: Packet, exclude_peer: int = -1) -> void:
	for player in room.players:
		if player.peer_id == exclude_peer:
			continue
		server.send_to_peer(player.peer_id, packet)

func _send_room_update(room: Room, exclude_peer: int = -1) -> void:
	_broadcast_to_room(room, Packet.create("room", {
		"action": "update",
		"room": room.serialize()
	}), exclude_peer)

func _send_ack(peer: int, accepted: bool, room: Room = null) -> void:
	var data :Dictionary = {
		"action": "ack",
		"accepted": accepted
	}
	if room != null:
		data["room"] = room.serialize()
	server.send_to_peer(peer, Packet.create("room", data))

func _get_room_of(peer: int) -> Room:
	if not peer_room.has(peer):
		return null
	return rooms.get(peer_room[peer], null)

func _room_channel_message_received(peer: int, msg: Dictionary) -> void:
	var action :StringName = msg.get("action", &"")
	
	match action:
		&"fetch":
			send_room_list_to_peer(peer)
		&"create":
			_handle_create(peer, msg)
		&"join":
			_handle_join(peer, msg)
		&"leave":
			_leave_room(peer)
		&"kick":
			_handle_kick(peer, msg)
		&"start":
			_handle_start(peer)

func _handle_create(peer: int, msg: Dictionary) -> void:
	var player_profile := profile_plugin.get_by_peer_id(peer)
	
	if player_profile == null or not msg.get("room") is Dictionary:
		_send_ack(peer, false)
		return
	
	var requested_room := Room.deserialize(msg.get("room"))
	
	if requested_room.owner == null or requested_room.owner.peer_id != peer:
		_send_ack(peer, false)
		return
	
	_leave_room(peer)
	
	var room := Room.new()
	room.id = _next_room_id
	_next_room_id += 1
	room.name = requested_room.name
	room.owner = player_profile
	room.config = requested_room.config
	room.player_limit = requested_room.player_limit
	room.players.append(player_profile)
	
	rooms[room.id] = room
	peer_room[peer] = room.id
	
	_send_ack(peer, true, room)
	_broadcast_room_list()

func _handle_join(peer: int, msg: Dictionary) -> void:
	var player_profile := profile_plugin.get_by_peer_id(peer)
	var room_id :int = msg.get("room_id", -1)
	
	if player_profile == null or not rooms.has(room_id):
		_send_ack(peer, false)
		return
	
	var room :Room = rooms[room_id]
	
	if room.has_player(peer) or room.players.size() >= room.player_limit:
		_send_ack(peer, false)
		return
	
	_leave_room(peer)
	
	room.players.append(player_profile)
	peer_room[peer] = room.id
	
	_send_ack(peer, true, room)
	_send_room_update(room)
	_broadcast_room_list()

func _leave_room(peer: int) -> void:
	if game_plugin:
		game_plugin.on_player_left(peer)
	
	if not peer_room.has(peer):
		return
	
	var room_id :int = peer_room[peer]
	peer_room.erase(peer)
	
	if not rooms.has(room_id):
		return
	
	var room :Room = rooms[room_id]
	room.remove_player(peer)
	
	if room.players.is_empty():
		rooms.erase(room_id)
		_broadcast_room_list()
		return
	
	if room.owner.peer_id == peer:
		room.owner = room.players[0]
	
	_send_room_update(room)
	_broadcast_room_list()

func _handle_kick(peer: int, msg: Dictionary) -> void:
	var room := _get_room_of(peer)
	
	if room == null or room.owner.peer_id != peer:
		_send_ack(peer, false)
		return
	
	var target :int = msg.get("peer_id", -1)
	
	if target == peer or not room.has_player(target):
		return
	
	room.remove_player(target)
	peer_room.erase(target)
	if game_plugin:
		game_plugin.on_player_left(target)
	
	server.send_to_peer(target, Packet.create("room", {"action": "kicked"}))
	_send_room_update(room)
	_broadcast_room_list()

func _handle_start(peer: int) -> void:
	var room := _get_room_of(peer)
	
	if room == null or room.owner.peer_id != peer:
		return
	if room.players.size() != 2:
		_send_ack(peer, false)
		return
	if game_plugin == null or not game_plugin.start_game(room):
		_send_ack(peer, false)
		return
	
	_broadcast_to_room(room, Packet.create("room", {"action": "start"}))
