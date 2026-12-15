extends PanelContainer

@onready var header_display :Label = $MarginContainer/VBoxContainer/Label
@onready var tip_text_display :Label = $MarginContainer/VBoxContainer/Label2

var headers :Array[String]= [
	"Fun Fact",
	"Did you know?",
	"Tip",
	"Chess? Tip",
	"Waiting..."
]

var tips :Array[String] = [
	"You can click anywhere to get another random tip!",
	"Despite popular beliefs, En Passant isn't forced!",
	"The dev of this stupid game loves chess, but is the worst player ever.",
	"I have 1200000000 elo",
	"This game is inspired by r/AnarchyChess The Game",
	"Chess is fun until you are good at it, This game on the other hand...",
	"...and the developers SACRIFICES THE CHESS RULES!",
	"I can easily beat stockfish in this game",
	"i might have a chance to beat blindfolded Magnus Carlsen...\n with a baseball bat",
	"awa awa awa awa awa awa",
	"I ran out of ideas for tips",
	"This game sucks",
	"This game is amazing",
	"This game is free to play!",
	"I wonder how good would my grade be if I didn't spend my time making stupid games like this",
	"I wrote this exact line of tip on December 2 2026, UTC+8 8:39:40!",
	"This game is built for Hack Club Taiyaki!",
	"If you are seeing this, I've beat my procastination and actually finished this game!",
	"This game is open source on Github!",
	"i use arch btw",
	"maimai is fun",
]

func _ready() -> void:
	display_random_tip()

func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	
	if event is InputEventMouseButton and event.is_pressed():
		display_random_tip()

func display_random_tip() -> void:
	header_display.text = headers.pick_random()
	tip_text_display.text = tips.pick_random()
