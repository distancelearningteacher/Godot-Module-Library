# Reward Distributor

## Overview

The Reward Distributor is a generic connector that allows rewards to be delivered to different game systems without creating direct dependencies between those systems.

It supports distributing individual rewards and reward bundles through registered handler functions.

The Reward Distributor does not directly interact with Inventory, Player Stats, or any other module. Instead, adapters translate generic rewards into calls to the appropriate module APIs.

### Design Goals

- Keep the Reward Distributor independent of individual modules.
- Support multiple reward types through a handler registration system.
- Allow multiple rewards to be grouped into reusable bundles.
- Keep module-specific logic inside separate adapters.
- Allow games to use only the adapters they need.

## Folder Structure

```text
connectors/
└── reward_distributor/
	├── data/
	│   ├── RewardDefinition.gd
	│   └── RewardBundle.gd
	└── runtime/
		└── RewardDistributor.gd

connectors/
├── inventory_reward_adapter/
│   └── InventoryRewardAdapter.gd
└── player_stats_reward_adapter/
	└── PlayerStatsRewardAdapter.gd
```

Example test benches are located in:

```text
examples/reward_distributor/
```

## Core Components

### RewardDefinition

A Resource describing one reward.

#### Properties

| Property | Type | Description |
|---|---|---|
| reward_id | String | Unique identifier for the reward definition |
| reward_type | RewardType | Type of reward to distribute |
| target_id | String | Identifier of the item or stat receiving the reward |
| quantity | float | Amount to grant |

#### Reward Types

Currently supported:

- `ITEM` — Grants an item.
- `STAT` — Modifies a player stat.

Item rewards must use whole-number quantities. Stat rewards may use fractional quantities.

#### Methods

`is_valid() -> bool`

Checks that the reward has a nonempty reward ID and target ID, a positive quantity, and a valid quantity format for item rewards.

### RewardBundle

A Resource containing multiple RewardDefinition resources.

#### Properties

| Property | Type | Description |
|---|---|---|
| bundle_id | String | Bundle identifier |
| display_name | String | Display name |
| description | String | Description |
| rewards | Array[RewardDefinition] | Rewards contained in the bundle |

#### Methods

- `is_valid() -> bool` — Validates the bundle and its rewards.
- `get_reward_count() -> int` — Returns the number of rewards.
- `get_rewards_copy() -> Array[RewardDefinition]` — Returns a duplicated array of reward references.

Note: The returned array is duplicated, but the individual RewardDefinition Resources are still shared references.

### RewardDistributor

The runtime system responsible for distributing rewards.

It stores registered handlers by reward type and calls the appropriate handler when a reward is distributed.

#### Methods

| Method | Description |
|---|---|
| `register_handler(reward_type, handler) -> bool` | Registers a handler for a reward type |
| `unregister_handler(reward_type) -> bool` | Removes a handler |
| `has_handler(reward_type) -> bool` | Checks whether a handler exists |
| `distribute_reward(reward) -> bool` | Distributes one reward |
| `distribute_bundle(bundle) -> bool` | Attempts to distribute every reward in a bundle |
| `clear_handlers() -> void` | Removes all registered handlers |

#### Handler Requirements

A handler must be a valid Callable accepting two arguments:

```gdscript
func grant_reward(target_id: String, quantity: float) -> bool:
```

The handler receives the reward's target ID and quantity.

It returns `true` when the reward succeeds and `false` when it fails.

Only one handler can be registered for each reward type. Duplicate registrations are rejected.

## Adapters

Adapters connect the generic Reward Distributor to individual modules.

The Reward Distributor does not need to know which module an adapter communicates with.

### InventoryRewardAdapter

Connects ITEM rewards to the Inventory module.

#### Responsibilities

- Stores a reference to an Inventory instance.
- Registers ItemDefinition Resources by item ID.
- Looks up item definitions when rewards arrive.
- Calls Inventory.add_item() to grant items.
- Reports whether the entire requested quantity was added.

#### Methods

| Method | Description |
|---|---|
| `setup(source_inventory) -> void` | Connects an Inventory instance |
| `register_item_definition(item) -> bool` | Registers an ItemDefinition |
| `unregister_item_definition(item_id) -> bool` | Removes an item definition |
| `has_item_definition(item_id) -> bool` | Checks for a registered definition |
| `grant_reward(target_id, quantity) -> bool` | Attempts to grant an item reward |

ItemDefinition Resources can be stored anywhere in the consuming game project. The adapter does not assume a particular resource directory.

### PlayerStatsRewardAdapter

Connects STAT rewards to the Player Stats module.

#### Responsibilities

- Stores a reference to a PlayerStats instance.
- Checks that the requested stat exists.
- Uses PlayerStats.modify_value() to apply the reward.
- Supports fractional stat increases.

#### Methods

| Method | Description |
|---|---|
| `setup(source_player_stats) -> void` | Connects a PlayerStats instance |
| `grant_reward(target_id, quantity) -> bool` | Attempts to modify a stat |

The adapter rejects missing stat IDs, empty IDs, and non-positive quantities.

## Setup and Usage

### 1. Create the systems

```gdscript
var inventory := Inventory.new()
var player_stats := PlayerStats.new()

var reward_distributor := RewardDistributor.new()

var inventory_adapter := InventoryRewardAdapter.new()
inventory_adapter.setup(inventory)

var stats_adapter := PlayerStatsRewardAdapter.new()
stats_adapter.setup(player_stats)
```

The Inventory and Player Stats instances must already contain their required definitions and data.

### 2. Register item definitions

```gdscript
var moon_leaf := ItemDefinition.new()
moon_leaf.item_id = "moon_leaf"
moon_leaf.display_name = "Moon Leaf"
moon_leaf.max_stack_size = 99

inventory_adapter.register_item_definition(moon_leaf)
```

Register each item definition that the adapter should be able to reward.

### 3. Register reward handlers

```gdscript
reward_distributor.register_handler(
    RewardDefinition.RewardType.ITEM,
    inventory_adapter.grant_reward
)

reward_distributor.register_handler(
    RewardDefinition.RewardType.STAT,
    stats_adapter.grant_reward
)
```

The distributor can now deliver both item and stat rewards.

### 4. Distribute an individual reward

```gdscript
var reward := RewardDefinition.new()

reward.reward_id = "moon_leaf_reward"
reward.reward_type = RewardDefinition.RewardType.ITEM
reward.target_id = "moon_leaf"
reward.quantity = 5

var success := reward_distributor.distribute_reward(reward)
```

### 5. Distribute a reward bundle

```gdscript
var item_reward := RewardDefinition.new()
item_reward.reward_id = "leaf_reward"
item_reward.reward_type = RewardDefinition.RewardType.ITEM
item_reward.target_id = "moon_leaf"
item_reward.quantity = 5

var stat_reward := RewardDefinition.new()
stat_reward.reward_id = "strength_reward"
stat_reward.reward_type = RewardDefinition.RewardType.STAT
stat_reward.target_id = "strength"
stat_reward.quantity = 10

var bundle := RewardBundle.new()
bundle.bundle_id = "training_reward"
bundle.display_name = "Training Reward"

bundle.rewards.append(item_reward)
bundle.rewards.append(stat_reward)

var success := reward_distributor.distribute_bundle(bundle)
```

The distributor attempts every reward in the bundle.

## Failure Behavior

The Reward Distributor uses best-effort distribution rather than transactional distribution.

### Individual Rewards

An individual reward returns `false` if:

- The reward is null or invalid.
- No handler is registered for its reward type.
- The handler is invalid.
- The handler reports failure.

### Reward Bundles

`distribute_bundle()` attempts every reward, even when an earlier reward fails.

It returns `true` only if every reward succeeds.

It returns `false` if one or more rewards fail.

**Important:** Successful rewards are not rolled back when another reward fails.

For example, if a bundle contains an item reward and a stat reward, but the stat reward fails, the item reward may still be granted.

### Partial Inventory Rewards

Inventory.add_item() can add part of a requested quantity when inventory capacity is limited.

InventoryRewardAdapter returns `true` only when the entire requested quantity is added.

If only part of the quantity fits:

- The items that fit remain in Inventory.
- The adapter returns `false`.
- The Reward Distributor reports the reward as unsuccessful.

There is currently no rollback mechanism.

## Testing

The example test benches cover:

### Reward Distributor Core

- Handler registration and removal.
- Duplicate handler rejection.
- Individual item and stat rewards.
- Reward bundle distribution.
- Missing handler behavior.
- Invalid rewards.
- Partial bundle failure behavior.

### Inventory Reward Adapter

- Inventory connection.
- Item definition registration.
- Duplicate registration rejection.
- Successful item rewards.
- Missing item definitions.
- Limited inventory capacity.
- Empty IDs and invalid quantities.
- Fractional item quantity rejection.

### Player Stats Reward Adapter

- Player Stats connection.
- Successful stat increases.
- Fractional stat rewards.
- Missing stat rejection.
- Empty IDs and invalid quantities.

### Integration Testing

- Reward Distributor connected to Inventory.
- Individual item rewards.
- Item reward bundles.
- Reward Distributor connected to Player Stats.
- Mixed item and stat reward bundles.
- Missing item and stat targets.
- Verification that failed rewards do not incorrectly modify unrelated values.

All current test benches and integration tests have passed.

## Design Principles

The Reward Distributor follows the library's modular architecture:

- **Independence:** The distributor does not reference Inventory or Player Stats.
- **Connectors:** Adapters handle communication with individual modules.
- **Extensibility:** Additional reward types can be supported through new handlers and adapters.
- **Reusability:** Reward definitions and bundles can be reused across different game systems.
- **Separation of responsibilities:** The distributor decides where to route a reward; the adapter handles how the receiving module processes it.

## Current Limitations

- Only ITEM and STAT reward types are currently implemented.
- Only one handler can be registered per reward type.
- Bundles are not transactional.
- Failed bundle rewards do not undo successful rewards.
- Partial Inventory rewards are not rolled back.
- There is no built-in reward history or logging system.
- Reward IDs are identifiers for authored reward definitions; the distributor does not currently enforce uniqueness or maintain a reward registry.

## Possible Future Extensions

- Additional reward types, such as experience, currency, skills, or abilities.
- Transactional reward bundles with rollback support.
- Reward history and event notifications.
- Conditional rewards.
- Weighted or randomized reward bundles.
- Reward preview and validation utilities.

## Related Components

- Inventory
- Player Stats
- Condition Evaluator
- Inventory Reward Adapter
- Player Stats Reward Adapter
