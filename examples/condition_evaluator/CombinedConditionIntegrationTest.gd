
extends Node


func _ready() -> void:
	print("\n--- COMBINED CONDITION INTEGRATION TEST ---")

	# --------------------------------------------------
	# 1. Create the Inventory module and add Moon Leaves
	# --------------------------------------------------

	var inventory := Inventory.new()
	var moon_leaf: ItemDefinition = preload(
		"res://examples/inventory/resources/moon_leaf.tres"
	)

	inventory.add_item(moon_leaf, 5)

	# --------------------------------------------------
	# 2. Create the Player Stats module
	# --------------------------------------------------

	var player_stats := PlayerStats.new()

	var health_definition: StatDefinition = preload(
		"res://examples/player_stats/resources/health.tres"
	)

	var strength_definition: StatDefinition = preload(
		"res://examples/player_stats/resources/strength.tres"
	)

	player_stats.add_stat(health_definition)
	player_stats.add_stat(strength_definition)

	# --------------------------------------------------
	# 3. Create both adapters
	# --------------------------------------------------

	var inventory_adapter := InventoryConditionAdapter.new()
	inventory_adapter.setup(inventory)

	var stats_adapter := PlayerStatsConditionAdapter.new()
	stats_adapter.setup(player_stats)

	# --------------------------------------------------
	# 4. Register both adapters with one registry
	# --------------------------------------------------

	var registry := ConditionSourceRegistry.new()

	registry.register_source("inventory", inventory_adapter)
	registry.register_source("stats", stats_adapter)

	var evaluator := ConditionEvaluator.new()

	# --------------------------------------------------
	# 5. Create three conditions
	# --------------------------------------------------

	var inventory_condition := ConditionDefinition.new()
	inventory_condition.source_id = "inventory"
	inventory_condition.value_id = "moon_leaf"
	inventory_condition.comparison_operator = (
		ConditionDefinition.ComparisonOperator.GREATER_THAN_OR_EQUAL
	)
	inventory_condition.expected_value = 3

	var health_condition := ConditionDefinition.new()
	health_condition.source_id = "stats"
	health_condition.value_id = "health"
	health_condition.comparison_operator = (
		ConditionDefinition.ComparisonOperator.GREATER_THAN_OR_EQUAL
	)
	health_condition.expected_value = 75

	var strength_condition := ConditionDefinition.new()
	strength_condition.source_id = "stats"
	strength_condition.value_id = "strength"
	strength_condition.comparison_operator = (
		ConditionDefinition.ComparisonOperator.GREATER_THAN_OR_EQUAL
	)
	strength_condition.expected_value = 10

	# --------------------------------------------------
	# 6. Combine all three into one AND group
	# --------------------------------------------------

	var group := ConditionGroup.new()
	group.logic_mode = ConditionGroup.LogicMode.AND

	group.conditions.append(inventory_condition)
	group.conditions.append(health_condition)
	group.conditions.append(strength_condition)

	# --------------------------------------------------
	# 7. Evaluate all three conditions
	# --------------------------------------------------

	print("\nInitial values:")
	print("Moon Leaves: ", inventory.get_item_count("moon_leaf"))
	print("Health: ", player_stats.get_value("health"))
	print("Strength: ", player_stats.get_value("strength"))

	var initial_result := evaluator.evaluate_group(group, registry)

	print("\nTesting combined AND condition...")
	print("All three conditions passed: ", initial_result)
	print("Expected: true")
	print("Test: ", "PASS" if initial_result else "FAIL")

	# --------------------------------------------------
	# 8. Lower Health and evaluate again
	# --------------------------------------------------

	player_stats.set_value("health", 40)

	print("\nAfter reducing Health:")
	print("Health: ", player_stats.get_value("health"))

	var failed_result := evaluator.evaluate_group(group, registry)

	print("\nTesting combined AND condition again...")
	print("All three conditions passed: ", failed_result)
	print("Expected: false")
	print("Test: ", "PASS" if not failed_result else "FAIL")

	print("\n--- COMBINED INTEGRATION TEST COMPLETE ---")
