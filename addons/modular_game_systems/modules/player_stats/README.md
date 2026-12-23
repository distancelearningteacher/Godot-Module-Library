# Player Stats Module

## Overview

The Player Stats module provides a reusable system for managing customizable character statistics.

It supports both traditional character attributes (Strength, Intelligence, Luck) and resource-based statistics (Health, Stamina, Mana).

The module is independent and does not require an Autoload, UI, or other gameplay modules.

## Features

- Custom stat definitions.
- Configurable starting values.
- Configurable minimum and maximum values.
- Get, set, and modify stat values.
- Automatic value clamping.
- Stat percentage calculations.
- Check whether a stat exists.
- Reset individual stats or all stats.
- Signals when statistics change.

## Folder Structure

```text
player_stats/
├── data/
│   ├── StatDefinition.gd
│   └── StatValue.gd
└── runtime/
	└── PlayerStats.gd
```

## Installation

Copy the `player_stats` folder into your project's modular game systems directory.

## Creating Stat Definitions

Create a new Resource using `StatDefinition`.

Configure the following properties:

- `stat_id`: Unique identifier used by code.
- `display_name`: Name displayed to the player.
- `description`: Explanation of the statistic.
- `starting_value`: Initial value.
- `minimum_value`: Lowest permitted value.
- `maximum_value`: Highest permitted value.

Example:

A Health stat might use:
- ID: `health`
- Starting Value: `100`
- Minimum Value: `0`
- Maximum Value: `100`

Stat definitions can be stored anywhere in the project. The module receives Resource references and does not depend on their file locations.

## Basic Usage

Create a PlayerStats instance:

```gdscript
var player_stats := PlayerStats.new()
```

Add stat definitions:

```gdscript
player_stats.add_stat(HEALTH)
player_stats.add_stat(STRENGTH)
```

Retrieve a value:

```gdscript
var health := player_stats.get_value("health")
```

Modify a value:

```gdscript
player_stats.modify_value("health", -25.0)
```

Set a value directly:

```gdscript
player_stats.set_value("strength", 20.0)
```

Check whether a stat exists:

```gdscript
if player_stats.has_stat("mana"):
    print("Mana is available.")
```

Get a stat's percentage:

```gdscript
var health_percentage := player_stats.get_percentage("health")
```

Reset all stats:

```gdscript
player_stats.reset_all()
```

## Signals

The module provides two signals:

### `stats_changed()`

Emitted when the stat collection changes or a stat value changes.

### `stat_changed(stat_id, new_value, old_value)`

Emitted when an individual stat's value changes.

Example:

```gdscript
player_stats.stat_changed.connect(_on_stat_changed)

func _on_stat_changed(stat_id: String, new_value: float, old_value: float) -> void:
    print(stat_id, " changed from ", old_value, " to ", new_value)
```

## Important Notes

- Stat IDs should be unique within a PlayerStats instance.
- Values are stored as floats.
- Values are automatically clamped to their configured limits.
- Missing stat IDs return `0.0` when retrieving values.
- The module does not provide UI, regeneration, temporary modifiers, or derived statistics in this version.

## Version

**v1.0**

Initial release of the Player Stats module.
