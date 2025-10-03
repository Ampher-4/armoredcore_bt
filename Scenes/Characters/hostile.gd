extends CharacterBody3D

const SPEED : float = 2
const RUN_SPEED : float = 4

@onready var bt_player : BTPlayer= $BTPlayer
@onready var player_ref : CharacterBody3D = get_node("/root/Prototype/Player")

func _ready() -> void:
	print("hostile default facing:", global_transform.basis.z)
	if player_ref == null:
		print("hostile init fail")
	else:
		print(player_ref)
	bt_player.blackboard.set_var("player_ref", player_ref)

func move(target_pos: Vector3, _delta: float):
	var direction = Vector3(
		target_pos.x - global_transform.origin.x,
		0,
		target_pos.z - global_transform.origin.z
		
	).normalized()
	
	velocity.x = direction.x * SPEED
	velocity.z = SPEED * direction.z
#	print("current pos", global_transform.origin)
#	print("current direction: ", direction)
#	print("target pos", target_pos)
#	target_pos = Vector3(-target_pos.x,target_pos.y,-target_pos.z)
	look_at(target_pos)
	rotate_y(PI)
	print(global_transform.basis.z)
	
func run(target_pos: Vector3, _delta: float):
	var direction = Vector3(
		target_pos.x - global_transform.origin.x,
		0,
		target_pos.z - global_transform.origin.z
		
	).normalized()
	
	velocity.x = direction.x * RUN_SPEED
	velocity.z = RUN_SPEED * direction.z

	look_at(target_pos)
	rotate_y(PI)
	print(global_transform.basis.z)
	
func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta

	move_and_slide()




	
