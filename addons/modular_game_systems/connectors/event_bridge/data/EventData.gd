
extends Resource
class_name EventData


@export_group("Event Information")
@export var event_id: String = ""
@export var source_id: String = ""

@export_group("Event Payload")
@export var payload: Dictionary = {}


func is_valid() -> bool:
	if event_id.strip_edges().is_empty():
		return false

	if source_id.strip_edges().is_empty():
		return false

	return true


func get_payload_copy() -> Dictionary:
	return payload.duplicate(true)
