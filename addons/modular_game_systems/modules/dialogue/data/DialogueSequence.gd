
extends Resource
class_name DialogueSequence

@export_group("Sequence Information")
@export var sequence_id: String = ""
@export var display_name: String = ""
@export_multiline var description: String = ""

@export_group("Dialogue Content")
@export var starting_line_id: String = ""
@export var lines: Array[DialogueLine] = []
@export var choices: Array[DialogueChoice] = []

func is_valid() -> bool:
	if sequence_id.strip_edges().is_empty():
		return false

	if starting_line_id.strip_edges().is_empty():
		return false

	if lines.is_empty():
		return false

	var found_starting_line := false
	var used_line_ids: Dictionary = {}

	for line in lines:
		if line == null or not line.is_valid():
			return false

		if used_line_ids.has(line.line_id):
			return false

		used_line_ids[line.line_id] = true
		
		if not line.next_line_id.is_empty():
			if not has_line(line.next_line_id):
				return false

		if line.line_id == starting_line_id:
			found_starting_line = true

	if not found_starting_line:
		return false

	for choice in choices:
		if choice == null or not choice.is_valid():
			return false

		if not has_line(choice.source_line_id):
			return false

		if not choice.destination_line_id.is_empty():
			if not has_line(choice.destination_line_id):
				return false

	return true

func get_line(line_id: String) -> DialogueLine:
	for line in lines:
		if line != null and line.line_id == line_id:
			return line

	return null

func get_choices() -> Array[DialogueChoice]:
	return choices.duplicate()

func get_choices_for_line(line_id: String) -> Array[DialogueChoice]:
	var result: Array[DialogueChoice] = []

	for choice in choices:
		if choice != null and choice.source_line_id == line_id:
			result.append(choice)

	return result

func has_line(line_id: String) -> bool:
	return get_line(line_id) != null
