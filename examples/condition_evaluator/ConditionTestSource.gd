extends RefCounted
class_name ConditionTestSource

var values: Dictionary = {
	"moon_leaf": 5,
	"strength": 12,
	"health": 75,
	"gold": 100
}


func get_condition_value(value_id: String) -> Variant:
	if not values.has(value_id):
		return null

	return values[value_id]
