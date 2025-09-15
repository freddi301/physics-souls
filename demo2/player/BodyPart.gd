extends "res://demo2/physics/MultiplayerRigidBody3D.gd"

const Player = preload("res://demo2/player/Player.gd")
@export var player: Player
@export var particles: GPUParticles3D

# TODO make better particles, spawn a single particle on each point of contact
	
func on_damage(hit_position: Vector3, amount: float) -> void:

	amount *= 1.0
	if amount < 1.0 || !player.is_alive:
		return

		
	particles.global_position = hit_position
	particles.amount = max(1, int(amount))
	particles.emitting = true
	particles.restart()
	
	player.change_health(-amount)
