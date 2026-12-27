
extends Node


var event_bus: EventBus

var received_event_count: int = 0
var last_received_payload: Dictionary = {}
var received_event_data: EventData
var published_signal_count: int = 0
var dispatch_order: Array[String] = []
var callback_to_remove: Callable


func _ready() -> void:
	event_bus = EventBus.new()
	event_bus.event_published.connect(_on_event_published)

	print("\n--- EVENT BRIDGE TEST BENCH ---\n")

	test_subscription_and_publishing()
	test_unsubscription()
	test_event_without_listeners()
	test_event_data_resource()
	test_payload_isolation()
	test_listener_management()
	test_clear_all()
	test_invalid_input()
	test_unsubscribe_during_dispatch()

	print("\n--- EVENT BRIDGE TEST COMPLETE ---")


func test_subscription_and_publishing() -> void:
	print("Testing subscription and publishing...")

	var callback := Callable(self, "_on_inventory_item_added")

	var subscribed := event_bus.subscribe(
		"inventory.item_added",
		callback
	)

	print("Subscription successful: ", subscribed)
	print("Expected: true")
	print("Test: ", "PASS" if subscribed else "FAIL")

	# Duplicate subscriptions should be rejected.
	var duplicate_subscription := event_bus.subscribe(
	"inventory.item_added",
	callback
)

	print("Duplicate subscription rejected: ", not duplicate_subscription)
	print("Expected: true")
	print("Test: ", "PASS" if not duplicate_subscription else "FAIL")

	# Publish an event.
	event_bus.publish(
		"inventory.item_added",
		"inventory",
		{
			"item_id": "moon_leaf",
			"quantity": 3
		}
	)

	print("\nReceived event count: ", received_event_count)
	print("Expected: 1")
	print("Test: ", "PASS" if received_event_count == 1 else "FAIL")

	print("Received item: ", last_received_payload.get("item_id", ""))
	print("Expected: moon_leaf")
	print(
		"Test: ",
		"PASS" if last_received_payload.get("item_id") == "moon_leaf" else "FAIL"
	)

	print("Received quantity: ", last_received_payload.get("quantity", 0))
	print("Expected: 3")
	print(
		"Test: ",
		"PASS" if last_received_payload.get("quantity") == 3 else "FAIL"
	)

	print("")

	
func test_unsubscription() -> void:
	print("Testing unsubscription...")

	var callback := Callable(self, "_on_inventory_item_added")

	var unsubscribed := event_bus.unsubscribe(
		"inventory.item_added",
		callback
	)

	print("Unsubscription successful: ", unsubscribed)
	print("Expected: true")
	print("Test: ", "PASS" if unsubscribed else "FAIL")

	# Publishing after unsubscription should not reach the listener.
	event_bus.publish(
		"inventory.item_added",
		"inventory",
		{
			"item_id": "forest_herb",
			"quantity": 2
		}
	)

	print("Received event count after unsubscription: ", received_event_count)
	print("Expected: 1")
	print("Test: ", "PASS" if received_event_count == 1 else "FAIL")

	print("")


func test_event_without_listeners() -> void:
	print("Testing event without listeners...")

	var published := event_bus.publish(
		"quest.completed",
		"quest_system",
		{
			"quest_id": "forest_trial"
		}
	)

	print("Publishing without listeners succeeds: ", published)
	print("Expected: true")
	print("Test: ", "PASS" if published else "FAIL")

	print("")


func _on_inventory_item_added(payload: Dictionary) -> void:
	received_event_count += 1
	last_received_payload = payload.duplicate(true)


func test_event_data_resource() -> void:
	print("Testing EventData resource publishing...")

	published_signal_count = 0
	received_event_data = null

	var event := EventData.new()
	event.event_id = "quest.completed"
	event.source_id = "quest_system"
	event.payload = {
		"quest_id": "forest_trial",
		"reward": 100
	}

	var published := event_bus.publish_event(event)

	print("Event published successfully: ", published)
	print("Expected: true")
	print("Test: ", "PASS" if published else "FAIL")

	print("Signal received: ", published_signal_count)
	print("Expected: 1")
	print(
		"Test: ",
		"PASS" if published_signal_count == 1 else "FAIL"
	)

	print("Received event ID: ", received_event_data.event_id)
	print("Expected: quest.completed")
	print(
		"Test: ",
		"PASS" if received_event_data.event_id == "quest.completed" else "FAIL"
	)

	print("Received source ID: ", received_event_data.source_id)
	print("Expected: quest_system")
	print(
		"Test: ",
		"PASS" if received_event_data.source_id == "quest_system" else "FAIL"
	)

	print("Received reward: ", received_event_data.payload.get("reward"))
	print("Expected: 100")
	print(
		"Test: ",
		"PASS" if received_event_data.payload.get("reward") == 100 else "FAIL"
	)

	print("")

func _on_event_published(event: EventData) -> void:
	published_signal_count += 1
	received_event_data = event


func test_payload_isolation() -> void:
	print("Testing payload isolation...")

	var listener_a := Callable(self, "_on_listener_a")
	var listener_b := Callable(self, "_on_listener_b")

	event_bus.subscribe("test.payload", listener_a)
	event_bus.subscribe("test.payload", listener_b)

	event_bus.publish(
		"test.payload",
		"test_source",
		{"quantity": 3}
	)

	print("Listener A changed quantity to: ", listener_a_quantity)
	print("Expected: 999")
	print(
		"Test: ",
		"PASS" if listener_a_quantity == 999 else "FAIL"
	)

	print("Listener B received quantity: ", listener_b_quantity)
	print("Expected: 3")
	print(
		"Test: ",
		"PASS" if listener_b_quantity == 3 else "FAIL"
	)

	event_bus.unsubscribe("test.payload", listener_a)
	event_bus.unsubscribe("test.payload", listener_b)

	print("")


var listener_a_quantity: int = 0
var listener_b_quantity: int = 0


func _on_listener_a(payload: Dictionary) -> void:
	payload["quantity"] = 999
	listener_a_quantity = payload["quantity"]


func _on_listener_b(payload: Dictionary) -> void:
	listener_b_quantity = payload["quantity"]

func test_listener_management() -> void:
	print("Testing listener management...")

	var callback_a := Callable(self, "_on_listener_a")
	var callback_b := Callable(self, "_on_listener_b")

	# Add two listeners to the same event.
	event_bus.subscribe("test.management", callback_a)
	event_bus.subscribe("test.management", callback_b)

	print("Listener count after subscribing: ", event_bus.get_listener_count("test.management"))
	print("Expected: 2")
	print("Test: ", "PASS" if event_bus.get_listener_count("test.management") == 2 else "FAIL")

	# Remove one listener.
	event_bus.unsubscribe("test.management", callback_a)

	print("Listener count after unsubscribing: ", event_bus.get_listener_count("test.management"))
	print("Expected: 1")
	print("Test: ", "PASS" if event_bus.get_listener_count("test.management") == 1 else "FAIL")

	# Clear the remaining listeners for this event.
	event_bus.clear_event("test.management")

	print("Listener count after clearing event: ", event_bus.get_listener_count("test.management"))
	print("Expected: 0")
	print("Test: ", "PASS" if event_bus.get_listener_count("test.management") == 0 else "FAIL")

	print("")

func test_clear_all() -> void:
	print("Testing clear all...")

	var callback_a := Callable(self, "_on_listener_a")
	var callback_b := Callable(self, "_on_listener_b")

	event_bus.subscribe("test.event_a", callback_a)
	event_bus.subscribe("test.event_b", callback_b)

	print("Event A listener count: ", event_bus.get_listener_count("test.event_a"))
	print("Expected: 1")
	print("Test: ", "PASS" if event_bus.get_listener_count("test.event_a") == 1 else "FAIL")

	print("Event B listener count: ", event_bus.get_listener_count("test.event_b"))
	print("Expected: 1")
	print("Test: ", "PASS" if event_bus.get_listener_count("test.event_b") == 1 else "FAIL")

	# Remove every subscription from the bus.
	event_bus.clear_all()

	print("Event A count after clear_all: ", event_bus.get_listener_count("test.event_a"))
	print("Expected: 0")
	print("Test: ", "PASS" if event_bus.get_listener_count("test.event_a") == 0 else "FAIL")

	print("Event B count after clear_all: ", event_bus.get_listener_count("test.event_b"))
	print("Expected: 0")
	print("Test: ", "PASS" if event_bus.get_listener_count("test.event_b") == 0 else "FAIL")

	print("")

func test_invalid_input() -> void:
	print("Testing invalid input...")

	# Empty event ID should be rejected.
	var empty_event_id := event_bus.subscribe(
		"",
		Callable(self, "_on_listener_a")
	)

	print("Empty event ID rejected: ", not empty_event_id)
	print("Expected: true")
	print("Test: ", "PASS" if not empty_event_id else "FAIL")

	# Invalid callback should be rejected.
	var invalid_callback := event_bus.subscribe(
		"test.invalid",
		Callable()
	)

	print("Invalid callback rejected: ", not invalid_callback)
	print("Expected: true")
	print("Test: ", "PASS" if not invalid_callback else "FAIL")

	# Invalid EventData should not publish.
	var invalid_event := EventData.new()
	invalid_event.event_id = ""
	invalid_event.source_id = "test_source"

	var invalid_publish := event_bus.publish_event(invalid_event)

	print("Invalid EventData rejected: ", not invalid_publish)
	print("Expected: true")
	print("Test: ", "PASS" if not invalid_publish else "FAIL")

	# Missing source ID should also be rejected.
	var missing_source := EventData.new()
	missing_source.event_id = "test.invalid"
	missing_source.source_id = ""

	var missing_source_publish := event_bus.publish_event(missing_source)

	print("Missing source ID rejected: ", not missing_source_publish)
	print("Expected: true")
	print("Test: ", "PASS" if not missing_source_publish else "FAIL")

	print("")

func test_unsubscribe_during_dispatch() -> void:
	print("Testing unsubscribe during dispatch...")

	dispatch_order.clear()

	var callback_a := Callable(self, "_on_dispatch_listener_a")
	callback_to_remove = Callable(self, "_on_dispatch_listener_b")

	event_bus.subscribe("test.dispatch", callback_a)
	event_bus.subscribe("test.dispatch", callback_to_remove)

	event_bus.publish(
		"test.dispatch",
		"test_source"
	)

	print("Dispatch order: ", dispatch_order)
	print("Expected: [A, B]")
	print("Test: ", "PASS" if dispatch_order == ["A", "B"] else "FAIL")

	print("Remaining listeners: ", event_bus.get_listener_count("test.dispatch"))
	print("Expected: 1")
	print("Test: ", "PASS" if event_bus.get_listener_count("test.dispatch") == 1 else "FAIL")

	event_bus.clear_event("test.dispatch")

	print("")

func _on_dispatch_listener_a(_payload: Dictionary) -> void:
	dispatch_order.append("A")

	event_bus.unsubscribe(
		"test.dispatch",
		callback_to_remove
	)

func _on_dispatch_listener_b(_payload: Dictionary) -> void:
	dispatch_order.append("B")
