extends Node3D

const AngularRotationController = preload("res://demo2/physics/AngularRotationController.gd")

var rigidbody: RigidBody3D
var controller: AngularRotationController

func _ready() -> void:
	rigidbody = RigidBody3D.new()
	rigidbody.gravity_scale = 0
	rigidbody.linear_damp = 0
	rigidbody.linear_damp_mode = RigidBody3D.DAMP_MODE_REPLACE
	add_child(rigidbody)
	controller = AngularRotationController.new()
	controller.rigidbody = rigidbody
	controller.target_rotation = Quaternion(Vector3(0,1,0), deg_to_rad(90))
	add_child(controller)

func _physics_process(delta: float) -> void:
	pass
