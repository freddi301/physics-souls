extends RigidBody3D

const Player = preload("res://demo2/player/Player.gd")
@export var player: Player
@export var particles: GPUParticles3D
	
func on_damage(hit_position: Vector3, amount: float) -> void:
	if amount < 5:
		return
		
	particles.global_position = hit_position
	particles.amount = int(amount)
	particles.restart()
	
	player.change_health(-amount)
