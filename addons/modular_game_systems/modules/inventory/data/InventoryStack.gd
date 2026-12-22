
extends Resource
class_name InventoryStack

@export var item: ItemDefinition
@export_range(0, 9999, 1) var quantity: int = 0


func is_valid() -> bool:
	if item == null:
		return false

	if not item.is_valid():
		return false

	if quantity <= 0:
		return false

	if quantity > item.max_stack_size:
		return false

	return true


func get_item_id() -> String:
	if item == null:
		return ""

	return item.item_id


func can_add(amount: int) -> bool:
	if item == null or amount <= 0:
		return false

	return quantity + amount <= item.max_stack_size
