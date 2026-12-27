extends RefCounted
class_name ConditionSourceRegistry

var _sources: Dictionary = {}


func register_source(source_id: String, source: Object) -> bool:
	if source_id.strip_edges().is_empty():
		return false

	if source == null:
		return false

	if not source.has_method("get_condition_value"):
		return false

	_sources[source_id] = source
	return true


func unregister_source(source_id: String) -> bool:
	if not _sources.has(source_id):
		return false

	_sources.erase(source_id)
	return true


func has_source(source_id: String) -> bool:
	return _sources.has(source_id)


func get_source(source_id: String) -> Object:
	if not _sources.has(source_id):
		return null

	return _sources[source_id]


func get_value(source_id: String, value_id: String) -> Variant:
	var source := get_source(source_id)

	if source == null:
		return null

	return source.get_condition_value(value_id)


func clear() -> void:
	_sources.clear()
