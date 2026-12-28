extends CardInstance
class_name EffectCardInstance

static func deserialize(data: Dictionary) -> EffectCardInstance:
	var instance := EffectCardInstance.new()
	instance.instance_id = int(data.get("id", -1))
	instance.type_id = StringName(data.get("type", &""))
	instance.params = data.get("params", {})
	return instance
