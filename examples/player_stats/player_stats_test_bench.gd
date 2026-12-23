extends Node

const HEALTH: StatDefinition = preload("res://examples/player_stats/resources/health.tres")
const STRENGTH: StatDefinition = preload("res://examples/player_stats/resources/strength.tres")
const INTELLIGENCE: StatDefinition = preload("res://examples/player_stats/resources/intelligence.tres")

var player_stats: PlayerStats


func _ready() -> void:
	print("--- PLAYER STATS TEST BENCH ---")

	player_stats = PlayerStats.new()

	player_stats.stats_changed.connect(_on_stats_changed)
	player_stats.stat_changed.connect(_on_stat_changed)

	print("\nAdding stat definitions...")
	print("Health added: ", player_stats.add_stat(HEALTH))
	print("Strength added: ", player_stats.add_stat(STRENGTH))
	print("Intelligence added: ", player_stats.add_stat(INTELLIGENCE))

	print("\nStarting values:")
	print("Health: ", player_stats.get_value("health"))
	print("Strength: ", player_stats.get_value("strength"))
	print("Intelligence: ", player_stats.get_value("intelligence"))

	print("\nModifying stats...")
	player_stats.modify_value("health", -25.0)
	player_stats.modify_value("strength", 5.0)

	print("Health after damage: ", player_stats.get_value("health"))
	print("Strength after increase: ", player_stats.get_value("strength"))

	print("\nTesting percentages...")
	print("Health percentage: ", player_stats.get_percentage("health"))
	print("Strength percentage: ", player_stats.get_percentage("strength"))

	print("\nTesting limits...")
	player_stats.set_value("health", 150.0)
	print("Health after setting to 150: ", player_stats.get_value("health"))

	player_stats.set_value("strength", -10.0)
	print("Strength after setting to -10: ", player_stats.get_value("strength"))

	print("\nTesting stat checks...")
	print("Has Health: ", player_stats.has_stat("health"))
	print("Has Mana: ", player_stats.has_stat("mana"))

	print("\nResetting stats...")
	player_stats.reset_all()

	print("Health after reset: ", player_stats.get_value("health"))
	print("Strength after reset: ", player_stats.get_value("strength"))

	print("\n--- TEST COMPLETE ---")


func _on_stats_changed() -> void:
	print("[SIGNAL] Stats collection changed!")


func _on_stat_changed(stat_id: String, new_value: float, old_value: float) -> void:
	print("[SIGNAL] ", stat_id, " changed from ", old_value, " to ", new_value)
