@abstract extends RefCounted
class_name Card


@abstract func get_card_id() -> StringName

@abstract func get_card_name() -> String

@abstract func get_card_description() -> String

@abstract func get_card_texture() -> Texture2D

func mark_special(text: String) -> String:
	return "[color=#edd26f][outline_size=6]%s[/outline_size][/color]" % text

func get_formated_description(params: Dictionary) -> String:
	return get_card_description()

func get_formatted_name(params: Dictionary) -> String:
	return get_card_name()
