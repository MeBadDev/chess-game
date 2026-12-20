extends RefCounted
class_name RoomConfig


enum HOST_SIDE {
	RANDOM,
	WHITE,
	BLACK,
}


static func default() -> Dictionary:
	return {
		"host_side": HOST_SIDE.WHITE
	}


static func sanitize(config: Dictionary) -> Dictionary:
	var host_side := int(config.get("host_side", HOST_SIDE.WHITE))
	if host_side < HOST_SIDE.WHITE or host_side > HOST_SIDE.RANDOM:
		host_side = HOST_SIDE.WHITE
	return {
		"host_side": host_side
	}


static func host_side_name(host_side: int) -> String:
	match host_side:
		HOST_SIDE.WHITE:
			return "White"
		HOST_SIDE.BLACK:
			return "Black"
		HOST_SIDE.RANDOM:
			return "Random"
	return "White"
