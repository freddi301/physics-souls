extends Node3D

const Humanoid = preload("res://demo2/humanoid/Humanoid.gd")

@export var humanoid: Humanoid

func _physics_process(delta: float) -> void:
	var closest_target = humanoid.get_closest_target()
	if closest_target && closest_target.global_position.distance_to(humanoid.torso_rigidbody.global_position) < 4.0:
		humanoid.commands.action = "Triangle"
	else:
		humanoid.commands.action = ""
