# Dialogue Module

## Overview

The Dialogue module provides a reusable, data-driven conversation system for Godot.

It supports linear conversations, branching dialogue, player choices, and conversation management.

The module is independent of UI, character presentation, inventory, player stats, quests, and other gameplay systems.

## Features

- Resource-based dialogue definitions.
- Individual dialogue lines.
- Character speaker identifiers.
- Optional presentation hints (expression and position).
- Linear dialogue progression.
- Branching conversations.
- Multiple player choices per dialogue line.
- Enabled and disabled choices.
- Automatic conversation termination.
- Conversation interruption and replacement.
- Sequence validation.
- Signals for dialogue events.

## Folder Structure

```text
dialogue/
├── data/
│   ├── DialogueLine.gd
│   ├── DialogueChoice.gd
│   └── DialogueSequence.gd
├── runtime/
│   └── DialogueManager.gd
└── README.md
```

## Installation

Copy the `dialogue` folder into your project's modular game systems directory.

## Creating Dialogue

### DialogueLine

Each DialogueLine represents one individual line of dialogue.

Properties:

- `line_id`: Unique identifier for the line.
- `speaker_id`: Identifier for the speaking character.
- `text`: Dialogue text.
- `next_line_id`: Optional automatic destination.
- `expression`: Optional presentation hint.
- `position`: Optional presentation hint.

If `next_line_id` is empty, the line does not automatically continue.

### DialogueChoice

Each DialogueChoice represents a player decision.

Properties:

- `choice_id`: Unique identifier for the choice.
- `display_text`: Text presented to the player.
- `source_line_id`: Dialogue line that presents this choice.
- `destination_line_id`: Dialogue line reached when selected. An empty destination ends the conversation.
- `is_enabled`: Determines whether the choice can be selected.

### DialogueSequence

A DialogueSequence groups the dialogue lines and choices into a conversation.

Properties:

- `sequence_id`: Unique identifier.
- `display_name`: Friendly conversation name.
- `description`: Optional description.
- `starting_line_id`: First dialogue line.
- `lines`: Collection of DialogueLine Resources.
- `choices`: Collection of DialogueChoice Resources.

The sequence validates its starting line, line identifiers, automatic destinations, and choice connections.

## Basic Usage

Create a manager:

```gdscript
var dialogue_manager := DialogueManager.new()
add_child(dialogue_manager)
```

Start a conversation:

```gdscript
dialogue_manager.start_dialogue(my_sequence)
```

Retrieve the current line:

```gdscript
var current_line := dialogue_manager.get_current_line()
```

Advance linear dialogue:

```gdscript
dialogue_manager.advance()
```

Retrieve available choices:

```gdscript
var choices := dialogue_manager.get_current_choices()
```

Select a choice:

```gdscript
dialogue_manager.choose("ask_about_magic")
```

End a conversation:

```gdscript
dialogue_manager.end_dialogue()
```

Check whether dialogue is active:

```gdscript
if dialogue_manager.is_active():
    print("Conversation in progress.")
```

## Signals

### `dialogue_started(sequence_id)`

Emitted when a conversation begins.

### `line_changed(line)`

Emitted whenever a new dialogue line becomes active.

### `choices_available(choices)`

Emitted whenever the active line's available choices are updated. An empty array indicates that no choices are available.

### `dialogue_ended(sequence_id)`

Emitted when a conversation ends, including when it is replaced by another conversation.

## Dialogue Flow

- Lines without choices can advance automatically.
- Lines with choices cannot be advanced until a choice is selected.
- Disabled choices cannot be selected.
- Invalid choices are rejected.
- A choice with an empty destination ends the conversation.
- A line without choices or an automatic destination ends the conversation when advanced.
- Starting a new valid conversation ends any currently active conversation.

## Presentation Separation

The Dialogue module does not display text, character sprites, backgrounds, or animations.

The `speaker_id`, `expression`, and `position` properties provide information that separate presentation systems can interpret.

This allows the Dialogue module to work with visual novels, RPGs, interactive fiction, and other game genres.

## Important Notes

- Dialogue IDs should be unique within their respective collections.
- Dialogue sequences must have a valid starting line.
- All referenced dialogue destinations must exist.
- DialogueManager is a Node and must be added to the scene tree before use.
- The module does not include a dialogue UI or condition evaluator in this version.

## Version

**v1.0**

Initial release of the Dialogue module.
