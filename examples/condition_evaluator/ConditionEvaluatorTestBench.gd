
extends Node


func _ready() -> void:
	print("\n--- CONDITION EVALUATOR TEST BENCH ---")

	# Create our test source and registry.
	var source := ConditionTestSource.new()
	var registry := ConditionSourceRegistry.new()
	registry.register_source("test", source)

	# Create the evaluator.
	var evaluator := ConditionEvaluator.new()

	# Test individual conditions.
	print("\nTesting individual conditions...")

	_test_condition(
		evaluator, registry, "moon_leaf",
		ConditionDefinition.ComparisonOperator.GREATER_THAN_OR_EQUAL,
		3, true
	)

	_test_condition(
		evaluator, registry, "strength",
		ConditionDefinition.ComparisonOperator.GREATER_THAN,
		10, true
	)

	_test_condition(
		evaluator, registry, "health",
		ConditionDefinition.ComparisonOperator.LESS_THAN,
		50, false
	)

	_test_condition(
		evaluator, registry, "gold",
		ConditionDefinition.ComparisonOperator.EQUAL,
		100, true
	)

	_test_condition(
		evaluator, registry, "gold",
		ConditionDefinition.ComparisonOperator.NOT_EQUAL,
		50, true
	)

	_test_condition(
		evaluator, registry, "strength",
		ConditionDefinition.ComparisonOperator.LESS_THAN_OR_EQUAL,
		10, false
	)

	# Test AND group.
	print("\nTesting AND group...")

	var and_group := ConditionGroup.new()
	and_group.logic_mode = ConditionGroup.LogicMode.AND

	and_group.conditions.append(
		_create_condition(
			"moon_leaf",
			ConditionDefinition.ComparisonOperator.GREATER_THAN_OR_EQUAL,
			3
		)
	)

	and_group.conditions.append(
		_create_condition(
			"strength",
			ConditionDefinition.ComparisonOperator.GREATER_THAN_OR_EQUAL,
			10
		)
	)

	print("AND group result: ", evaluator.evaluate_group(and_group, registry))
	print("Expected: true")

	# Test OR group.
	print("\nTesting OR group...")

	var or_group := ConditionGroup.new()
	or_group.logic_mode = ConditionGroup.LogicMode.OR

	or_group.conditions.append(
		_create_condition(
			"health",
			ConditionDefinition.ComparisonOperator.LESS_THAN,
			50
		)
	)

	or_group.conditions.append(
		_create_condition(
			"gold",
			ConditionDefinition.ComparisonOperator.EQUAL,
			100
		)
	)

	print("OR group result: ", evaluator.evaluate_group(or_group, registry))
	print("Expected: true")

	# Test missing source value.
	print("\nTesting missing values...")

	var missing_condition := _create_condition(
		"mana",
		ConditionDefinition.ComparisonOperator.GREATER_THAN,
		0
	)

	print("Missing value result: ", evaluator.evaluate(missing_condition, registry))
	print("Expected: false")


	# Test nested condition groups.
	print("\nTesting nested groups...")

	var main_group := ConditionGroup.new()
	main_group.logic_mode = ConditionGroup.LogicMode.OR

	# First subgroup: both conditions must pass.
	var first_subgroup := ConditionGroup.new()
	first_subgroup.logic_mode = ConditionGroup.LogicMode.AND

	first_subgroup.conditions.append(
		_create_condition(
			"moon_leaf",
			ConditionDefinition.ComparisonOperator.GREATER_THAN_OR_EQUAL,
			3
		)
	)

	first_subgroup.conditions.append(
		_create_condition(
			"strength",
			ConditionDefinition.ComparisonOperator.GREATER_THAN_OR_EQUAL,
			10
		)
	)

	# Second subgroup: both conditions must pass.
	var second_subgroup := ConditionGroup.new()
	second_subgroup.logic_mode = ConditionGroup.LogicMode.AND

	second_subgroup.conditions.append(
		_create_condition(
			"gold",
			ConditionDefinition.ComparisonOperator.GREATER_THAN_OR_EQUAL,
			100
		)
	)

	second_subgroup.conditions.append(
		_create_condition(
			"health",
			ConditionDefinition.ComparisonOperator.GREATER_THAN,
			80
		)
	)

	main_group.nested_groups.append(first_subgroup)
	main_group.nested_groups.append(second_subgroup)

	var nested_result := evaluator.evaluate_group(main_group, registry)

	print("Nested group result: ", nested_result)
	print("Expected: true")
	print("Nested group test: ", "PASS" if nested_result else "FAIL")


	# Test nested OR when only the second subgroup passes.
	print("\nTesting alternate nested branch...")

	var alternate_main_group := ConditionGroup.new()
	alternate_main_group.logic_mode = ConditionGroup.LogicMode.OR

	# First subgroup should fail.
	var failing_subgroup := ConditionGroup.new()
	failing_subgroup.logic_mode = ConditionGroup.LogicMode.AND

	failing_subgroup.conditions.append(
		_create_condition(
			"moon_leaf",
			ConditionDefinition.ComparisonOperator.GREATER_THAN,
			10
		)
	)

	failing_subgroup.conditions.append(
		_create_condition(
			"strength",
			ConditionDefinition.ComparisonOperator.GREATER_THAN,
			10
		)
	)

	# Second subgroup should pass.
	var passing_subgroup := ConditionGroup.new()
	passing_subgroup.logic_mode = ConditionGroup.LogicMode.AND

	passing_subgroup.conditions.append(
		_create_condition(
			"gold",
			ConditionDefinition.ComparisonOperator.EQUAL,
			100
		)
	)

	passing_subgroup.conditions.append(
		_create_condition(
			"health",
			ConditionDefinition.ComparisonOperator.GREATER_THAN,
			50
		)
	)

	alternate_main_group.nested_groups.append(failing_subgroup)
	alternate_main_group.nested_groups.append(passing_subgroup)

	var alternate_result := evaluator.evaluate_group(
		alternate_main_group,
		registry
	)

	print("Alternate nested result: ", alternate_result)
	print("Expected: true")
	print("Alternate nested test: ", "PASS" if alternate_result else "FAIL")


	# Test circular-reference protection.
	print("\nTesting circular-reference protection...")

	var circular_group_a := ConditionGroup.new()
	var circular_group_b := ConditionGroup.new()

	circular_group_a.nested_groups.append(circular_group_b)
	circular_group_b.nested_groups.append(circular_group_a)

	var circular_result := circular_group_a.is_valid()

	print("Circular group valid: ", circular_result)
	print("Expected: false")
	print("Circular-reference test: ", "PASS" if not circular_result else "FAIL")


	print("\n--- TEST COMPLETE ---")


func _create_condition(
	value_id: String,
	operator: ConditionDefinition.ComparisonOperator,
	expected_value: Variant
) -> ConditionDefinition:

	var condition := ConditionDefinition.new()
	condition.source_id = "test"
	condition.value_id = value_id
	condition.comparison_operator = operator
	condition.expected_value = expected_value

	return condition


func _test_condition(
	evaluator: ConditionEvaluator,
	registry: ConditionSourceRegistry,
	value_id: String,
	operator: ConditionDefinition.ComparisonOperator,
	expected_value: Variant,
	expected_result: bool
) -> void:

	var condition := _create_condition(
		value_id,
		operator,
		expected_value
	)

	var result := evaluator.evaluate(condition, registry)

	print(
		value_id,
		" | Expected: ", expected_result,
		" | Actual: ", result,
		" | ", "PASS" if result == expected_result else "FAIL"
	)
