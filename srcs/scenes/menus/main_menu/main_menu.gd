extends Control


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_catalog_button_pressed() -> void:
	var catalog_scene := load('res://srcs/scenes/menus/catalog_displayer/CatalogDisplayer.tscn')
	get_tree().change_scene_to_packed(catalog_scene)

func _on_about_button_pressed() -> void:
	pass # Replace with function body.


func _on_multiplayer_button_pressed() -> void:
	var listing_scene := load('res://srcs/scenes/menus/networking_lobby/MultiplayerList.tscn')
	get_tree().change_scene_to_packed(listing_scene)
