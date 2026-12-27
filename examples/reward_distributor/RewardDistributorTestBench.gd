
extends Node

var distributor: RewardDistributor

var received_item_rewards: Array[Dictionary] = []
var received_stat_rewards: Array[Dictionary] = []

func _ready() -> void:
	distributor = RewardDistributor.new()

	print("--- REWARD DISTRIBUTOR TEST BENCH ---")
	print("")

	test_handler_registration()
	test_individual_rewards()
	test_reward_bundle()
	test_missing_handler()
	test_invalid_reward()
	test_partial_bundle_failure()

	print("--- REWARD DISTRIBUTOR TEST COMPLETE ---")


func test_handler_registration() -> void:
	print("Testing handler registration...")

	var item_registered := distributor.register_handler(
		RewardDefinition.RewardType.ITEM,
		_handle_item_reward
	)

	print("Item handler registered: ", item_registered)
	print("Expected: true")
	print("Test: ", "PASS" if item_registered else "FAIL")

	var stat_registered := distributor.register_handler(
		RewardDefinition.RewardType.STAT,
		_handle_stat_reward
	)

	print("Stat handler registered: ", stat_registered)
	print("Expected: true")
	print("Test: ", "PASS" if stat_registered else "FAIL")

	var duplicate_registered := distributor.register_handler(
		RewardDefinition.RewardType.ITEM,
		_handle_item_reward
	)

	print("Duplicate handler rejected: ", not duplicate_registered)
	print("Expected: true")
	print("Test: ", "PASS" if not duplicate_registered else "FAIL")
	print("")


func test_individual_rewards() -> void:
	print("Testing individual rewards...")

	var item_reward := RewardDefinition.new()
	item_reward.reward_id = "moon_leaf_reward"
	item_reward.reward_type = RewardDefinition.RewardType.ITEM
	item_reward.target_id = "moon_leaf"
	item_reward.quantity = 3

	var item_success := distributor.distribute_reward(item_reward)

	print("Item reward distributed: ", item_success)
	print("Expected: true")
	print("Test: ", "PASS" if item_success else "FAIL")

	var stat_reward := RewardDefinition.new()
	stat_reward.reward_id = "strength_reward"
	stat_reward.reward_type = RewardDefinition.RewardType.STAT
	stat_reward.target_id = "strength"
	stat_reward.quantity = 5

	var stat_success := distributor.distribute_reward(stat_reward)

	print("Stat reward distributed: ", stat_success)
	print("Expected: true")
	print("Test: ", "PASS" if stat_success else "FAIL")

	print("Received item target: ", received_item_rewards[0]["target_id"])
	print("Expected: moon_leaf")
	print("Test: ", "PASS" if received_item_rewards[0]["target_id"] == "moon_leaf" else "FAIL")

	print("Received item quantity: ", received_item_rewards[0]["quantity"])
	print("Expected: 3.0")
	print("Test: ", "PASS" if is_equal_approx(received_item_rewards[0]["quantity"], 3.0) else "FAIL")

	print("Received stat target: ", received_stat_rewards[0]["target_id"])
	print("Expected: strength")
	print("Test: ", "PASS" if received_stat_rewards[0]["target_id"] == "strength" else "FAIL")

	print("Received stat quantity: ", received_stat_rewards[0]["quantity"])
	print("Expected: 5.0")
	print("Test: ", "PASS" if is_equal_approx(received_stat_rewards[0]["quantity"], 5.0) else "FAIL")
	print("")


func test_reward_bundle() -> void:
	print("Testing reward bundle...")

	var bundle := RewardBundle.new()
	bundle.bundle_id = "quest_completion"
	bundle.display_name = "Quest Completion"
	bundle.description = "Rewards for completing a quest."

	var item_reward := RewardDefinition.new()
	item_reward.reward_id = "gold_reward"
	item_reward.reward_type = RewardDefinition.RewardType.ITEM
	item_reward.target_id = "gold"
	item_reward.quantity = 50

	var stat_reward := RewardDefinition.new()
	stat_reward.reward_id = "intelligence_reward"
	stat_reward.reward_type = RewardDefinition.RewardType.STAT
	stat_reward.target_id = "intelligence"
	stat_reward.quantity = 2

	bundle.rewards.append(item_reward)
	bundle.rewards.append(stat_reward)

	var bundle_success := distributor.distribute_bundle(bundle)

	print("Bundle distributed: ", bundle_success)
	print("Expected: true")
	print("Test: ", "PASS" if bundle_success else "FAIL")

	print("Bundle reward count: ", bundle.get_reward_count())
	print("Expected: 2")
	print("Test: ", "PASS" if bundle.get_reward_count() == 2 else "FAIL")

	print("Total item rewards received: ", received_item_rewards.size())
	print("Expected: 2")
	print("Test: ", "PASS" if received_item_rewards.size() == 2 else "FAIL")

	print("Total stat rewards received: ", received_stat_rewards.size())
	print("Expected: 2")
	print("Test: ", "PASS" if received_stat_rewards.size() == 2 else "FAIL")
	print("")


func test_missing_handler() -> void:
	print("Testing missing handler...")

	var reward := RewardDefinition.new()
	reward.reward_id = "unhandled_reward"
	reward.reward_type = RewardDefinition.RewardType.ITEM
	reward.target_id = "unhandled_item"
	reward.quantity = 1

	# Temporarily remove the ITEM handler.
	distributor.unregister_handler(RewardDefinition.RewardType.ITEM)

	var success := distributor.distribute_reward(reward)

	print("Reward rejected without handler: ", not success)
	print("Expected: true")
	print("Test: ", "PASS" if not success else "FAIL")

	# Restore the ITEM handler for subsequent tests.
	var restored := distributor.register_handler(
		RewardDefinition.RewardType.ITEM,
		_handle_item_reward
	)

	print("Item handler restored: ", restored)
	print("Expected: true")
	print("Test: ", "PASS" if restored else "FAIL")
	print("")


func test_invalid_reward() -> void:
	print("Testing invalid reward...")

	var reward := RewardDefinition.new()
	reward.reward_id = "invalid_reward"
	reward.reward_type = RewardDefinition.RewardType.ITEM
	reward.target_id = "moon_leaf"
	reward.quantity = 0

	var success := distributor.distribute_reward(reward)

	print("Zero-quantity reward rejected: ", not success)
	print("Expected: true")
	print("Test: ", "PASS" if not success else "FAIL")

	print("Item reward count unchanged: ", received_item_rewards.size() == 2)
	print("Expected: true")
	print("Test: ", "PASS" if received_item_rewards.size() == 2 else "FAIL")
	print("")


func test_partial_bundle_failure() -> void:
	print("Testing partial bundle failure...")

	var bundle := RewardBundle.new()
	bundle.bundle_id = "partial_failure_test"
	bundle.display_name = "Partial Failure Test"

	# This reward should succeed.
	var successful_reward := RewardDefinition.new()
	successful_reward.reward_id = "successful_item"
	successful_reward.reward_type = RewardDefinition.RewardType.ITEM
	successful_reward.target_id = "moon_leaf"
	successful_reward.quantity = 2

	# This reward should fail because no handler is registered.
	var failed_reward := RewardDefinition.new()
	failed_reward.reward_id = "failed_stat"
	failed_reward.reward_type = RewardDefinition.RewardType.STAT
	failed_reward.target_id = "missing_stat"
	failed_reward.quantity = 5

	bundle.rewards.append(successful_reward)
	bundle.rewards.append(failed_reward)

	# Remove the STAT handler to force the second reward to fail.
	distributor.unregister_handler(RewardDefinition.RewardType.STAT)

	var item_count_before := received_item_rewards.size()
	var bundle_success := distributor.distribute_bundle(bundle)
	var item_count_after := received_item_rewards.size()

	print("Bundle reports failure: ", not bundle_success)
	print("Expected: true")
	print("Test: ", "PASS" if not bundle_success else "FAIL")

	print("Successful reward still applied: ", item_count_after == item_count_before + 1)
	print("Expected: true")
	print("Test: ", "PASS" if item_count_after == item_count_before + 1 else "FAIL")

	# Restore the STAT handler.
	var restored := distributor.register_handler(
		RewardDefinition.RewardType.STAT,
		_handle_stat_reward
	)

	print("Stat handler restored: ", restored)
	print("Expected: true")
	print("Test: ", "PASS" if restored else "FAIL")
	print("")


func _handle_item_reward(target_id: String, quantity: float) -> bool:
	received_item_rewards.append({
		"target_id": target_id,
		"quantity": quantity
	})
	return true


func _handle_stat_reward(target_id: String, quantity: float) -> bool:
	received_stat_rewards.append({
		"target_id": target_id,
		"quantity": quantity
	})
	return true
