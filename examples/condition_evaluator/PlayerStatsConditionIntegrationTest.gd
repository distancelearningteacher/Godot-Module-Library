extends Node


func _ready() -> void:
	print("\n--- PLAYER STATS CONDITION INTEGRATION TEST ---")

	# Create Player Stats.
	var player_stats := PlayerStats.new()

	# Create a Health definition.
	var health_definition := StatDefinition.new()
	health_definition.stat_id = "health"
	health_definition.display_name = "Health"
	health_definition.starting_value = 100
	health_definition.minimum_value = 0
	health_definition.maximum_value = 100

	# Create a Strength definition.
	var strength_definition := StatDefinition.new()
	strength_definition.stat_id = "strength"
	strength_definition.display_name = "Strength"
	strength_definition.starting_value = 12
	strength_definition.minimum_value = 0
	strength_definition.maximum_value = 100

	# Add stats to Player Stats.
	player_stats.add_stat(health_definition)
	player_stats.add_stat(strength_definition)

	# Create and configure the adapter.
	var adapter := PlayerStatsConditionAdapter.new()
	adapter.setup(player_stats)

	# Register the adapter.
	var registry := ConditionSourceRegistry.new()
	registry.register_source("stats", adapter)

	# Create the evaluator.
	var evaluator := ConditionEvaluator.new()

	# Test Health >= 75.
	var health_condition := ConditionDefinition.new()
	health_condition.source_id = "stats"
	health_condition.value_id = "health"
	health_condition.comparison_operator = ConditionDefinition.ComparisonOperator.GREATER_THAN_OR_EQUAL
	health_condition.expected_value = 75

	# Test Strength > 10.
	var strength_condition := ConditionDefinition.new()
	strength_condition.source_id = "stats"
	strength_condition.value_id = "strength"
	strength_condition.comparison_operator = ConditionDefinition.ComparisonOperator.GREATER_THAN
	strength_condition.expected_value = 10

	print("\nTesting player stat conditions...")

	var health_result := evaluator.evaluate(health_condition, registry)
	print("Health >= 75: ", health_result)
	print("Expected: true")
	print("Test: ", "PASS" if health_result else "FAIL")

	var strength_result := evaluator.evaluate(strength_condition, registry)
	print("\nStrength > 10: ", strength_result)
	print("Expected: true")
	print("Test: ", "PASS" if strength_result else "FAIL")

	# Change Health and test again.
	player_stats.set_value("health", 40)

	var updated_health_result := evaluator.evaluate(health_condition, registry)

	print("\nAfter reducing Health to 40:")
	print("Health >= 75: ", updated_health_result)
	print("Expected: false")
	print("Test: ", "PASS" if not updated_health_result else "FAIL")

	print("\n--- INTEGRATION TEST COMPLETE ---")
