extends Node3D

var rigidbody: RigidBody3D
var step = 0

var done = false

func _ready() -> void:
	var shape = SphereShape3D.new()
	var collision_shape: CollisionShape3D = CollisionShape3D.new()
	collision_shape.shape = shape
	rigidbody = RigidBody3D.new()
	rigidbody.mass = 1.0
	rigidbody.gravity_scale = 0.0
	rigidbody.linear_damp = 0.0
	rigidbody.linear_damp_mode = RigidBody3D.DAMP_MODE_REPLACE
	rigidbody.angular_damp = 0.0
	rigidbody.angular_damp_mode = RigidBody3D.DAMP_MODE_REPLACE
	rigidbody.add_child(collision_shape)
	add_child(rigidbody)

func _physics_process(delta: float) -> void:
	var inertia = rigidbody.get_inverse_inertia_tensor().inverse()
	#print("inertia ", inertia)
	#print(rigidbody.angular_velocity)
	if step == 0:
		var velocity_change = inertia * Vector3(1.0, 0.0, 0.0)
		rigidbody.apply_torque_impulse(velocity_change)
	if step == 1:
		assert(rigidbody.angular_velocity.is_equal_approx(Vector3(1.0, 0.0, 0.0)))
		done = true
	step += 1
