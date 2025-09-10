extends Node3D

const LinearVelocityController = preload("res://demo2/physics/LinearVelocityController.gd")

var rigidbody: RigidBody3D
var controller: LinearVelocityController

func _ready() -> void:
	rigidbody = RigidBody3D.new()
	#rigidbody.gravity_scale = 0
	#rigidbody.linear_damp = 0
	#rigidbody.linear_damp_mode = RigidBody3D.DAMP_MODE_REPLACE
	add_child(rigidbody)
	controller = LinearVelocityController.new()
	controller.rigidbody = rigidbody
	add_child(controller)

func _physics_process(delta: float) -> void:
	pass
