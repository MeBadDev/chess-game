extends CardInstance
class_name EffectCardInstance

static func deserialize(data: Dictionary) -> EffectCardInstance:
	var instance := EffectCardInstance.new()
	instance.instance_id = int(data.get("id", -1))
	instance.type_id = StringName(data.get("type", &""))
	instance.params = data.get("params", {})
	return instance


static func deserialize_array(array: Array[Dictionary]) -> Array[EffectCardInstance]:
	var arr : Array[EffectCardInstance] = []
	for i in array:
		arr.append(deserialize(i))
	
	return arr
