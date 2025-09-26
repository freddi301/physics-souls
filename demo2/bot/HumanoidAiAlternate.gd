extends "res://demo2/bot/HumanoidBot.gd"

const MathUtils = preload("res://demo2/utils/MathUtils.gd")

func _ready() -> void:
	alternate_actions()

var aggro_target: Node3D

func alternate_actions():
	choose_aggro_target()
	if aggro_target:
		humanoid.commands.movement_direction = -MathUtils.vector3_clamp_length(aggro_target.global_position - humanoid.torso_rigidbody.global_position, 1.0)
		humanoid.do_action("Cross", aggro_target)
	await get_tree().create_timer(humanoid.weapon_base_action_duration * 1.0).timeout
	
	choose_aggro_target()
	if aggro_target:
		humanoid.commands.movement_direction =  MathUtils.vector3_clamp_length(aggro_target.global_position - humanoid.torso_rigidbody.global_position, 1)
		humanoid.do_action("Triangle", aggro_target)
	await get_tree().create_timer(humanoid.weapon_base_action_duration * 1.0).timeout
	
	alternate_actions()

func choose_aggro_target():
	var closest_target = humanoid.get_closest_target()
	if (closest_target && closest_target.global_position.distance_to(humanoid.torso_rigidbody.global_position) < 5.0):
		aggro_target = closest_target
		humanoid.set_head_look_at_target(aggro_target)
