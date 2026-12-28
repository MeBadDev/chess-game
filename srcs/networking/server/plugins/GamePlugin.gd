extends ServerPlugin
class_name GamePlugin


signal game_started(room_id: int)
signal opening_chosen(room_id: int, opening_id: StringName)
signal turn_started(room_id: int, side: Piece.SIDE)
signal card_played(room_id: int, side: Piece.SIDE, instance_id: int)
signal piece_moved(room_id: int, from: Vector2i, to: Vector2i)
signal game_ended(room_id: int, progress: int)




class GameSession extends RefCounted:
	var rng_seed :int
	var room_id := -1
	var state :GameState
	var sides :Dictionary[int, Piece.SIDE] = {}
	var peer_by_side :Dictionary[Piece.SIDE, int] = {}
	var phase :GamePhase.PHASE = GamePhase.PHASE.CHOOSE_OPENING
	var revealed :Array[Dictionary] = []


var games :Dictionary[int, GameSession] = {}
var peer_game :Dictionary[int, int] = {}
var rooms_plugin :RoomsPlugin


func _init() -> void:
	plugin_name = "Game Manager"
	plugin_description = "Owns authoritative game state and the game channel"
	plugin_channels = [&"game"]
	plugin_id = &"game"


func plugin_inited() -> void:
	server.get_channel(&"game").connect(_on_game_message)
	server.peer_disconnected.connect(_on_peer_disconnected)
	rooms_plugin = server.plugins["rooms"]


func start_game(room: Room) -> bool:
	if games.has(room.id):
		return false
	if room.players.size() != 2:
		return false

	var host_peer := room.owner.peer_id
	var guest_peer := -1
	for player in room.players:
		if player.peer_id != host_peer:
			guest_peer = player.peer_id
			break
	if guest_peer == -1:
		return false

	var host_side := int((room.config.get("host_side", RoomConfig.HOST_SIDE.WHITE) as RoomConfig.HOST_SIDE))
	if host_side == RoomConfig.HOST_SIDE.RANDOM:
		host_side = randi() % 2

	var host_piece_side := Piece.SIDE.WHITE if host_side == RoomConfig.HOST_SIDE.WHITE else Piece.SIDE.BLACK
	var guest_piece_side := Piece.other_side(host_piece_side)

	var state := GameState.new()
	state.current_position = StandardPosition.new()
	state.current_side = Piece.SIDE.WHITE
	state.current_progress = GameProgress.PROGRESS.CONTINUE
	state.end_condition = state.roll_end_condition()

	for card in CardCatalog.default_deck():
		state.add_card_to_deck(card.get_card_id())
	state.deck.shuffle()
	state.draw(Piece.SIDE.WHITE, 3)
	state.draw(Piece.SIDE.BLACK, 3)

	var session := GameSession.new()
	session.room_id = room.id
	session.state = state
	session.sides = {
		host_peer: host_piece_side,
		guest_peer: guest_piece_side
	}
	session.peer_by_side = {
		host_piece_side: host_peer,
		guest_piece_side: guest_peer
	}
	session.phase = GamePhase.PHASE.CHOOSE_OPENING
	session.rng_seed = randi()
	games[room.id] = session
	peer_game[host_peer] = room.id
	peer_game[guest_peer] = room.id

	for peer_id: int in session.sides:
		_send_started(session, peer_id)
	_send_opening_choice(session)

	game_started.emit(room.id)
	return true


func on_player_left(peer_id: int) -> void:
	var session := _get_session(peer_id)
	if session == null:
		return

	if session.phase != GamePhase.PHASE.ENDED:
		session.state.current_progress = GameProgress.PROGRESS.ABORTED
		session.phase = GamePhase.PHASE.ENDED
		_broadcast_ended(session, peer_id)

	_cleanup_session(session)


func _on_peer_disconnected(peer_id: int, _code: int, _reason: String) -> void:
	on_player_left(peer_id)


func _get_session(peer_id: int) -> GameSession:
	if not peer_game.has(peer_id):
		return null
	return games.get(peer_game[peer_id])


func _cleanup_session(session: GameSession) -> void:
	for peer_id: int in session.sides:
		peer_game.erase(peer_id)
	games.erase(session.room_id)


func _get_state_for_side(session: GameSession, side: Piece.SIDE) -> Dictionary:
	var view := GameStateView.create_from_state(session.state, side)
	view.phase = session.phase
	return view.serialize()


func _send_started(session: GameSession, peer_id: int) -> void:
	var side :Piece.SIDE = session.sides[peer_id]
	server.send_to_peer(peer_id, Packet.create(&"game", {
		"action": &"started",
		"side": int(side),
		"phase": int(session.phase),
		"state": _get_state_for_side(session, side)
	}))


func _send_opening_choice(session: GameSession) -> void:
	var black_peer :int = session.peer_by_side.get(Piece.SIDE.BLACK, -1)
	if black_peer == -1:
		return
	var rng_seed := session.rng_seed
	server.send_to_peer(black_peer, Packet.create(&"game", {
		"action": &"opening_choice",
		"openings": OpeningCatalog.get_choices(rng_seed, 3)
	}))


func _broadcast_state(session: GameSession, event: StringName = &"", event_data: Dictionary = {}) -> void:
	for peer_id: int in session.sides:
		var side :Piece.SIDE = session.sides[peer_id]
		server.send_to_peer(peer_id, Packet.create(&"game", {
			"action": &"state",
			"event": event,
			"event_data": event_data,
			"state": _get_state_for_side(session, side)
		}))


func _send_state(session: GameSession, peer_id: int) -> void:
	var side :Piece.SIDE = session.sides[peer_id]
	server.send_to_peer(peer_id, Packet.create(&"game", {
		"action": &"state",
		"event": &"resync",
		"event_data": {},
		"state": _get_state_for_side(session, side)
	}))


func _broadcast_ended(session: GameSession, exclude_peer: int = -1) -> void:
	for peer_id: int in session.sides:
		if peer_id == exclude_peer:
			continue
		var side :Piece.SIDE = session.sides[peer_id]
		server.send_to_peer(peer_id, Packet.create(&"game", {
			"action": &"ended",
			"progress": int(session.state.current_progress),
			"state": _get_state_for_side(session, side)
		}))
	game_ended.emit(session.room_id, int(session.state.current_progress))


func _send_error(peer_id: int, code: StringName, message: String) -> void:
	server.send_to_peer(peer_id, Packet.create(&"game", {
		"action": &"error",
		"code": code,
		"message": message
	}))


func _on_game_message(peer_id: int, msg: Dictionary) -> void:
	var raw_action :Variant = msg.get("action")
	if not (raw_action is StringName):
		_send_error(peer_id, &"INVALID_ACTION", "Missing or invalid action.")
		return

	var action := StringName(raw_action)
	match action:
		&"choose_opening":
			_handle_choose_opening(peer_id, msg)
		&"play_card":
			_handle_play_card(peer_id, msg)
		&"play_move":
			_handle_play_move(peer_id, msg)
		&"request_state":
			_handle_request_state(peer_id)
		&"surrender":
			_handle_surrender(peer_id)
		_:
			_send_error(peer_id, &"UNKNOWN_ACTION", "Unknown game action `%s`." % action)


func _handle_choose_opening(peer_id: int, msg: Dictionary) -> void:
	var session := _get_session(peer_id)
	if session == null:
		_send_error(peer_id, &"GAME_NOT_ACTIVE", "You are not in an active game.")
		return
	if session.phase != GamePhase.PHASE.CHOOSE_OPENING:
		_send_error(peer_id, &"WRONG_PHASE", "The opening has already been chosen.")
		return
	if session.sides.get(peer_id, -1) != Piece.SIDE.BLACK:
		_send_error(peer_id, &"NOT_BLACK", "Only black chooses the opening.")
		return

	var raw_opening_id :Variant= msg.get("opening_id")
	
	var opening_id := StringName(raw_opening_id)
	var opening := OpeningCatalog.get_by_id(opening_id)
	if opening == null:
		_send_error(peer_id, &"INVALID_OPENING", "Unknown opening `%s`." % opening_id)
		return
	
	var opening_options := OpeningCatalog.get_choices(session.rng_seed)
	print(opening_options)
	if not opening_id in opening_options:
		_send_error(peer_id, &"INVALID_OPENING", "The opening choosen isn't in the options given.")
		return
	
	session.state.current_position = opening
	session.phase = GamePhase.PHASE.PLAYING
	_start_turn(session.state, Piece.SIDE.WHITE)

	opening_chosen.emit(session.room_id, opening_id)
	_broadcast_state(session, &"opening_chosen", {
		"opening_id": opening_id,
		"side": int(Piece.SIDE.WHITE)
	})


func _handle_play_card(peer_id: int, msg: Dictionary) -> void:
	var session := _get_session(peer_id)
	
	if _check_end(session):
		return
	if session.state.chess_move_left_this_turn <= 0:
		return
	if session == null:
		_send_error(peer_id, &"GAME_NOT_ACTIVE", "You are not in an active game.")
		return
	if session.phase != GamePhase.PHASE.PLAYING:
		_send_error(peer_id, &"WRONG_PHASE", "Cards can only be played during a game.")
		return

	var side :int = session.sides.get(peer_id, -1)
	if side != session.state.current_side:
		_send_error(peer_id, &"NOT_YOUR_TURN", "It is not your turn.")
		return

	var raw_instance_id :Variant = msg.get("instance_id")
	if not raw_instance_id is int:
		_send_error(peer_id, &"CARD_NOT_IN_HAND", "Missing or invalid card instance id.")
		return

	var instance_id :int = raw_instance_id
	if not session.state.has_card_in_hand(side, instance_id):
		_send_error(peer_id, &"CARD_NOT_IN_HAND", "That card is not in your hand.")
		return

	var instance := session.state.get_card_instance(instance_id)
	if instance == null:
		_send_error(peer_id, &"CARD_NOT_IN_HAND", "That card does not exist.")
		return

	var card := CardCatalog.get_effect_card(instance.type_id)
	if card == null:
		_send_error(peer_id, &"UNKNOWN_CARD", "Unknown card type `%s`." % instance.type_id)
		return
	if session.state.mana[side] < card.get_mana_cost():
		_send_error(peer_id, &"NOT_ENOUGH_MANA", "Not enough mana to play that card.")
		return

	session.state.remove_card_from_hand(side, instance_id)
	
	var raw_targets :Variant = msg.get("targets", {})
	var targets :Dictionary = raw_targets if raw_targets is Dictionary else {}
	var next_state := card.activate(session.state, side, instance.params)
	
	if next_state == null:
		session.state.hand[side].append(instance_id)
		_send_error(peer_id, &"CARD_FAILED", "The card could not be activated.")
		return
	session.state = next_state
	session.state.mana[side] -= card.get_mana_cost()
	
	card_played.emit(session.room_id, side, instance_id)
	_broadcast_state(session, &"card_played", {
		"instance_id": instance_id,
		"type_id": instance.type_id,
		"side": int(side),
		"params": instance.params.duplicate(true)
	})
	
	if _check_end(session):
		return
	if session.state.chess_move_left_this_turn <= 0:
		_finish_turn(session, {})

func _handle_play_move(peer_id: int, msg: Dictionary) -> void:
	var session := _get_session(peer_id)
	if session == null:
		_send_error(peer_id, &"GAME_NOT_ACTIVE", "You are not in an active game.")
		return
	if session.phase != GamePhase.PHASE.PLAYING:
		_send_error(peer_id, &"WRONG_PHASE", "Moves can only be played during a game.")
		return

	var side :int = session.sides.get(peer_id, -1)
	if side != session.state.current_side:
		_send_error(peer_id, &"NOT_YOUR_TURN", "It is not your turn.")
		return
	if session.state.chess_move_left_this_turn <= 0:
		_send_error(peer_id, &"NO_MOVES_LEFT", "You have no chess moves left this turn.")
		return

	var raw_from :Variant = msg.get("from")
	var raw_to :Variant = msg.get("to")
	if not raw_from is Vector2i or not raw_to is Vector2i:
		_send_error(peer_id, &"INVALID_SQUARE", "Move coordinates are invalid.")
		return

	var from :Vector2i = raw_from
	var to :Vector2i = raw_to
	if not _is_valid_square(from) or not _is_valid_square(to):
		_send_error(peer_id, &"INVALID_SQUARE", "Move coordinates are out of bounds.")
		return

	var position := session.state.current_position
	if not position:
		_send_error(peer_id, &"WTF", "no position??")
		return
	var piece := position.get_piece_at_pos(from)
	
	
	if not piece:
		_send_error(peer_id, &"NO_PIECE_AT_SOURCE", "There is no piece on that square.")
		return

	if piece.piece_side != side:
		_send_error(peer_id, &"NOT_YOUR_PIECE", "That piece does not belong to you.")
		return
	if not position.is_move_legal(from, to):
		_send_error(peer_id, &"ILLEGAL_MOVE", "That move is not legal.")
		return

	session.state.current_position = session.state.current_position.move_piece(from, to)
	session.state.chess_move_left_this_turn -= 1
	
	
	var event_data := {
		"from": from,
		"to": to,
		"side": int(side)
	}
	piece_moved.emit(session.room_id, from, to)
	
	if _check_end(session):
		return

	if session.state.chess_move_left_this_turn <= 0:
		_finish_turn(session, event_data)
	else:
		_broadcast_state(session, &"piece_moved", event_data)


func _handle_request_state(peer_id: int) -> void:
	var session := _get_session(peer_id)
	if session == null:
		_send_error(peer_id, &"GAME_NOT_ACTIVE", "You are not in an active game.")
		return
	_send_state(session, peer_id)
	
	var is_peer_black :bool= session.sides[peer_id] == Piece.SIDE.BLACK
	if session.phase == GamePhase.PHASE.CHOOSE_OPENING and is_peer_black:
		_send_opening_choice(session)


func _handle_surrender(peer_id: int) -> void:
	var session := _get_session(peer_id)
	if session == null:
		_send_error(peer_id, &"GAME_NOT_ACTIVE", "You are not in an active game.")
		return
	if session.phase == GamePhase.PHASE.ENDED:
		_send_error(peer_id, &"GAME_ENDED", "The game has already ended.")
		return

	var side :int = session.sides.get(peer_id, -1)
	var progress := GameProgress.PROGRESS.WHITE_WIN_BY_RESIGNATION if side == Piece.SIDE.BLACK else GameProgress.PROGRESS.BLACK_WIN_BY_RESIGNATION
	session.state.current_progress = progress
	session.phase = GamePhase.PHASE.ENDED
	_broadcast_ended(session)


func _check_end(session: GameSession) -> bool:
	if session.phase == GamePhase.PHASE.ENDED:
		return true
		
	var next_progress := GameProgress.PROGRESS.CONTINUE
	var condition := session.state.end_condition
	if condition:
		var definition := CardCatalog.get_end_condition(condition.type_id)
		if definition:
			next_progress = definition.check(session.state, condition.params)
	
	session.state.current_progress = next_progress
	
	if next_progress != GameProgress.PROGRESS.CONTINUE:
		session.phase = GamePhase.PHASE.ENDED
		_broadcast_ended(session)
		return true
	return false
	
func _finish_turn(session: GameSession, move_event: Dictionary) -> void:
	session.state.moves_passed += 1
	
	if _check_end(session):
		return

	session.state.chess_move_left_this_turn = 1
	var next_side := Piece.other_side(session.state.current_side)
	_start_turn(session.state, next_side)

	turn_started.emit(session.room_id, session.state.current_side)
	_broadcast_state(session, &"turn_started", {
		"side": int(session.state.current_side),
		"move": move_event
	})


func _start_turn(state: GameState, side: Piece.SIDE) -> void:
	state.current_side = side
	state.mana[side] = mini(state.mana[side] + 1, 10)
	state.draw(side, 1)


func _is_valid_square(pos: Vector2i) -> bool:
	return pos.x >= 0 and pos.x <= 7 and pos.y >= 0 and pos.y <= 7

func _build_move_data(from: Vector2i, to: Vector2i) -> Dictionary:
	return {
		"from": from,
		"to": to
	}
