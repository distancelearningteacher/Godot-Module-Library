extends Resource
class_name ItemDefinition

@export_group("Item Information")

@export var item_id: String = ""
@export var display_name: String = ""
@export_multiline var description: String = ""

@export_group("Visuals")

@export var icon: Texture2D

@export_group("Stacking")

@export_range(1, 9999, 1) var max_stack_size: int = 99


func is_valid() -> bool:
	return (
		not item_id.strip_edges().is_empty()
		and not display_name.strip_edges().is_empty()
		and max_stack_size >= 1
	)
