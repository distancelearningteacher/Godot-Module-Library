# Event Bridge

## Overview

The Event Bridge is a generic event communication connector that allows independent modules to communicate through published events without directly depending on one another.

Modules can publish events containing structured data, while other modules can subscribe to those events and respond when they occur.

The Event Bridge acts as a communication layer between modules.

For example:
- Inventory publishes an event when an item is added.
- A quest system listens for that event.
- A notification system listens for that event.
- Neither system needs to know that the other exists.

This keeps modules independent, reusable, and easier to maintain.

## Design Goals

The Event Bridge follows these principles:

- **Module independence:** Modules do not need direct references to other modules.
- **Loose coupling:** Publishers do not need to know which systems are listening.
- **Reusable communication:** Any module can publish or subscribe to events.
- **Structured data:** Events carry a payload containing relevant information.
- **Safe dispatch:** Changes to subscriptions during event dispatch do not interrupt the current dispatch.
- **Payload isolation:** Each listener receives its own copy of the event payload.

The Event Bridge does not manage game logic, determine what events should exist, or decide how listeners respond.

Those responsibilities belong to the modules using it.

## Core Components

### EventData

**Location:** `data/EventData.gd`

`EventData` is a Resource representing a published event.

Exported properties:

| Property | Type | Description |
|---|---|---|
| `event_id` | String | Identifies the type of event. |
| `source_id` | String | Identifies the module or system that published it. |
| `payload` | Dictionary | Contains additional event information. |

Methods:

- `is_valid() -> bool`
  - Checks that the event ID and source ID are not empty or whitespace.
- `get_payload_copy() -> Dictionary`
  - Returns a deep copy of the event payload.

Example:

```gdscript
var event := EventData.new()

event.event_id = "inventory.item_added"
event.source_id = "inventory"

event.payload = {
	"item_id": "moon_leaf",
	"quantity": 3
}
```

### EventBus

**Location:** `runtime/EventBus.gd`

`EventBus` is a RefCounted object responsible for managing subscriptions and publishing events.

It is not an Autoload. A shared EventBus instance should be created and passed to the systems that need access to it.

#### Signal

```gdscript
signal event_published(event: EventData)
```

Emitted whenever a valid event is published.

The signal provides an EventData copy, allowing systems to observe published events independently of the listener callback mechanism.

#### Public API

| Method | Description |
|---|---|
| `subscribe(event_id, callback) -> bool` | Registers a callback for an event. |
| `unsubscribe(event_id, callback) -> bool` | Removes a callback from an event. |
| `publish_event(event) -> bool` | Publishes an EventData Resource. |
| `publish(event_id, source_id, payload = {}) -> bool` | Creates and publishes an event using individual arguments. |
| `has_listeners(event_id) -> bool` | Checks whether an event has listeners. |
| `get_listener_count(event_id) -> int` | Returns the number of listeners for an event. |
| `clear_event(event_id) -> void` | Removes all listeners for one event. |
| `clear_all() -> void` | Removes all subscriptions. |

## Subscribing to Events

Listeners register a Callable associated with an event ID.

Example:

```gdscript
var event_bus := EventBus.new()

event_bus.subscribe(
	"inventory.item_added",
	_on_item_added
)


func _on_item_added(payload: Dictionary) -> void:
	print("Item added: ", payload["item_id"])
```

The callback must accept one Dictionary argument containing the event payload.

Subscription returns `true` when successful and `false` when rejected.

Subscriptions are rejected when:
- The event ID is empty or whitespace.
- The Callable is invalid.
- The same Callable is already subscribed to that event.

The same callback may subscribe to different event IDs.

## Publishing Events

Events can be published using the convenience method:

```gdscript
event_bus.publish(
	"inventory.item_added",
	"inventory",
	{
		"item_id": "moon_leaf",
		"quantity": 3
	}
)
```

Alternatively, an EventData Resource can be created and published directly:

```gdscript
var event := EventData.new()

event.event_id = "quest.completed"
event.source_id = "quest_system"

event.payload = {
	"quest_id": "forest_trial",
	"reward": 100
}

event_bus.publish_event(event)
```

Publishing returns `true` when the event is valid, even if no listeners are registered.

Publishing returns `false` when the EventData is invalid.

## Event Naming

Event IDs should use a consistent, descriptive naming convention.

Recommended format:

`module.event_description`

Examples:

- `inventory.item_added`
- `inventory.item_removed`
- `player_stats.health_changed`
- `quest.completed`
- `dialogue.started`
- `dialogue.ended`
- `crafting.recipe_completed`

Event IDs are strings. The Event Bridge does not enforce a naming convention or require predefined event definitions.

Source IDs should identify the system publishing the event.

Examples:

- `inventory`
- `player_stats`
- `quest_system`
- `dialogue_manager`

## Payload Design

Payloads are Dictionaries containing the information listeners need to respond to an event.

Example:

```gdscript
{
	"item_id": "moon_leaf",
	"quantity": 3
}
```

Payloads should contain relevant data rather than references to entire module implementations.

Recommended practices:

- Use descriptive keys.
- Keep payloads focused on the event.
- Prefer stable identifiers over direct references to other modules.
- Avoid placing unnecessary data in event payloads.

The Event Bridge does not enforce payload schemas. Publishers and listeners are responsible for agreeing on the expected payload structure.

## Dispatch Behavior

When an event is published:

1. The EventBus validates the EventData.
2. It creates a copy of the event.
3. It emits the `event_published` signal.
4. It creates a snapshot of the registered listener list.
5. It invokes each valid listener with its own deep copy of the payload.

### Payload Isolation

Each listener receives an independent copy of the payload.

Changes made by one listener do not affect the payload received by another listener.

This prevents listeners from accidentally modifying shared event data.

### Subscription Changes During Dispatch

The EventBus uses a snapshot of the listener list during dispatch.

This means:

- A listener can unsubscribe another listener during dispatch.
- A listener can subscribe another listener during dispatch.
- Changes to subscriptions do not alter the current dispatch.
- Those changes affect subsequent publications.

A listener removed during dispatch may still receive the event currently being processed if it was already in the dispatch snapshot.

This behavior is intentional and predictable.

## Subscription Management

Subscriptions can be removed individually:

```gdscript
event_bus.unsubscribe(
	"inventory.item_added",
	_on_item_added
)
```

All listeners for one event can be removed:

```gdscript
event_bus.clear_event("inventory.item_added")
```

All subscriptions can be removed:

```gdscript
event_bus.clear_all()
```

Listener counts can be checked:

```gdscript
var count := event_bus.get_listener_count(
    "inventory.item_added"
)
```

Systems should unsubscribe when they no longer need to receive events.

Because the EventBus is RefCounted and shared by reference, the owner of the shared instance should manage its lifetime and cleanup.

## Example Integration

An Inventory module can publish an event when an item is added.

A separate notification system can subscribe:

```gdscript
event_bus.subscribe(
	"inventory.item_added",
	_on_inventory_item_added
)


func _on_inventory_item_added(payload: Dictionary) -> void:
	print(
		"You received ",
		payload["quantity"],
		" ",
		payload["item_id"]
	)
```

The Inventory module does not need to know that a notification system exists.

Likewise, the notification system does not need direct access to the Inventory module.

The Event Bridge connects them without introducing a dependency.

## Current Limitations

The current implementation intentionally keeps the Event Bridge lightweight.

It does not currently provide:

- Event priority or execution ordering controls.
- Asynchronous event processing.
- Queued or deferred event delivery.
- Event history or replay.
- Typed payload schemas.
- Wildcard or pattern-based subscriptions.
- Automatic subscription cleanup when a listener's owning object is destroyed.
- Automatic management of EventBus lifetime.

Listeners are called synchronously during publication.

Developers should keep callbacks reasonably lightweight and manage subscriptions as part of their systems' lifecycles.

## Testing

**Test Bench:** `examples/event_bridge/EventBridgeTestBench.tscn`

The test bench verifies:

- Successful subscriptions and event publishing.
- Duplicate subscription rejection.
- Unsubscription behavior.
- Publishing without listeners.
- EventData Resource publishing.
- The `event_published` signal.
- Payload isolation between listeners.
- Listener counts and individual event cleanup.
- Clearing all subscriptions.
- Invalid event IDs and callbacks.
- Invalid EventData rejection.
- Unsubscribing another listener during dispatch.

All current Event Bridge test bench checks pass.

## Related Components

The Event Bridge is designed to work alongside other independent modules and connectors.

Potential integrations include:

- Inventory
- Player Stats
- Dialogue
- Quest systems
- Crafting
- Condition Evaluator
- Reward Distributor

These integrations should be implemented through separate connectors or module-level publishing and subscription logic rather than adding direct dependencies to the Event Bridge.

## Design Philosophy

The Event Bridge provides communication, not behavior.

It allows modules to announce that something happened without knowing who needs that information.

This supports the library's central design goal: independent, reusable modules connected through optional, clearly defined connectors.
