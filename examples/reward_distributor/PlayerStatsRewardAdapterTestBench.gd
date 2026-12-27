
extends Node

var player_stats: PlayerStats
var adapter: PlayerStatsRewardAdapter


func _ready() -> void:
	print("--- PLAYER STATS REWARD ADAPTER TEST ---")
	print("")

	setup_test()
	test_successful_rewards()
	test_missing_stat()
	test_invalid_rewards()

	print("--- PLAYER STATS REWARD ADAPTER TEST COMPLETE ---")


func setup_test() -> void:
	print("Setting up test...")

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
	health.starting_value = 100.0
	health.minimum_value = 0.0
	health.maximum_value = 100.0

	player_stats.add_stat(strength)
	player_stats.add_stat(health)

	adapter = PlayerStatsRewardAdapter.new()
	adapter.setup(player_stats)

	print("Player Stats created: ", player_stats != null)
	print("Adapter connected: ", adapter.player_stats == player_stats)
	print("Expected: true")
	print("Test: ", "PASS" if adapter.player_stats == player_stats else "FAIL")
	print("")


func test_successful_rewards() -> void:
	print("Testing successful rewards...")

	var strength_success := adapter.grant_reward("strength", 5.0)

	print("Strength reward granted: ", strength_success)
	print("Expected: true")
	print("Test: ", "PASS" if strength_success else "FAIL")

	print("Strength value: ", player_stats.get_value("strength"))
	print("Expected: 15.0")
	print("Test: ", "PASS" if is_equal_approx(player_stats.get_value("strength"), 15.0) else "FAIL")

	var fractional_success := adapter.grant_reward("strength", 2.5)

	print("Fractional reward granted: ", fractional_success)
	print("Expected: true")
	print("Test: ", "PASS" if fractional_success else "FAIL")

	print("Strength after fractional reward: ", player_stats.get_value("strength"))
	print("Expected: 17.5")
	print("Test: ", "PASS" if is_equal_approx(player_stats.get_value("strength"), 17.5) else "FAIL")
	print("")


func test_missing_stat() -> void:
	print("Testing missing stat...")

	var success := adapter.grant_reward("mana", 10.0)

	print("Missing stat rejected: ", not success)
	print("Expected: true")
	print("Test: ", "PASS" if not success else "FAIL")

	print("Health unchanged: ", is_equal_approx(player_stats.get_value("health"), 100.0))
	print("Expected: true")
	print("Test: ", "PASS" if is_equal_approx(player_stats.get_value("health"), 100.0) else "FAIL")
	print("")


func test_invalid_rewards() -> void:
	print("Testing invalid rewards...")

	var empty_id := adapter.grant_reward("", 5.0)

	print("Empty stat ID rejected: ", not empty_id)
	print("Expected: true")
	print("Test: ", "PASS" if not empty_id else "FAIL")

	var zero_quantity := adapter.grant_reward("strength", 0.0)

	print("Zero quantity rejected: ", not zero_quantity)
	print("Expected: true")
	print("Test: ", "PASS" if not zero_quantity else "FAIL")

	var negative_quantity := adapter.grant_reward("strength", -5.0)

	print("Negative quantity rejected: ", not negative_quantity)
	print("Expected: true")
	print("Test: ", "PASS" if not negative_quantity else "FAIL")

	print("")
