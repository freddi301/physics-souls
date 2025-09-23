extends Node3D

const Humanoid = preload("res://demo2/humanoid/Humanoid.gd")

@export var humanoid: Humanoid

func _ready() -> void:
	alternate_actions()

func _physics_process(delta: float) -> void:
	var closest_target = humanoid.get_closest_target()
	if closest_target && closest_target.global_position.distance_to(humanoid.torso_rigidbody.global_position) < 5.0:
		humanoid.current_target = closest_target
		
func alternate_actions():
	await get_tree().create_timer(humanoid.weapon_speed_scale * 6.0).timeout
	if humanoid.commands.action == "Cross":
		humanoid.commands.action = "Triangle"
	else:
		humanoid.commands.action = "Cross"
	alternate_actions()
