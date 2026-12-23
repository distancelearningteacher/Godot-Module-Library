
extends Resource
class_name DialogueLine

@export_group("Dialogue Information")
@export var line_id: String = ""
@export var speaker_id: String = ""
@export_multiline var text: String = ""
@export var next_line_id: String = ""

@export_group("Presentation Hints")
@export var expression: String = ""
@export var position: String = ""

func is_valid() -> bool:
	return (
		not line_id.strip_edges().is_empty()
		and not text.strip_edges().is_empty()
	)
