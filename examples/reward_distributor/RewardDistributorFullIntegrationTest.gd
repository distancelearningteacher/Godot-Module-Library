
extends Node

var inventory: Inventory
var player_stats: PlayerStats

var inventory_adapter: InventoryRewardAdapter
var stats_adapter: PlayerStatsRewardAdapter

var distributor: RewardDistributor


func _ready() -> void:
	print("--- FULL REWARD DISTRIBUTOR INTEGRATION TEST ---")
	print("")

	setup_test()
	test_mixed_reward_bundle()
	test_missing_targets()

	print("--- FULL INTEGRATION TEST COMPLETE ---")


func setup_test() -> void:
	print("Setting up systems...")

	# Create Inventory.
	inventory = Inventory.new()
	inventory.slot_capacity = 5

	var moon_leaf := ItemDefinition.new()
	moon_leaf.item_id = "moon_leaf"
	moon_leaf.display_name = "Moon Leaf"
	moon_leaf.max_stack_size = 99

	inventory_adapter = InventoryRewardAdapter.new()
	inventory_adapter.setup(inventory)
	inventory_adapter.register_item_definition(moon_leaf)

	# Create Player Stats.
	player_stats = PlayerStats.new()

	var strength := StatDefinition.new()
	strength.stat_id = "strength"
	strength.display_name = "Strength"
	strength.starting_value = 10.0
	strength.minimum_value = 0.0
	strength.maximum_value = 100.0

	var health := StatDefinition.new()
	health.stat_id = "health"
	health.display_name = "Health"
	health.starting_value = 50.0
	health.minimum_value = 0.0
	health.maximum_value = 100.0

	player_stats.add_stat(strength)
	player_stats.add_stat(health)

	stats_adapter = PlayerStatsRewardAdapter.new()
	stats_adapter.setup(player_stats)

	# Create Reward Distributor and register both handlers.
	distributor = RewardDistributor.new()

	var item_registered := distributor.register_handler(
		RewardDefinition.RewardType.ITEM,
		inventory_adapter.grant_reward
	)

	var stat_registered := distributor.register_handler(
		RewardDefinition.RewardType.STAT,
		stats_adapter.grant_reward
	)

	print("Item handler registered: ", item_registered)
	print("Expected: true")
	print("Test: ", "PASS" if item_registered else "FAIL")

	print("Stat handler registered: ", stat_registered)
	print("Expected: true")
	print("Test: ", "PASS" if stat_registered else "FAIL")
	print("")


func test_mixed_reward_bundle() -> void:
	print("Testing mixed reward bundle...")

	var item_reward := RewardDefinition.new()
	item_reward.reward_id = "moon_leaf_reward"
	item_reward.reward_type = RewardDefinition.RewardType.ITEM
	item_reward.target_id = "moon_leaf"
	item_reward.quantity = 5

	var strength_reward := RewardDefinition.new()
	strength_reward.reward_id = "strength_reward"
	strength_reward.reward_type = RewardDefinition.RewardType.STAT
	strength_reward.target_id = "strength"
	strength_reward.quantity = 5.0

	var health_reward := RewardDefinition.new()
	health_reward.reward_id = "health_reward"
	health_reward.reward_type = RewardDefinition.RewardType.STAT
	health_reward.target_id = "health"
	health_reward.quantity = 20.0

	var bundle := RewardBundle.new()
	bundle.bundle_id = "mixed_reward_bundle"
	bundle.display_name = "Mixed Reward Bundle"

	bundle.rewards.append(item_reward)
	bundle.rewards.append(strength_reward)
	bundle.rewards.append(health_reward)

	var success := distributor.distribute_bundle(bundle)

	print("Mixed bundle distributed: ", success)
	print("Expected: true")
	print("Test: ", "PASS" if success else "FAIL")

	print("Moon Leaves received: ", inventory.get_item_count("moon_leaf"))
	print("Expected: 5")
	print("Test: ", "PASS" if inventory.get_item_count("moon_leaf") == 5 else "FAIL")

	print("Strength: ", player_stats.get_value("strength"))
	print("Expected: 15.0")
	print("Test: ", "PASS" if is_equal_approx(player_stats.get_value("strength"), 15.0) else "FAIL")

	print("Health: ", player_stats.get_value("health"))
	print("Expected: 70.0")
	print("Test: ", "PASS" if is_equal_approx(player_stats.get_value("health"), 70.0) else "FAIL")
	print("")


func test_missing_targets() -> void:
	print("Testing missing reward targets...")

	var unknown_item := RewardDefinition.new()
	unknown_item.reward_id = "unknown_item_reward"
	unknown_item.reward_type = RewardDefinition.RewardType.ITEM
	unknown_item.target_id = "unknown_item"
	unknown_item.quantity = 3

	var item_success := distributor.distribute_reward(unknown_item)

	print("Unknown item rejected: ", not item_success)
	print("Expected: true")
	print("Test: ", "PASS" if not item_success else "FAIL")

	var unknown_stat := RewardDefinition.new()
	unknown_stat.reward_id = "unknown_stat_reward"
	unknown_stat.reward_type = RewardDefinition.RewardType.STAT
	unknown_stat.target_id = "mana"
	unknown_stat.quantity = 10.0

	var stat_success := distributor.distribute_reward(unknown_stat)

	print("Unknown stat rejected: ", not stat_success)
	print("Expected: true")
	print("Test: ", "PASS" if not stat_success else "FAIL")

	print("Moon Leaf count unchanged: ", inventory.get_item_count("moon_leaf") == 5)
	print("Expected: true")
	print("Test: ", "PASS" if inventory.get_item_count("moon_leaf") == 5 else "FAIL")

	print("Strength unchanged: ", is_equal_approx(player_stats.get_value("strength"), 15.0))
	print("Expected: true")
	print("Test: ", "PASS" if is_equal_approx(player_stats.get_value("strength"), 15.0) else "FAIL")
	print("")
