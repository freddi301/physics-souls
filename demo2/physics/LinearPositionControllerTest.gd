extends Node3D

const LinearPositionController = preload("res://demo2/physics/LinearPositionController.gd")

var rigidbody: RigidBody3D
var controller: LinearPositionController

func _ready() -> void:
	rigidbody = RigidBody3D.new()
	#rigidbody.gravity_scale = 0
	#rigidbody.linear_damp = 0
	#rigidbody.linear_damp_mode = RigidBody3D.DAMP_MODE_REPLACE
	add_child(rigidbody)
	controller = LinearPositionController.new()
	controller.rigidbody = rigidbody
	controller.target_position = Vector3.FORWARD
	add_child(controller)

func _physics_process(delta: float) -> void:
	pass
