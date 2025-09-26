extends Node3D

const Humanoid = preload("res://demo2/humanoid/Humanoid.gd")
const MathUtils = preload("res://demo2/utils/MathUtils.gd")

@export var humanoid: Humanoid
@export var team: String:
	get: return humanoid.team
	set(value): humanoid.team = value

func _ready() -> void:
	alternate_actions()

var aggro_target: Node3D
func alternate_actions():
	aggro_target = get_aggro_target()
	humanoid.set_head_look_at_target(aggro_target)
	if aggro_target:
		if aggro_target.global_position.distance_to(humanoid.torso_rigidbody.global_position) > 2.0:
			var rand_rotation = Quaternion.from_euler(Vector3(0.0, deg_to_rad((randf() * 2.0 - 1.0) * 30), 0.0))
			humanoid.commands.movement_direction = rand_rotation * MathUtils.vector3_clamp_length(aggro_target.global_position - humanoid.torso_rigidbody.global_position, 1)
		else:
			humanoid.commands.movement_direction = -MathUtils.vector3_clamp_length(aggro_target.global_position - humanoid.torso_rigidbody.global_position, 1.0)
		humanoid.do_action("Cross", aggro_target)
	await get_tree().create_timer(humanoid.weapon_base_action_duration * (1.0 + randf())).timeout
	aggro_target = get_aggro_target()
	humanoid.set_head_look_at_target(aggro_target)
	if aggro_target:
		humanoid.commands.movement_direction = MathUtils.vector3_clamp_length(aggro_target.global_position - humanoid.torso_rigidbody.global_position, 1)
		humanoid.do_action("Triangle", aggro_target)
	await get_tree().create_timer(humanoid.weapon_base_action_duration * 1.0).timeout
	alternate_actions()

func get_aggro_target() -> Node3D:
	var closest_target = humanoid.get_closest_target()
	if (closest_target && closest_target.global_position.distance_to(humanoid.torso_rigidbody.global_position) < 5.0):
		return closest_target
	else:
		return null
