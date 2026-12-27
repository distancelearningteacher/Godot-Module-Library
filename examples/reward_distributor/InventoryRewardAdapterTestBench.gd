
extends Node

var inventory: Inventory
var adapter: InventoryRewardAdapter

func _ready() -> void:
	print("--- INVENTORY REWARD ADAPTER TEST ---")
	print("")

	setup_test()
	test_item_registration()
	test_successful_reward()
	test_missing_item_definition()
	test_partial_inventory_capacity()
	test_invalid_rewards()

	print("--- INVENTORY REWARD ADAPTER TEST COMPLETE ---")


func setup_test() -> void:
	print("Setting up test...")

	inventory = Inventory.new()
	inventory.slot_capacity = 2

	adapter = InventoryRewardAdapter.new()
	adapter.setup(inventory)

	print("Inventory created: ", inventory != null)
	print("Adapter connected: ", adapter.inventory == inventory)
	print("Expected: true")
	print("Test: ", "PASS" if adapter.inventory == inventory else "FAIL")
	print("")


func test_item_registration() -> void:
	print("Testing item registration...")

	var moon_leaf := ItemDefinition.new()
	moon_leaf.item_id = "moon_leaf"
	moon_leaf.display_name = "Moon Leaf"
	moon_leaf.max_stack_size = 10

	var registered := adapter.register_item_definition(moon_leaf)

	print("Item registered: ", registered)
	print("Expected: true")
	print("Test: ", "PASS" if registered else "FAIL")

	print("Item definition found: ", adapter.has_item_definition("moon_leaf"))
	print("Expected: true")
	print("Test: ", "PASS" if adapter.has_item_definition("moon_leaf") else "FAIL")

	var duplicate := adapter.register_item_definition(moon_leaf)

	print("Duplicate rejected: ", not duplicate)
	print("Expected: true")
	print("Test: ", "PASS" if not duplicate else "FAIL")
	print("")


func test_successful_reward() -> void:
	print("Testing successful reward...")

	var success := adapter.grant_reward("moon_leaf", 5)

	print("Reward granted: ", success)
	print("Expected: true")
	print("Test: ", "PASS" if success else "FAIL")

	print("Inventory Moon Leaves: ", inventory.get_item_count("moon_leaf"))
	print("Expected: 5")
	print("Test: ", "PASS" if inventory.get_item_count("moon_leaf") == 5 else "FAIL")
	print("")


func test_missing_item_definition() -> void:
	print("Testing missing item definition...")

	var success := adapter.grant_reward("unknown_item", 3)

	print("Unknown item rejected: ", not success)
	print("Expected: true")
	print("Test: ", "PASS" if not success else "FAIL")

	print("Moon Leaf count unchanged: ", inventory.get_item_count("moon_leaf") == 5)
	print("Expected: true")
	print("Test: ", "PASS" if inventory.get_item_count("moon_leaf") == 5 else "FAIL")
	print("")


func test_partial_inventory_capacity() -> void:
	print("Testing partial inventory capacity...")

	var gold := ItemDefinition.new()
	gold.item_id = "gold"
	gold.display_name = "Gold"
	gold.max_stack_size = 10

	adapter.register_item_definition(gold)

	# Fill the remaining inventory slot with 8 Gold.
	var initial_success := adapter.grant_reward("gold", 8)

	print("Initial Gold reward granted: ", initial_success)
	print("Expected: true")
	print("Test: ", "PASS" if initial_success else "FAIL")

	# There is room for only 2 more Gold in the existing stack.
	var partial_success := adapter.grant_reward("gold", 5)

	print("Partial reward reported as failure: ", not partial_success)
	print("Expected: true")
	print("Test: ", "PASS" if not partial_success else "FAIL")

	print("Gold actually added: ", inventory.get_item_count("gold"))
	print("Expected: 10")
	print("Test: ", "PASS" if inventory.get_item_count("gold") == 10 else "FAIL")
	print("")


func test_invalid_rewards() -> void:
	print("Testing invalid rewards...")

	var empty_id := adapter.grant_reward("", 1)
	print("Empty item ID rejected: ", not empty_id)
	print("Expected: true")
	print("Test: ", "PASS" if not empty_id else "FAIL")

	var zero_quantity := adapter.grant_reward("moon_leaf", 0)
	print("Zero quantity rejected: ", not zero_quantity)
	print("Expected: true")
	print("Test: ", "PASS" if not zero_quantity else "FAIL")

	var fractional_quantity := adapter.grant_reward("moon_leaf", 1.5)
	print("Fractional item quantity rejected: ", not fractional_quantity)
	print("Expected: true")
	print("Test: ", "PASS" if not fractional_quantity else "FAIL")

	print("")
