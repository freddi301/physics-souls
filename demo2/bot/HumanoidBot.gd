extends Node3D

const Humanoid = preload("res://demo2/humanoid/Humanoid.gd")

@export var humanoid: Humanoid

func _ready() -> void:
	alternate_actions()

func _physics_process(delta: float) -> void:
	pass

var closest_target: Node3D
func alternate_actions():
	await get_tree().create_timer(humanoid.base_action_duration * 2.0).timeout
	closest_target = humanoid.get_closest_target()
	if closest_target && closest_target.global_position.distance_to(humanoid.torso_rigidbody.global_position) < 5.0:
		humanoid.do_action("Cross", closest_target)
	await get_tree().create_timer(humanoid.base_action_duration * 2.0).timeout
	closest_target = humanoid.get_closest_target()
	if closest_target && closest_target.global_position.distance_to(humanoid.torso_rigidbody.global_position) < 5.0:
		humanoid.do_action("Triangle", closest_target)
	alternate_actions()
