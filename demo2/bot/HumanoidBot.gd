extends Node3D

const Humanoid = preload("res://demo2/humanoid/Humanoid.gd")

@export var humanoid: Humanoid

func _ready() -> void:
	alternate_actions()

var aggro_target: Node3D
func alternate_actions():
	await get_tree().create_timer(humanoid.weapon_base_action_duration * 2.0).timeout
	aggro_target = get_aggro_target()
	humanoid.set_head_look_at_target(aggro_target)
	if aggro_target:
		humanoid.do_action("Square", aggro_target)
	await get_tree().create_timer(humanoid.weapon_base_action_duration * 2.0).timeout
	aggro_target = get_aggro_target()
	humanoid.set_head_look_at_target(aggro_target)
	if aggro_target:
		humanoid.do_action("Triangle", aggro_target)
	alternate_actions()

func get_aggro_target() -> Node3D:
	var closest_target = humanoid.get_closest_target()
	if (closest_target && closest_target.global_position.distance_to(humanoid.torso_rigidbody.global_position) < 5.0):
		return closest_target
	else:
		return null
