extends Node

var _players :Array[AudioStreamPlayer] = []
var _in_use_players :Array[AudioStreamPlayer] = []

func _ready() -> void:
	create_players(8)

func create_players(size:= 8) -> void:
	for _i in size:
		var player := AudioStreamPlayer.new()
		add_child(player)
		_players.append(player)
		player.finished.connect(_on_player_stopped.bind(player))

func play(stream: AudioStream) -> void:
	for i in _players.size():
		var player := _players[i]
		if player in _in_use_players:
			continue
		
		_in_use_players.append(player)
		player.stream = stream
		player.play()

func _on_player_stopped(player: AudioStreamPlayer) -> void:
	_in_use_players.erase(player)
