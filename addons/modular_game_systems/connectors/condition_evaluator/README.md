# Condition Evaluator

## Overview

The Condition Evaluator is a generic connector that evaluates requirements using values provided by registered data sources.

It allows different modules to expose information to a shared condition system without requiring those modules to know about each other.

For example:
- Inventory can provide item counts.
- Player Stats can provide stat values.
- A quest system could provide quest completion states.
- A world-state system could provide environmental values.

The Condition Evaluator does not depend directly on any of these modules. Instead, adapters expose their data through a common interface.

## Core Components

### ConditionDefinition

Defines one condition to evaluate.

A condition includes:

- `source_id`: The registered data source to query.
- `value_id`: The specific value to retrieve.
- `comparison_operator`: The comparison to perform.
- `expected_value`: The value to compare against.

Supported comparison operators:

- `EQUAL`
- `NOT_EQUAL`
- `GREATER_THAN`
- `GREATER_THAN_OR_EQUAL`
- `LESS_THAN`
- `LESS_THAN_OR_EQUAL`

Numerical comparisons require both the actual value and expected value to be integers or floats.

Equality and inequality comparisons can compare other Variant types.

A condition is invalid if its source ID or value ID is empty, or its expected value is null.

### ConditionGroup

Combines multiple conditions and nested groups.

Supported logic modes:

- **AND**: Every condition and nested group must pass.
- **OR**: At least one condition or nested group must pass.

Groups can contain other groups, allowing more complex requirement structures.

For example:

```text
AND
├── Inventory: moon_leaf >= 3
├── Player Stats: health >= 75
└── OR
	├── Player Stats: strength >= 10
	└── Player Stats: intelligence >= 15
```

This group passes only when the inventory and health requirements pass, and at least one of the two stat requirements passes.

Groups must contain at least one condition or nested group.

The evaluator supports a maximum nesting depth of 32. Circular references and invalid nested groups are rejected.

An invalid nested group makes its containing group invalid, even when another OR branch might otherwise pass.

### ConditionSourceRegistry

Stores data sources that the evaluator can query.

Each registered source must provide a method with this signature:

`get_condition_value(value_id: String) -> Variant`

Sources are registered using a unique source ID.

Main methods:

- `register_source(source_id, source)`
- `unregister_source(source_id)`
- `has_source(source_id)`
- `get_source(source_id)`
- `get_value(source_id, value_id)`
- `clear()`

Registration fails if the source ID is empty, the source is null, or the source does not implement `get_condition_value()`.

Registering another source with an existing ID replaces the previously registered source.

### ConditionEvaluator

Evaluates individual conditions and condition groups using registered sources.

Main methods:

- `evaluate(condition, registry)`
- `evaluate_group(group, registry)`

Both methods return a boolean result.

Evaluation returns `false` when:
- The condition or group is invalid.
- The registry is null.
- A required source is not registered.
- A source cannot provide the requested value and returns null.
- A numerical comparison receives incompatible value types.
- The comparison itself does not pass.

## How Adapters Work

Adapters connect existing modules to the Condition Evaluator.

An adapter:

1. Receives a reference to an existing module or resource.
2. Reads values using that module's public API.
3. Exposes those values through `get_condition_value()`.

For example:

- `InventoryConditionAdapter` exposes inventory item counts.
- `PlayerStatsConditionAdapter` exposes player stat values.

The adapters do not modify the original modules.

This keeps the architecture modular: the Inventory module does not need to know the Condition Evaluator exists, and neither does Player Stats.

Additional adapters can be created for future modules without changing the evaluator itself.

## Example Usage

The following example demonstrates how to connect Inventory and Player Stats to the same registry and evaluate an inventory condition.

```gdscript
var registry := ConditionSourceRegistry.new()

# Connect Inventory.
var inventory_adapter := InventoryConditionAdapter.new()
inventory_adapter.setup(inventory)

# Connect Player Stats.
var stats_adapter := PlayerStatsConditionAdapter.new()
stats_adapter.setup(player_stats)

# Register both data sources.
registry.register_source("inventory", inventory_adapter)
registry.register_source("stats", stats_adapter)

# Create a condition.
var condition := ConditionDefinition.new()
condition.source_id = "inventory"
condition.value_id = "moon_leaf"
condition.comparison_operator = ConditionDefinition.ComparisonOperator.GREATER_THAN_OR_EQUAL
condition.expected_value = 3

# Evaluate the condition.
var evaluator := ConditionEvaluator.new()
var result := evaluator.evaluate(condition, registry)

print("Has at least 3 Moon Leaves: ", result)
```

## Design Principles

- The evaluator does not depend on specific gameplay modules.
- Data sources are connected through adapters.
- Modules retain ownership of their own data and public APIs.
- Conditions and groups are Resources, making them suitable for reusable data-driven definitions.
- The evaluator can be used without requiring a specific UI or Autoload.
- New modules can be connected through additional adapters without modifying existing modules.

## Current Limitations

- Missing sources or values cause evaluation to fail.
- Numerical comparisons only support integer and float values.
- Equality and inequality comparisons may compare other Variant types.
- Invalid conditions and groups are rejected.
- Nested groups have a maximum supported depth of 32.
- Circular group references are rejected.
- An invalid nested group makes its containing group invalid, even when another OR branch might otherwise pass.
- The registry stores one source per ID. Registering a duplicate ID replaces the previous source.

## Related Components

Adapters:

- `InventoryConditionAdapter`
- `PlayerStatsConditionAdapter`

Related modules:

- Inventory
- Player Stats

See the example integration tests in `examples/condition_evaluator/` for working demonstrations of individual conditions, nested groups, and multiple module integrations.
