
extends Resource
class_name Inventory

signal inventory_changed
signal item_added(item_id: String, quantity: int)
signal item_removed(item_id: String, quantity: int)


@export_group("Inventory Settings")
@export_range(0, 9999, 1) var slot_capacity: int = 0


var _stacks: Array[InventoryStack] = []


# Adds items and returns the quantity successfully added.
func add_item(item: ItemDefinition, quantity: int = 1) -> int:
	if item == null or not item.is_valid() or quantity <= 0:
		return 0

	var remaining := quantity

	# First, fill existing stacks.
	for stack in _stacks:
		if stack.get_item_id() != item.item_id:
			continue

		var available := item.max_stack_size - stack.quantity
		var amount_to_add := min(remaining, available)

		if amount_to_add > 0:
			stack.quantity += amount_to_add
			remaining -= amount_to_add

		if remaining <= 0:
			break

	# Create new stacks if necessary.
	while remaining > 0:
		if is_full():
			break

		var amount_to_add := min(remaining, item.max_stack_size)

		var new_stack := InventoryStack.new()
		new_stack.item = item
		new_stack.quantity = amount_to_add

		_stacks.append(new_stack)
		remaining -= amount_to_add

	var added := quantity - remaining

	if added > 0:
		item_added.emit(item.item_id, added)
		inventory_changed.emit()

	return added


# Removes items and returns the quantity successfully removed.
func remove_item(item_id: String, quantity: int = 1) -> int:
	if item_id.is_empty() or quantity <= 0:
		return 0

	var remaining := quantity

	# Work backwards so empty stacks can safely be removed.
	for i in range(_stacks.size() - 1, -1, -1):
		var stack := _stacks[i]

		if stack.get_item_id() != item_id:
			continue

		var amount_to_remove := min(remaining, stack.quantity)

		stack.quantity -= amount_to_remove
		remaining -= amount_to_remove

		if stack.quantity <= 0:
			_stacks.remove_at(i)

		if remaining <= 0:
			break

	var removed := quantity - remaining

	if removed > 0:
		item_removed.emit(item_id, removed)
		inventory_changed.emit()

	return removed


# Checks whether enough of an item exists.
func has_item(item_id: String, quantity: int = 1) -> bool:
	if quantity <= 0:
		return false

	return get_item_count(item_id) >= quantity


# Returns the total quantity of an item.
func get_item_count(item_id: String) -> int:
	var total := 0

	for stack in _stacks:
		if stack.get_item_id() == item_id:
			total += stack.quantity

	return total


# Returns a copy of the stack array.
func get_items() -> Array[InventoryStack]:
	var result: Array[InventoryStack] = []

	for stack in _stacks:
		var stack_copy := InventoryStack.new()
		stack_copy.item = stack.item
		stack_copy.quantity = stack.quantity

		result.append(stack_copy)

	return result


# Checks whether the inventory has reached its slot limit.
func is_full() -> bool:
	if slot_capacity <= 0:
		return false

	return _stacks.size() >= slot_capacity


# Removes everything from the inventory.
func clear() -> void:
	if _stacks.is_empty():
		return

	_stacks.clear()
	inventory_changed.emit()
