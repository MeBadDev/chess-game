extends Control

@onready var room_name_label :Label = $ColorRect/VBoxContainer/MarginContainer2/PanelContainer/VBoxContainer/RoomNameLabel
@onready var leave_button :Button = $ColorRect/VBoxContainer/MarginContainer/VBoxContainer/HBoxContainer/LeaveButton
@onready var start_button :Button = $ColorRect/VBoxContainer/MarginContainer/VBoxContainer/HBoxContainer/StartButton

@onready var game_scene :PackedScene = preload("res://srcs/scenes/game/game.tscn")

@onready var local_player_name_label :Label= $ColorRect/VBoxContainer/MarginContainer/VBoxContainer/PlayerList/FirstPlayerContainer/HBoxContainer/PlayerName
@onready var opponent_player_name_label :Label= $ColorRect/VBoxContainer/MarginContainer/VBoxContainer/PlayerList/SecondPlayerContainer/HBoxContainer/PlayerName

@onready var local_player_title_label :Label = $ColorRect/VBoxContainer/MarginContainer/VBoxContainer/PlayerList/FirstPlayerContainer/HBoxContainer/PlayerTitle
@onready var opponent_player_title_label :Label = $ColorRect/VBoxContainer/MarginContainer/VBoxContainer/PlayerList/SecondPlayerContainer/HBoxContainer/PlayerTitle
var opponent :Profile
var local_player :Profile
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
	opponent = null
	local_player = null
	if room == null:
		return
	
	room_name_label.text = room.name
	
	var is_host := room.owner.peer_id == Networking.player_profile.peer_id
	start_button.visible = is_host
	
	for player in room.players:
		if player.peer_id == Networking.player_profile.peer_id:
			local_player = player
		else:
			opponent = player
	
	if not opponent:
		# if opponent does not exists, player must be host
		local_player_name_label.text = Networking.player_profile.username
		local_player_title_label.text = "(The Majesty)"
		
		opponent_player_name_label.text = "Waiting for player..."
		opponent_player_title_label.text = ""
		return
	local_player_name_label.text = local_player.username
	opponent_player_name_label.text = opponent.username
	
	if is_host:
		local_player_title_label.text = "(The Majesty)"
		opponent_player_title_label.text = "(Traitor)"
	else:
		local_player_title_label.text = "(The Liberator)"
		opponent_player_title_label.text = "(The Tyrant)"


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
