extends CardInstance
class_name EndConditionCardInstance


static func deserialize(data: Dictionary) -> EndConditionCardInstance:
	var instance := EndConditionCardInstance.new()
	instance.instance_id = int(data.get("id", -1))
	instance.type_id = StringName(data.get("type", &""))
	instance.params = data.get("params", {})
	return instance
