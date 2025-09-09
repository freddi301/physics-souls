extends RigidBody3D

const Player = preload("res://demo2/player/Player.gd")

@export var player: Player

const hit_particles_scene = preload("res://demo2/player/hit_gpu_particles_3d.tscn")
func on_damage(hit_position: Vector3, amount: float) -> void:
	if amount < 5:
		return
		
	var particle_instance = hit_particles_scene.instantiate() as GPUParticles3D
	get_tree().current_scene.add_child(particle_instance)
	particle_instance.global_position = hit_position
	particle_instance.amount = amount
	
	player.change_health(-amount)
