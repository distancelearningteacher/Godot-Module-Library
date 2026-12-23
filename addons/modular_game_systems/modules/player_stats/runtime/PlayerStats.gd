extends Resource
class_name PlayerStats

signal stats_changed
signal stat_changed(stat_id: String, new_value: float, old_value: float)


var _stats: Dictionary = {}


# Adds a stat using its definition.
func add_stat(definition: StatDefinition) -> bool:
	if definition == null or not definition.is_valid():
		return false

	if _stats.has(definition.stat_id):
		return false

	var stat := StatValue.new()
	stat.setup(definition)

	_stats[definition.stat_id] = stat

	stats_changed.emit()
	return true


# Removes a stat.
func remove_stat(stat_id: String) -> bool:
	if not _stats.has(stat_id):
		return false

	_stats.erase(stat_id)
	stats_changed.emit()
	return true


# Checks whether a stat exists.
func has_stat(stat_id: String) -> bool:
	return _stats.has(stat_id)


# Returns a stat's current value.
func get_value(stat_id: String) -> float:
	if not _stats.has(stat_id):
		return 0.0

	return _stats[stat_id].current_value


# Sets a stat to a specific value.
func set_value(stat_id: String, value: float) -> bool:
	if not _stats.has(stat_id):
		return false

	var stat: StatValue = _stats[stat_id]
	var old_value := stat.current_value

	stat.set_value(value)

	if not is_equal_approx(old_value, stat.current_value):
		stat_changed.emit(stat_id, stat.current_value, old_value)
		stats_changed.emit()

	return true


# Modifies a stat by a specified amount.
func modify_value(stat_id: String, amount: float) -> bool:
	if not _stats.has(stat_id):
		return false

	return set_value(stat_id, get_value(stat_id) + amount)


# Returns the percentage of a stat's permitted range.
func get_percentage(stat_id: String) -> float:
	if not _stats.has(stat_id):
		return 0.0

	return _stats[stat_id].get_percentage()


# Returns a list of all stat IDs.
func get_stat_ids() -> Array[String]:
	var result: Array[String] = []

	for stat_id in _stats:
		result.append(stat_id)

	return result


# Restores every stat to its starting value.
func reset_all() -> void:
	for stat_id in _stats:
		var stat: StatValue = _stats[stat_id]
		var old_value := stat.current_value

		stat.reset()

		if not is_equal_approx(old_value, stat.current_value):
			stat_changed.emit(stat_id, stat.current_value, old_value)

	stats_changed.emit()


# Removes every stat.
func clear() -> void:
	if _stats.is_empty():
		return

	_stats.clear()
	stats_changed.emit()
