extends BTAction
#this script is for parallel ONLY!!!
@export var fov_degrees: float = 140.0
@export var max_distance: float = 5.0
@export var player_path: NodePath



func _tick(_delta: float) -> Status:
	
	var player = blackboard.get_var("player_ref")
	if player == null:
		print("player is null!!!!")
		return RUNNING
	
	var enemy_pos = agent.global_transform.origin
	var player_pos = player.global_transform.origin

	# 1. 距离检测
	var to_player = player_pos - enemy_pos
	if to_player.length() > max_distance:
		print("pal debug: player too far")
		return RUNNING
	print("pal debug: Player in range")
	
	# 2. 角度检测
	var forward = agent.global_transform.basis.z
	to_player = to_player.normalized()
	
	var dot = forward.dot(to_player)
	var angle = acos(dot) * 180.0 / PI
	
	print("pal debug: checking if player in fov", angle)
	if angle <= (fov_degrees / 2.0):
		print("pal dbeug: --------- player spotted -----------")
		return FAILURE
	else:
		print("pal insight check running")
		return RUNNING
