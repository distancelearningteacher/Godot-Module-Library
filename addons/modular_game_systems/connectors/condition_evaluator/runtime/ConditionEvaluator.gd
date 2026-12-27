extends RefCounted
class_name ConditionEvaluator


func evaluate(
	condition: ConditionDefinition,
	registry: ConditionSourceRegistry
) -> bool:

	if condition == null or not condition.is_valid():
		return false

	if registry == null:
		return false

	if not registry.has_source(condition.source_id):
		return false

	var actual_value: Variant = registry.get_value(
		condition.source_id,
		condition.value_id
	)

	if actual_value == null:
		return false

	return _compare(
		actual_value,
		condition.expected_value,
		condition.comparison_operator
	)


func _compare(
	actual: Variant,
	expected: Variant,
	operator: ConditionDefinition.ComparisonOperator
) -> bool:

	match operator:
		ConditionDefinition.ComparisonOperator.EQUAL:
			return actual == expected

		ConditionDefinition.ComparisonOperator.NOT_EQUAL:
			return actual != expected

		ConditionDefinition.ComparisonOperator.GREATER_THAN:
			if not _is_numeric(actual) or not _is_numeric(expected):
				return false
			return actual > expected

		ConditionDefinition.ComparisonOperator.GREATER_THAN_OR_EQUAL:
			if not _is_numeric(actual) or not _is_numeric(expected):
				return false
			return actual >= expected

		ConditionDefinition.ComparisonOperator.LESS_THAN:
			if not _is_numeric(actual) or not _is_numeric(expected):
				return false
			return actual < expected

		ConditionDefinition.ComparisonOperator.LESS_THAN_OR_EQUAL:
			if not _is_numeric(actual) or not _is_numeric(expected):
				return false
			return actual <= expected

	return false


func _is_numeric(value: Variant) -> bool:
	return typeof(value) == TYPE_INT or typeof(value) == TYPE_FLOAT


func evaluate_group(
	group: ConditionGroup,
	registry: ConditionSourceRegistry
) -> bool:

	if group == null or not group.is_valid():
		return false

	if registry == null:
		return false

	match group.logic_mode:
		ConditionGroup.LogicMode.AND:
			for condition in group.conditions:
				if not evaluate(condition, registry):
					return false

			for nested_group in group.nested_groups:
				if not evaluate_group(nested_group, registry):
					return false

			return true

		ConditionGroup.LogicMode.OR:
			for condition in group.conditions:
				if evaluate(condition, registry):
					return true

			for nested_group in group.nested_groups:
				if evaluate_group(nested_group, registry):
					return true

			return false

	return false
