extends Resource
class_name ConditionDefinition

enum ComparisonOperator {
	EQUAL,
	NOT_EQUAL,
	GREATER_THAN,
	GREATER_THAN_OR_EQUAL,
	LESS_THAN,
	LESS_THAN_OR_EQUAL
}

@export_group("Condition Source")
@export var source_id: String = ""
@export var value_id: String = ""

@export_group("Comparison")
@export var comparison_operator: ComparisonOperator = ComparisonOperator.GREATER_THAN_OR_EQUAL
@export var expected_value: Variant = 0


func is_valid() -> bool:
	if source_id.strip_edges().is_empty():
		return false

	if value_id.strip_edges().is_empty():
		return false

	if expected_value == null:
		return false

	return true
