extends Resource
class_name RewardBundle


@export_group("Bundle Information")
@export var bundle_id: String = ""
@export var display_name: String = ""
@export var description: String = ""

@export_group("Rewards")
@export var rewards: Array[RewardDefinition] = []


func is_valid() -> bool:
	if bundle_id.strip_edges().is_empty():
		return false

	if rewards.is_empty():
		return false

	for reward in rewards:
		if reward == null:
			return false

		if not reward.is_valid():
			return false

	return true


func get_reward_count() -> int:
	return rewards.size()


func get_rewards_copy() -> Array[RewardDefinition]:
	return rewards.duplicate()
