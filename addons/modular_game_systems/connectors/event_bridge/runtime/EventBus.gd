
extends RefCounted
class_name EventBus


signal event_published(event: EventData)

var _listeners: Dictionary = {}


func subscribe(event_id: String, callback: Callable) -> bool:
	if event_id.strip_edges().is_empty():
		return false

	if not callback.is_valid():
		return false

	if not _listeners.has(event_id):
		_listeners[event_id] = []

	var listeners: Array = _listeners[event_id]

	if listeners.has(callback):
		return false

	listeners.append(callback)
	return true


func unsubscribe(event_id: String, callback: Callable) -> bool:
	if not _listeners.has(event_id):
		return false

	var listeners: Array = _listeners[event_id]

	if not listeners.has(callback):
		return false

	listeners.erase(callback)

	if listeners.is_empty():
		_listeners.erase(event_id)

	return true


func publish_event(event: EventData) -> bool:
	if event == null or not event.is_valid():
		return false

	var event_copy := event.duplicate(true) as EventData
	event_copy.payload = event.get_payload_copy()

	event_published.emit(event_copy)

	if not _listeners.has(event.event_id):
		return true

	# Duplicate the listener list so subscriptions can safely change
	# during event dispatch.
	var listeners: Array = _listeners[event.event_id].duplicate()

	for callback in listeners:
		if callback.is_valid():
			callback.call(event_copy.get_payload_copy())

	return true


func publish(
	event_id: String,
	source_id: String,
	payload: Dictionary = {}
) -> bool:

	var event := EventData.new()
	event.event_id = event_id
	event.source_id = source_id
	event.payload = payload.duplicate(true)

	return publish_event(event)


func has_listeners(event_id: String) -> bool:
	if not _listeners.has(event_id):
		return false

	return not _listeners[event_id].is_empty()


func clear_event(event_id: String) -> void:
	_listeners.erase(event_id)


func clear_all() -> void:
	_listeners.clear()


func get_listener_count(event_id: String) -> int:
	if not _listeners.has(event_id):
		return 0

	return _listeners[event_id].size()
