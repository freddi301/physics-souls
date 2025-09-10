extends RigidBody3D

const Player = preload("res://demo2/player/Player.gd")
@export var player: Player

const ParticleScene = preload("res://demo2/player/hit_gpu_particles_3d.tscn")
var particle_instance: GPUParticles3D = ParticleScene.instantiate()

func _ready() -> void:
	particle_instance.name = "DamageParticles"
	particle_instance.amount = 0
	player.add_child(particle_instance)
	
func on_damage(hit_position: Vector3, amount: float) -> void:
	if amount < 5:
		return
		
	particle_instance.global_position = hit_position
	particle_instance.amount = amount
	particle_instance.restart()
	
	player.change_health(-amount)
