extends "res://demo2/physics/MultiplayerRigidBody3D.gd"

const Humanoid = preload("res://demo2/humanoid/Humanoid.gd")
@export var humanoid: Humanoid
@export var particles: GPUParticles3D
@export var debug_hit: Node3D

# TODO make better particles, spawn a single particle on each point of contact
	
func on_damage(hit_position: Vector3, hit_rotation: Quaternion, amount: float) -> void:

	debug_hit.global_position = hit_position
	debug_hit.global_rotation = hit_rotation.get_euler()

	amount *= 1.0
	if amount < 1.0 || !humanoid.is_alive:
		return

	particles.global_position = hit_position
	particles.amount = max(1, int(amount * 2.0))
	particles.emitting = true
	particles.restart()
	
	humanoid.change_health(-amount)
