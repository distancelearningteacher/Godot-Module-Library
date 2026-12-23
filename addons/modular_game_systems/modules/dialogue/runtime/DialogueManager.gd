
extends Node
class_name DialogueManager

signal dialogue_started(sequence_id: String)
signal line_changed(line: DialogueLine)
signal choices_available(choices: Array[DialogueChoice])
signal dialogue_ended(sequence_id: String)

var _current_sequence: DialogueSequence
var _current_line: DialogueLine
var _is_active: bool = false

func start_dialogue(sequence: DialogueSequence) -> bool:
	if sequence == null or not sequence.is_valid():
		return false

	# End the previous conversation if one is active.
	if _is_active:
		end_dialogue()

	_current_sequence = sequence
	_current_line = null
	_is_active = true

	dialogue_started.emit(sequence.sequence_id)

	return _show_line(sequence.starting_line_id)


func advance() -> bool:
	if not _is_active or _current_line == null:
		return false

	# Choices must be resolved before advancing.
	if not get_current_choices().is_empty():
		return false

	var next_line_id := _current_line.next_line_id

	# No next line means the conversation is finished.
	if next_line_id.is_empty():
		end_dialogue()
		return true

	return _show_line(next_line_id)

func choose(choice_id: String) -> bool:
	if not _is_active or _current_line == null:
		return false

	var available_choices := _current_sequence.get_choices_for_line(
		_current_line.line_id
	)

	for choice in available_choices:
		if choice.choice_id != choice_id:
			continue

		if not choice.is_enabled:
			return false

		if choice.destination_line_id.is_empty():
			end_dialogue()
			return true

		return _show_line(choice.destination_line_id)

	return false

func end_dialogue() -> void:
	if not _is_active:
		return

	var ended_sequence_id := _current_sequence.sequence_id

	_current_sequence = null
	_current_line = null
	_is_active = false

	dialogue_ended.emit(ended_sequence_id)

func get_current_line() -> DialogueLine:
	return _current_line

func get_current_choices() -> Array[DialogueChoice]:
	if not _is_active or _current_line == null:
		return []

	return _current_sequence.get_choices_for_line(
		_current_line.line_id
	)

func is_active() -> bool:
	return _is_active

func _show_line(line_id: String) -> bool:
	var line := _current_sequence.get_line(line_id)

	if line == null:
		end_dialogue()
		return false

	_current_line = line

	line_changed.emit(_current_line)

	var available_choices := get_current_choices()
	choices_available.emit(available_choices)

	return true
