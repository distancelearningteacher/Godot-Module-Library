extends Resource
class_name RewardDefinition


enum RewardType {
	ITEM,
	STAT
}


@export_group("Reward Information")
@export var reward_id: String = ""
@export var reward_type: RewardType = RewardType.ITEM

@export_group("Reward Target")
@export var target_id: String = ""

@export_group("Reward Amount")
@export var quantity: float = 1.0


func is_valid() -> bool:
	if reward_id.strip_edges().is_empty():
		return false

	if target_id.strip_edges().is_empty():
		return false

	if quantity <= 0.0:
		return false

	if reward_type == RewardType.ITEM:
		if not is_equal_approx(quantity, round(quantity)):
			return false

	return true
