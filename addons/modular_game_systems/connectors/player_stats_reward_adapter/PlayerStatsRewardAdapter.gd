
extends RefCounted
class_name PlayerStatsRewardAdapter

var player_stats: PlayerStats


# Connects the adapter to a PlayerStats instance.
func setup(source_player_stats: PlayerStats) -> void:
	player_stats = source_player_stats


# Receives a reward and attempts to modify a player stat.
func grant_reward(target_id: String, quantity: float) -> bool:
	if player_stats == null:
		return false

	if target_id.strip_edges().is_empty():
		return false

	if quantity <= 0.0:
		return false

	if not player_stats.has_stat(target_id):
		return false

	return player_stats.modify_value(target_id, quantity)
