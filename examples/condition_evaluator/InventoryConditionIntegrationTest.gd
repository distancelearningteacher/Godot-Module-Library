extends Node

func _ready() -> void:
	print("\n--- INVENTORY CONDITION INTEGRATION TEST ---")

	# Create an Inventory instance.
	var inventory := Inventory.new()

	# Create a test item.
	var moon_leaf := ItemDefinition.new()
	moon_leaf.item_id = "moon_leaf"
	moon_leaf.display_name = "Moon Leaf"
	moon_leaf.max_stack_size = 99

	# Add items to the inventory.
	inventory.add_item(moon_leaf, 5)

	inventory.remove_item("moon_leaf", 3)

	print("Moon Leaves after removal: ", inventory.get_item_count("moon_leaf"))

	print("Moon Leaves in inventory: ", inventory.get_item_count("moon_leaf"))

	# Create and configure the adapter.
	var adapter := InventoryConditionAdapter.new()
	adapter.setup(inventory)

	# Register the adapter as a condition source.
	var registry := ConditionSourceRegistry.new()
	registry.register_source("inventory", adapter)

	# Create the evaluator.
	var evaluator := ConditionEvaluator.new()

	# Test whether the player has at least 3 Moon Leaves.
	var condition := ConditionDefinition.new()
	condition.source_id = "inventory"
	condition.value_id = "moon_leaf"
	condition.comparison_operator = ConditionDefinition.ComparisonOperator.GREATER_THAN_OR_EQUAL
	condition.expected_value = 3

	var result := evaluator.evaluate(condition, registry)

	print("\nTesting inventory condition...")
	print("Has at least 3 Moon Leaves: ", result)
	print("Expected: false")
	print("Test: ", "PASS" if not result else "FAIL")	

	print("\n--- INTEGRATION TEST COMPLETE ---")
