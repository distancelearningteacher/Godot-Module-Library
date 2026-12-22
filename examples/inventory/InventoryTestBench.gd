
extends Node

const MOON_LEAF: ItemDefinition = preload(
    "res://examples/inventory/resources/moon_leaf.tres"
)

var inventory: Inventory


func _ready() -> void:
	print("--- INVENTORY TEST BENCH ---")

	# Create a new inventory with two available slots.
	inventory = Inventory.new()
	inventory.slot_capacity = 2

	# Listen for inventory signals.
	inventory.inventory_changed.connect(_on_inventory_changed)
	inventory.item_added.connect(_on_item_added)
	inventory.item_removed.connect(_on_item_removed)

	# Test adding items.
	print("\nAdding 205 Moon Leaves...")
	var added := inventory.add_item(MOON_LEAF, 205)
	print("Actually added: ", added)

	# Check inventory contents.
	print("\nTotal Moon Leaves: ", inventory.get_item_count("moon_leaf"))
	print("Number of stacks: ", inventory.get_items().size())
	print("Inventory full: ", inventory.is_full())

	# Test removing items.
	print("\nRemoving 20 Moon Leaves...")
	var removed := inventory.remove_item("moon_leaf", 20)
	print("Actually removed: ", removed)

	print("Remaining Moon Leaves: ", inventory.get_item_count("moon_leaf"))

	# Test item checking.
	print("\nHas 50 Moon Leaves: ", inventory.has_item("moon_leaf", 50))
	print("Has 200 Moon Leaves: ", inventory.has_item("moon_leaf", 200))

	print("\n--- TEST COMPLETE ---")


func _on_inventory_changed() -> void:
	print("[SIGNAL] Inventory changed!")


func _on_item_added(item_id: String, quantity: int) -> void:
	print("[SIGNAL] Added ", quantity, " of ", item_id)


func _on_item_removed(item_id: String, quantity: int) -> void:
	print("[SIGNAL] Removed ", quantity, " of ", item_id)
