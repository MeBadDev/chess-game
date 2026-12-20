extends Control

@onready var user_name_input :LineEdit= $ColorRect/MarginContainer/VBoxContainer/HBoxContainer/UsernameInput
@onready var room_name_input :LineEdit = $ColorRect/MarginContainer/VBoxContainer/VBoxContainer/HBoxContainer/RoomNameInput

@onready var room_cards_container :VBoxContainer = $ColorRect/MarginContainer/VBoxContainer/ScrollContainer/VBoxContainer
@onready var room_card_template :Button = $ColorRect/MarginContainer/VBoxContainer/ScrollContainer/VBoxContainer/RoomCard
@onready var confirm_username_btn :Button= $ColorRect/MarginContainer/VBoxContainer/HBoxContainer/ConfirmUsername
@onready var host_side_option :OptionButton = $ColorRect/MarginContainer/VBoxContainer/VBoxContainer/HBoxContainer/HostSideOption
@onready var create_room_btn :Button= $ColorRect/MarginContainer/VBoxContainer/VBoxContainer/HBoxContainer/CreateRoom

var _requested_profile :Profile

func _ready() -> void:
	host_side_option.clear()
	host_side_option.add_item(RoomConfig.host_side_name(RoomConfig.HOST_SIDE.RANDOM), RoomConfig.HOST_SIDE.RANDOM)
	host_side_option.add_item(RoomConfig.host_side_name(RoomConfig.HOST_SIDE.WHITE), RoomConfig.HOST_SIDE.WHITE)
	host_side_option.add_item(RoomConfig.host_side_name(RoomConfig.HOST_SIDE.BLACK), RoomConfig.HOST_SIDE.BLACK)
	await Networking.state_ready()
	Networking.client.get_channel("profile").connect(_profile_channel)
	Networking.room_list_received.connect(_on_room_list_received)
	Networking.joined_room.connect(_on_joined_room)
	_refresh_rooms()

func _refresh_rooms() -> void:
	if not Networking.client.connected_to_server:
		return
	Networking.client.send_message(Packet.create("room", {"action": &"fetch"}))

func _on_room_list_received(room_list: Array) -> void:
	for child in room_cards_container.get_children():
		if child == room_card_template:
			continue
		child.queue_free()
	
	for room_data :Dictionary in room_list:
		var owner_data :Dictionary = room_data.get("owner", {})
		var room_card := room_card_template.duplicate() as Button
		room_card.visible = true
		room_card.text = "%s (Hosted by %s)" % [
			room_data.get("name", "Room"),
			owner_data.get("username", "Player")
		]
		room_card.set_meta("room_id", room_data.get("id", -1))
		room_card.pressed.connect(_on_room_card_pressed.bind(room_card.get_meta("room_id")))
		room_cards_container.add_child(room_card)

func _on_room_card_pressed(room_id: int) -> void:
	Networking.client.send_message(Packet.create("room", {
		"action": &"join",
		"room_id": room_id
	}))

func _on_joined_room(_room: Room) -> void:
	get_tree().change_scene_to_file("res://srcs/scenes/menus/networking_lobby/Lobby.tscn")

func _profile_channel(data: Dictionary) -> void:
	var action :String= data.get("action")
	if action == "ack":
		if data.get("accepted", false):
			Networking.player_profile = _requested_profile

func _on_confirm_username_pressed() -> void:
	var username := user_name_input.text
	if username == Networking.player_profile.username:
		return
	_requested_profile = Networking.player_profile.duplicate(true)
	_requested_profile.username = username
	
	Networking.client.send_message(
		Packet.create("profile", _requested_profile.serialize())
	)

func _on_create_room_pressed() -> void:
	var room_name := room_name_input.text
	var host_side := host_side_option.get_selected_id()
	var new_room := Room.create(Networking.player_profile, room_name, 2, {
		"host_side": host_side
	})
	Networking.client.send_message(
		Packet.create("room", {
			"action": &"create",
			"room": new_room.serialize()
		})
	)
