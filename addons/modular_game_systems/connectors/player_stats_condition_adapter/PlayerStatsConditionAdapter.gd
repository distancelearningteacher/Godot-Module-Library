extends RefCounted
class_name PlayerStatsConditionAdapter


var player_stats: PlayerStats


func setup(source_player_stats: PlayerStats) -> void:
	player_stats = source_player_stats


func get_condition_value(value_id: String) -> Variant:
	if player_stats == null:
		return null

	if value_id.strip_edges().is_empty():
		return null

	if not player_stats.has_stat(value_id):
		return null

	return player_stats.get_value(value_id)
