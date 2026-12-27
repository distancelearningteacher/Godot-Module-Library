extends RefCounted
class_name RewardDistributor


var _reward_handlers: Dictionary = {}


func register_handler(
	reward_type: RewardDefinition.RewardType,
	handler: Callable
) -> bool:

	if not handler.is_valid():
		return false

	if _reward_handlers.has(reward_type):
		return false

	_reward_handlers[reward_type] = handler

	return true


func unregister_handler(
	reward_type: RewardDefinition.RewardType
) -> bool:

	if not _reward_handlers.has(reward_type):
		return false

	_reward_handlers.erase(reward_type)

	return true


func has_handler(
	reward_type: RewardDefinition.RewardType
) -> bool:

	return _reward_handlers.has(reward_type)


func distribute_reward(reward: RewardDefinition) -> bool:
	if reward == null or not reward.is_valid():
		return false

	if not _reward_handlers.has(reward.reward_type):
		return false

	var handler: Callable = _reward_handlers[reward.reward_type]

	if not handler.is_valid():
		return false

	return handler.call(
		reward.target_id,
		reward.quantity
	)


func distribute_bundle(bundle: RewardBundle) -> bool:
	if bundle == null or not bundle.is_valid():
		return false

	var all_successful := true

	for reward in bundle.rewards:
		if not distribute_reward(reward):
			all_successful = false

	return all_successful


func clear_handlers() -> void:
	_reward_handlers.clear()
