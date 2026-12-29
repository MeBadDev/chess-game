extends Node

var _players :Array[AudioStreamPlayer] = []
var _in_use_players :Array[AudioStreamPlayer] = []

func _init() -> void:
	create_players(16)

func create_players(size:= 8) -> void:
	for _i in size:
		var player := AudioStreamPlayer.new()
		add_child(player)
		_players.append(player)

func play(stream: AudioStream, volume_db := -1.5) -> void:
	var player := request_stream_player()
	if not player:
		return
	player.stream = stream
	player.volume_db = volume_db
	player.play()

func request_stream_player(free_when_finished := true) -> AudioStreamPlayer:
	for i in _players.size():
		var player := _players[i]
		if player in _in_use_players:
			continue
		
		_in_use_players.append(player)
		if free_when_finished:
			player.finished.connect(_on_player_stopped.bind(player), CONNECT_ONE_SHOT)
		return player
	return

func give_back_stream_player(player: AudioStreamPlayer) -> void:
	if not player in _players:
		return	
	_in_use_players.erase(player)

func _on_player_stopped(player: AudioStreamPlayer) -> void:
	_in_use_players.erase(player)
