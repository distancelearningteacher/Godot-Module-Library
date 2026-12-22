# Inventory Module

## Overview

The Inventory module provides a reusable, independent system for managing item collections.

It supports:
- Stackable items
- Configurable stack limits per item
- Optional inventory slot capacity
- Adding and removing items
- Checking item quantities
- Inventory change signals

The module has no required UI and does not depend on other gameplay modules.

## Folder Structure

- `data/ItemDefinition.gd` — Defines item properties.
- `data/InventoryStack.gd` — Represents an item stack.
- `runtime/Inventory.gd` — Manages inventory contents.

## Creating an Item

Create a Resource of type `ItemDefinition` and configure:

| Property | Description |
|---|---|
| item_id | Unique identifier for the item |
| display_name | Name displayed to the player |
| description | Item description |
| icon | Optional Texture2D icon |
| max_stack_size | Maximum quantity in one stack |

Save the Resource as a `.tres` file.

## Creating an Inventory

```gdscript
var inventory := Inventory.new()
inventory.slot_capacity = 10
```

A capacity of `0` means unlimited slots.

## Public API

| Method | Description |
|---|---|
| add_item(item, quantity) | Adds items and returns the amount successfully added |
| remove_item(item_id, quantity) | Removes items and returns the amount successfully removed |
| has_item(item_id, quantity) | Checks whether enough items exist |
| get_item_count(item_id) | Returns the total quantity of an item |
| get_items() | Returns copies of all inventory stacks |
| is_full() | Checks whether the slot limit has been reached |
| clear() | Removes all items |

## Signals

- `inventory_changed` — Emitted when inventory contents change.
- `item_added(item_id, quantity)` — Emitted when items are added.
- `item_removed(item_id, quantity)` — Emitted when items are removed.

## Example

```gdscript
var added := inventory.add_item(moon_leaf, 5)

if inventory.has_item("moon_leaf", 3):
	print("Enough Moon Leaves!")

var removed := inventory.remove_item("moon_leaf", 2)
```

## Design Notes

- Item definitions are Resources and can be reused across inventories.
- Inventories manage their own runtime contents.
- Other systems should interact through the public API rather than modifying internal stacks.
- Unique individual items are not supported in version 1.
- UI and presentation are intentionally separate from inventory logic.

## Version

1.0 — Initial implementation.
