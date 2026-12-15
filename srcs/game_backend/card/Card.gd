@tool
extends Resource
class_name Card

@export var type_id :StringName = &"card":
	set(new_id):
		type_id = new_id
		emit_changed()

@export var name := "Card":
	set(new_name):
		name = new_name
		emit_changed()

@export_multiline() var description := "Description":
	set(new_description):
		description = new_description
		emit_changed()
@export var graphics :Texture2D= preload("res://srcs/textures/pieces/White/King White 288px.png"):
	set(new_graphics):
		graphics = new_graphics
		emit_changed()
