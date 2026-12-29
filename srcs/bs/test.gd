extends Node2D
@onready var piece :VisualChessPiece = $ChessPiece
func _ready() -> void:
	piece.piece = Piece.create(
		Piece.TYPE.KING,
		Piece.SIDE.WHITE
	)
func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.is_pressed():
		piece.tween_reject()
