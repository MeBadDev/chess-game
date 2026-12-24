extends RefCounted
class_name CardInstance


var instance_id := -1
var type_id :StringName = &""
var params := {}

func serialize() -> Dictionary:
	return {
		"id": instance_id,
		"type": type_id,
		"params": params
	}

static func deserialize(data: Dictionary) -> CardInstance:
	var instance := CardInstance.new()
	instance.instance_id = int(data.get("id", -1))
	instance.type_id = StringName(data.get("type", &""))
	instance.params = data.get("params", {})
	return instance
