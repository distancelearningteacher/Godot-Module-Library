extends Resource
class_name StatDefinition

@export_group("Stat Information")

@export var stat_id: String = ""
@export var display_name: String = ""
@export_multiline var description: String = ""

@export_group("Stat Limits")

@export var starting_value: float = 10.0
@export var minimum_value: float = 0.0
@export var maximum_value: float = 100.0


func is_valid() -> bool:
	return (
		not stat_id.strip_edges().is_empty()
		and not display_name.strip_edges().is_empty()
		and minimum_value <= maximum_value
	)


func clamp_value(value: float) -> float:
	return clampf(value, minimum_value, maximum_value)
