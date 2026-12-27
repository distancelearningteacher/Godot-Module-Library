
extends Resource
class_name ConditionGroup

const MAX_NESTING_DEPTH := 32

enum LogicMode {
	AND,
	OR
}

@export_group("Group Settings")
@export var logic_mode: LogicMode = LogicMode.AND

@export_group("Conditions")
@export var conditions: Array[ConditionDefinition] = []

@export_group("Nested Groups")
@export var nested_groups: Array[ConditionGroup] = []


func is_valid() -> bool:
	return _is_valid({}, 0)


func _is_valid(
	visited: Dictionary,
	depth: int
) -> bool:

	if depth > MAX_NESTING_DEPTH:
		return false

	var instance_id := get_instance_id()

	# Detect circular references.
	if visited.has(instance_id):
		return false

	visited[instance_id] = true

	if conditions.is_empty() and nested_groups.is_empty():
		visited.erase(instance_id)
		return false

	for condition in conditions:
		if condition == null or not condition.is_valid():
			visited.erase(instance_id)
			return false

	for group in nested_groups:
		if group == null or not group._is_valid(visited, depth + 1):
			visited.erase(instance_id)
			return false

	visited.erase(instance_id)
	return true
