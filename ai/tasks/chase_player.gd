extends BTAction

func _tick(_delta: float) -> Status:
	var player = blackboard.get_var("player_ref")
	
	
	var target_pos : Vector3 = player.global_transform.origin
	var current_pos : Vector3 = agent.global_transform.origin
	
#	agent.look_at(target_pos)
#	agent.rotate_y(PI)
	
	agent.run(target_pos, _delta)
	
	if Vector2(current_pos.x, current_pos.z).distance_to(Vector2(target_pos.x, target_pos.z)) <= 1:
		agent.velocity = Vector3.ZERO
		return SUCCESS
	
	return RUNNING
