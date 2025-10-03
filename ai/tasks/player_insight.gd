extends BTAction

@export var fov_degrees: float = 90.0
@export var max_distance: float = 5.0
@export var player_path: NodePath



func _tick(_delta: float) -> Status:
	var player = blackboard.get_var("player_ref")
	if player == null:
		print("player is null!!!!")
		return FAILURE
	
	var enemy_pos = agent.global_transform.origin
	var player_pos = player.global_transform.origin
	
	# 1. 距离检测
	var to_player = player_pos - enemy_pos
	if to_player.length() > max_distance:
		return FAILURE
	
	# 2. 角度检测
	var forward = agent.global_transform.basis.z
	to_player = to_player.normalized()
	
	var dot = forward.dot(to_player)
	var angle = acos(dot) * 180.0 / PI
	
	if angle <= fov_degrees / 2.0:
		return SUCCESS
	else:
		return FAILURE
