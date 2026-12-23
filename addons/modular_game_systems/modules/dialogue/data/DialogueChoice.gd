
extends Resource
class_name DialogueChoice

@export_group("Choice Information")
@export var choice_id: String = ""
@export var display_text: String = ""
@export var source_line_id: String = ""

@export_group("Destination")
@export var destination_line_id: String = ""

@export_group("Availability")
@export var is_enabled: bool = true

func is_valid() -> bool:
	return (
		not choice_id.strip_edges().is_empty()
		and not display_text.strip_edges().is_empty()
	)
