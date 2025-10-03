extends BTAction

@export var attack_range : float = 1

func _tick(_delta: float) -> Status:
	
	var player = blackboard.get_var("player_ref")
	var agent_pos : Vector3 = agent.global_transform.origin
	var player_pos : Vector3 = player.global_transform.origin
	
	var distance = (player_pos - agent_pos)
	if distance.length() <= attack_range:
		return SUCCESS
	else:
		return FAILURE
	
