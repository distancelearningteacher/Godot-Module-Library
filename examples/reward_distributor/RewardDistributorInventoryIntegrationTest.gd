extends Node

var inventory: Inventory
var inventory_adapter: InventoryRewardAdapter
var reward_distributor: RewardDistributor


func _ready() -> void:
	print("--- REWARD DISTRIBUTOR + INVENTORY INTEGRATION TEST ---")
	print("")

	setup_test()
	test_individual_reward()
	test_reward_bundle()
	test_missing_item_definition()

	print("--- INTEGRATION TEST COMPLETE ---")


func setup_test() -> void:
	print("Setting up integration...")

	inventory = Inventory.new()
	inventory.slot_capacity = 4

	inventory_adapter = InventoryRewardAdapter.new()
	inventory_adapter.setup(inventory)

	reward_distributor = RewardDistributor.new()

	var moon_leaf := ItemDefinition.new()
	moon_leaf.item_id = "moon_leaf"
	moon_leaf.display_name = "Moon Leaf"
	moon_leaf.max_stack_size = 10

	var gold := ItemDefinition.new()
	gold.item_id = "gold"
	gold.display_name = "Gold"
	gold.max_stack_size = 10

	inventory_adapter.register_item_definition(moon_leaf)
	inventory_adapter.register_item_definition(gold)

	var handler_registered := reward_distributor.register_handler(
		RewardDefinition.RewardType.ITEM,
		inventory_adapter.grant_reward
	)

	print("Inventory handler registered: ", handler_registered)
	print("Expected: true")
	print("Test: ", "PASS" if handler_registered else "FAIL")
	print("")


func test_individual_reward() -> void:
	print("Testing individual reward...")

	var reward := RewardDefinition.new()
	reward.reward_id = "test_moon_leaf_reward"
	reward.reward_type = RewardDefinition.RewardType.ITEM
	reward.target_id = "moon_leaf"
	reward.quantity = 4

	var success := reward_distributor.distribute_reward(reward)

	print("Reward distributed: ", success)
	print("Expected: true")
	print("Test: ", "PASS" if success else "FAIL")

	print("Moon Leaves received: ", inventory.get_item_count("moon_leaf"))
	print("Expected: 4")
	print("Test: ", "PASS" if inventory.get_item_count("moon_leaf") == 4 else "FAIL")
	print("")


func test_reward_bundle() -> void:
	print("Testing reward bundle...")

	var leaf_reward := RewardDefinition.new()
	leaf_reward.reward_id = "bundle_moon_leaf"
	leaf_reward.reward_type = RewardDefinition.RewardType.ITEM
	leaf_reward.target_id = "moon_leaf"
	leaf_reward.quantity = 2

	var gold_reward := RewardDefinition.new()
	gold_reward.reward_id = "bundle_gold"
	gold_reward.reward_type = RewardDefinition.RewardType.ITEM
	gold_reward.target_id = "gold"
	gold_reward.quantity = 5

	var bundle := RewardBundle.new()
	bundle.bundle_id = "test_bundle"
	bundle.display_name = "Test Bundle"
	bundle.rewards.append(leaf_reward)
	bundle.rewards.append(gold_reward)

	var success := reward_distributor.distribute_bundle(bundle)

	print("Bundle distributed: ", success)
	print("Expected: true")
	print("Test: ", "PASS" if success else "FAIL")

	print("Total Moon Leaves: ", inventory.get_item_count("moon_leaf"))
	print("Expected: 6")
	print("Test: ", "PASS" if inventory.get_item_count("moon_leaf") == 6 else "FAIL")

	print("Total Gold: ", inventory.get_item_count("gold"))
	print("Expected: 5")
	print("Test: ", "PASS" if inventory.get_item_count("gold") == 5 else "FAIL")
	print("")


func test_missing_item_definition() -> void:
	print("Testing missing item definition...")

	var reward := RewardDefinition.new()
	reward.reward_id = "missing_item_reward"
	reward.reward_type = RewardDefinition.RewardType.ITEM
	reward.target_id = "unknown_item"
	reward.quantity = 3

	var success := reward_distributor.distribute_reward(reward)

	print("Unknown item reward rejected: ", not success)
	print("Expected: true")
	print("Test: ", "PASS" if not success else "FAIL")

	print("Moon Leaf count unchanged: ", inventory.get_item_count("moon_leaf") == 6)
	print("Expected: true")
	print("Test: ", "PASS" if inventory.get_item_count("moon_leaf") == 6 else "FAIL")
	print("")
