
extends RefCounted
class_name InventoryRewardAdapter

var inventory: Inventory

var _item_definitions: Dictionary = {}


# Connects the adapter to an Inventory instance.
func setup(source_inventory: Inventory) -> void:
	inventory = source_inventory


# Registers an ItemDefinition so rewards can find it by item ID.
func register_item_definition(item: ItemDefinition) -> bool:
	if item == null or not item.is_valid():
		return false

	if _item_definitions.has(item.item_id):
		return false

	_item_definitions[item.item_id] = item
	return true


# Removes a registered item definition.
func unregister_item_definition(item_id: String) -> bool:
	if not _item_definitions.has(item_id):
		return false

	_item_definitions.erase(item_id)
	return true


# Checks whether an item definition is registered.
func has_item_definition(item_id: String) -> bool:
	return _item_definitions.has(item_id)


# Receives a reward and attempts to add it to the Inventory.
# Returns true only if the entire reward was successfully added.
func grant_reward(target_id: String, quantity: float) -> bool:
	if inventory == null:
		return false

	if target_id.strip_edges().is_empty():
		return false

	if quantity <= 0.0:
		return false

	# Inventory items must have whole-number quantities.
	if not is_equal_approx(quantity, round(quantity)):
		return false

	if not _item_definitions.has(target_id):
		return false

	var item: ItemDefinition = _item_definitions[target_id]
	var requested_quantity := int(quantity)

	var added_quantity := inventory.add_item(
		item,
		requested_quantity
	)

	return added_quantity == requested_quantity
