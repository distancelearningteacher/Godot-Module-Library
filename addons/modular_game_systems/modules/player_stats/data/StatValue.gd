extends Resource
class_name StatValue

var definition: StatDefinition
var current_value: float = 0.0


func setup(stat_definition: StatDefinition) -> void:
	definition = stat_definition

	if definition == null:
		current_value = 0.0
		return

	current_value = definition.clamp_value(definition.starting_value)


func set_value(value: float) -> float:
	if definition == null:
		return current_value

	current_value = definition.clamp_value(value)
	return current_value


func modify_value(amount: float) -> float:
	return set_value(current_value + amount)


func reset() -> void:
	if definition == null:
		return

	current_value = definition.clamp_value(definition.starting_value)


func get_percentage() -> float:
	if definition == null:
		return 0.0

	var value_range := definition.maximum_value - definition.minimum_value

	if value_range <= 0.0:
		return 1.0

	return (
		(current_value - definition.minimum_value) / value_range
	)
