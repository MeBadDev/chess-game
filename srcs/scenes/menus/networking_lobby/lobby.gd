extends Control

@onready var room_name_label :Label = $ColorRect/MarginContainer/VBoxContainer/RoomNameLabel
@onready var player_list :VBoxContainer = $ColorRect/MarginContainer/VBoxContainer/PlayerList
@onready var leave_button :Button = $ColorRect/MarginContainer/VBoxContainer/HBoxContainer/LeaveButton
@onready var start_button :Button = $ColorRect/MarginContainer/VBoxContainer/HBoxContainer/StartButton

@onready var game_scene :PackedScene = preload("res://srcs/scenes/board/game.tscn")

func _ready() -> void:
	Networking.room_updated.connect(_on_room_updated)
	Networking.kicked_from_room.connect(_on_kicked)
	Networking.game_start.connect(_on_game_start)
	leave_button.pressed.connect(_on_leave_pressed)
	start_button.pressed.connect(_on_start_pressed)
	_render_room(Networking.current_room)

func _on_room_updated(room: Room) -> void:
	_render_room(room)

func _render_room(room: Room) -> void:
	for child in player_list.get_children():
		child.queue_free()
	
	if room == null:
		return
	
	room_name_label.text = room.name
	
	var local_peer_id := Networking.player_profile.peer_id
	var is_host := room.owner.peer_id == local_peer_id
	start_button.visible = is_host
	
	for player in room.players:
		var row := HBoxContainer.new()
		
		var name_label := Label.new()
		name_label.text = player.username
		if player.peer_id == room.owner.peer_id:
			name_label.text += " (host)"
		name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(name_label)
		
		if is_host and player.peer_id != local_peer_id:
			var kick_button := Button.new()
			kick_button.text = "Kick"
			kick_button.pressed.connect(_on_kick_pressed.bind(player.peer_id))
			row.add_child(kick_button)
		
		player_list.add_child(row)

func _on_kick_pressed(peer_id: int) -> void:
	Networking.client.send_message(Packet.create("room", {
		"action": &"kick",
		"peer_id": peer_id
	}))

func _on_start_pressed() -> void:
	Networking.client.send_message(Packet.create("room", {"action": &"start"}))

func _on_game_start() -> void:
	get_tree().change_scene_to_packed(game_scene)
func _on_leave_pressed() -> void:
	Networking.client.send_message(Packet.create("room", {"action": &"leave"}))
	_return_to_list()

func _on_kicked() -> void:
	_return_to_list()

func _return_to_list() -> void:
	Networking.current_room = null
	Networking.current_room_id = -1
	get_tree().change_scene_to_file("res://srcs/scenes/menus/networking_lobby/MultiplayerList.tscn")
