
extends Node

var dialogue_manager: DialogueManager
var test_sequence: DialogueSequence

func _ready() -> void:
	print("--- DIALOGUE TEST BENCH ---")

	_create_test_dialogue()
	_setup_dialogue_manager()

	print("\nStarting conversation...")
	dialogue_manager.start_dialogue(test_sequence)

	print("\nTesting linear progression...")
	dialogue_manager.advance()

	print("\nTesting branching choice...")
	dialogue_manager.choose("ask_magic")

	print("\nTesting automatic continuation...")
	dialogue_manager.advance()

	print("\nTesting conversation ending...")
	dialogue_manager.advance()

	_run_additional_tests()

	print("\n--- TEST COMPLETE ---")


func _create_test_dialogue() -> void:
	test_sequence = DialogueSequence.new()

	test_sequence.sequence_id = "master_conversation"
	test_sequence.display_name = "Conversation with the Master"
	test_sequence.description = "A test conversation demonstrating branching dialogue."
	test_sequence.starting_line_id = "greeting"

	var greeting := DialogueLine.new()
	greeting.line_id = "greeting"
	greeting.speaker_id = "master"
	greeting.text = "Welcome back, apprentice."
	greeting.next_line_id = "master_question"

	var question := DialogueLine.new()
	question.line_id = "master_question"
	question.speaker_id = "master"
	question.text = "What would you like to know?"

	var magic_answer := DialogueLine.new()
	magic_answer.line_id = "magic_answer"
	magic_answer.speaker_id = "master"
	magic_answer.text = "Magic requires patience and discipline."
	magic_answer.next_line_id = "farewell"

	var forest_answer := DialogueLine.new()
	forest_answer.line_id = "forest_answer"
	forest_answer.speaker_id = "master"
	forest_answer.text = "The forest has grown dangerous lately."
	forest_answer.next_line_id = "farewell"

	var farewell := DialogueLine.new()
	farewell.line_id = "farewell"
	farewell.speaker_id = "master"
	farewell.text = "We will speak again soon."

	test_sequence.lines = [
		greeting,
		question,
		magic_answer,
		forest_answer,
		farewell
	]

	var magic_choice := DialogueChoice.new()
	magic_choice.choice_id = "ask_magic"
	magic_choice.display_text = "Ask about magic"
	magic_choice.source_line_id = "master_question"
	magic_choice.destination_line_id = "magic_answer"

	var forest_choice := DialogueChoice.new()
	forest_choice.choice_id = "ask_forest"
	forest_choice.display_text = "Ask about the forest"
	forest_choice.source_line_id = "master_question"
	forest_choice.destination_line_id = "forest_answer"

	test_sequence.choices = [
		magic_choice,
		forest_choice
	]


func _setup_dialogue_manager() -> void:
	dialogue_manager = DialogueManager.new()

	dialogue_manager.dialogue_started.connect(_on_dialogue_started)
	dialogue_manager.line_changed.connect(_on_line_changed)
	dialogue_manager.choices_available.connect(_on_choices_available)
	dialogue_manager.dialogue_ended.connect(_on_dialogue_ended)

	add_child(dialogue_manager)


func _on_dialogue_started(sequence_id: String) -> void:
	print("[SIGNAL] Dialogue started: ", sequence_id)


func _on_line_changed(line: DialogueLine) -> void:
	print("[DIALOGUE] ", line.speaker_id, ": ", line.text)


func _on_choices_available(choices: Array[DialogueChoice]) -> void:
	if choices.is_empty():
		print("[CHOICES] No choices available.")
		return

	print("[CHOICES] Available options:")

	for choice in choices:
		print(" - ", choice.display_text)


func _on_dialogue_ended(sequence_id: String) -> void:
	print("[SIGNAL] Dialogue ended: ", sequence_id)


func _run_additional_tests() -> void:
	print("\n--- ADDITIONAL TESTS ---")

	# Test the forest branch.
	print("\nTesting forest branch...")
	dialogue_manager.start_dialogue(test_sequence)
	dialogue_manager.advance()

	print("Forest choice accepted: ",
		dialogue_manager.choose("ask_forest"))

	dialogue_manager.advance()
	dialogue_manager.advance()

	# Test disabled and invalid choices.
	print("\nTesting disabled choices...")
	test_sequence.choices[1].is_enabled = false

	dialogue_manager.start_dialogue(test_sequence)
	dialogue_manager.advance()

	print("Advance blocked by choices: ",
		not dialogue_manager.advance())

	print("Invalid choice rejected: ",
		not dialogue_manager.choose("does_not_exist"))

	print("Disabled choice rejected: ",
		not dialogue_manager.choose("ask_forest"))

	print("Enabled choice accepted: ",
		dialogue_manager.choose("ask_magic"))

	dialogue_manager.advance()
	dialogue_manager.advance()

	# Restore the choice.
	test_sequence.choices[1].is_enabled = true

	# Test invalid sequences.
	print("\nTesting invalid sequence...")
	var invalid_sequence := DialogueSequence.new()

	print("Invalid sequence rejected: ",
		not dialogue_manager.start_dialogue(invalid_sequence))

	# Test conversation interruption.
	print("\nTesting conversation interruption...")

	dialogue_manager.start_dialogue(test_sequence)

	print("First conversation active: ",
		dialogue_manager.is_active())

	dialogue_manager.start_dialogue(test_sequence)

	print("Replacement conversation active: ",
		dialogue_manager.is_active())

	dialogue_manager.end_dialogue()
