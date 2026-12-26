extends Node

var server :Server
var is_server := false


const PORT = 58957
var client :Client
var websocket_url := "ws://localhost"

var player_profile := Profile.new()

var current_room :Room
var current_room_id := -1

signal _client_initialized
signal room_list_received(room_list: Array)
signal joined_room(room: Room)
signal room_updated(room: Room)
signal kicked_from_room
signal game_start

signal game_started(side: int, state: GameStateView)
signal game_opening_choice(openings: Array)
signal game_state_updated(state: GameStateView, event: StringName, event_data: Dictionary)
signal game_error(code: StringName, message: String)
signal game_ended(progress: int, state: GameStateView)


func state_ready() -> void:
	if not is_node_ready():
		await ready
	if client == null:
		await _client_initialized
	if not client.connected_to_server:
		await client.connected
	return

func _promote_to_main() -> void:
	var tree := get_tree()
	get_parent().remove_child.call_deferred(self)
	await tree_exited
	tree.change_scene_to_node(self)
func _start_server() -> void:
	server = Server.new()
	is_server = true
	add_child(server)
	server.start(PORT)
	
	var plugins :Array[ServerPlugin]= [PlayerProfilePlugin.new(), RoomsPlugin.new(), GamePlugin.new()]
	
	for plugin in plugins:
		server.register_plugin(plugin)
	server.finish_register_plugin()
	
	_promote_to_main()
func _ready() -> void:
	if DisplayServer.get_name() == "headless":
		_start_server()
	else:
		client = Client.new()
		add_child(client)
		client.connect_to_server(websocket_url, PORT)

		_client_initialized.emit()
		Networking.client.register_channel("profile").connect(_profile_channel)
		Networking.client.register_channel("room").connect(_room_channel)
		Networking.client.register_channel("game").connect(_game_channel)
		
		await client.connected



func _profile_channel(data: Dictionary) -> void:
	var action :String= data.get("action")
	
	if action == "update":
		player_profile = Profile.deserialize(data.get("profile"))

func _room_channel(data: Dictionary) -> void:
	var action :String = data.get("action", "")
	
	match action:
		"list":
			room_list_received.emit(data.get("list", []))
		"ack":
			if data.get("accepted", false):
				current_room = Room.deserialize(data.get("room", {}))
				current_room_id = current_room.id
				joined_room.emit(current_room)
		"update":
			current_room = Room.deserialize(data.get("room", {}))
			current_room_id = current_room.id
			room_updated.emit(current_room)
		"kicked":
			current_room = null
			current_room_id = -1
			kicked_from_room.emit()
		"start":
			game_start.emit()


func _game_channel(data: Dictionary) -> void:
	var action := StringName(data.get("action", &""))
	
	match action:
		&"started":
			game_started.emit(
				int(data.get("side", Piece.SIDE.WHITE)),
				GameStateView.deserialize(data.get("state", {}))
			)
		&"opening_choice":
			game_opening_choice.emit(data.get("openings", []))
		&"state":
			game_state_updated.emit(
				GameStateView.deserialize(data.get("state", {})),
				StringName(data.get("event", &"")),
				data.get("event_data", {})
			)
		&"error":
			game_error.emit(
				StringName(data.get("code", &"")),
				str(data.get("message", ""))
			)
		&"ended":
			game_ended.emit(
				int(data.get("progress", 0)),
				GameStateView.deserialize(data.get("state", {}))
			)


func send_game_action(action: StringName, payload: Dictionary = {}) -> void:
	if client == null:
		return
	var data := payload.duplicate()
	data["action"] = action
	client.send_message(Packet.create(&"game", data))

func clear_room_state() -> void:
	current_room = null
	current_room_id = -1

func leave_active_game() -> void:
	if is_server:
		return
	
	if current_room_id == -1:
		clear_room_state()
		return
	client.send_message(Packet.create(
		"room",
		{
			"action": &"leave"
		}
	))
	
	clear_room_state()
