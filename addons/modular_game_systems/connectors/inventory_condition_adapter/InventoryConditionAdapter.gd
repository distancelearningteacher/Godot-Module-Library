
extends RefCounted
class_name InventoryConditionAdapter

var inventory: Inventory


func setup(source_inventory: Inventory) -> void:
	inventory = source_inventory


func get_condition_value(value_id: String) -> Variant:
	if inventory == null:
		return null

	if value_id.strip_edges().is_empty():
		return null

	return inventory.get_item_count(value_id)
