extends Node

@export var rigidbody: RigidBody3D
@export var target_rotation: Quaternion
@export var max_angular_speed: float = deg_to_rad(180)
@export var max_angular_acceleration: float = deg_to_rad(180) * 100
@export var max_angular_force: float = deg_to_rad(180) * 100
@export var enabled: bool = true

@onready var expected_angular_velocity = rigidbody.angular_velocity

const StoppingSpeed = preload("res://demo2/physics/StoppingSpeed.gd")

func _physics_process(delta: float) -> void:
	
	if !enabled:
		return
	
	assert(rigidbody is RigidBody3D)
	assert(target_rotation is Quaternion)
	assert(max_angular_speed >= 0.0)
	assert(max_angular_acceleration >= 0.0)
	assert(max_angular_force >= 0.0)
	
	# TODO optionally implemnt formulas for objects with damping
	assert(rigidbody.linear_damp == 0.0)
	assert(rigidbody.linear_damp_mode == RigidBody3D.DAMP_MODE_REPLACE)
	
	var current_rotation: Quaternion = rigidbody.global_basis.get_rotation_quaternion()
	var current_angular_velocity: Vector3 = rigidbody.angular_velocity
	var current_inertia: Basis = rigidbody.get_inverse_inertia_tensor().inverse()
	var external_delta_angular_velocity = current_angular_velocity - expected_angular_velocity
	external_delta_angular_velocity *= 0.0 # TODO reenable
	if target_rotation.dot(current_rotation) < 0.0:
		target_rotation = -target_rotation
	var delta_rotation = target_rotation * current_rotation.inverse()
	var angular_distance = delta_rotation.get_angle()
	var rotation_axis = delta_rotation.get_axis()
	#var target_angular_speed = StoppingSpeed.get_continuous(max_angular_acceleration, angular_distance)
	#var target_angular_speed = StoppingSpeed.get_continuous_damped(max_angular_acceleration, angular_distance)
	var target_angular_speed = StoppingSpeed.get_discrete_approximate(max_angular_acceleration, angular_distance, delta)
	#var target_angular_speed = StoppingSpeed.get_discrete_iterative(max_angular_acceleration, angular_distance, delta)
	target_angular_speed = min(target_angular_speed, max_angular_speed)
	var target_angular_velocity = rotation_axis * target_angular_speed
	var damping = pow(clamp(angular_distance, 0.0, 0.2) * 5.0, 2) # TODO tune or remove this damping
	target_angular_velocity *= damping
	var delta_angular_velocity = target_angular_velocity - current_angular_velocity * 0.5 - external_delta_angular_velocity # TODO remove this damping current_angular_velocity * 0.5
	var max_angular_delta = max_angular_acceleration * delta
	if delta_angular_velocity.length() > max_angular_delta:
		delta_angular_velocity = delta_angular_velocity.normalized() * max_angular_delta
	var torque_impulse = delta_angular_velocity * current_inertia
	var max_angular_impulse = max_angular_force * delta
	if torque_impulse.length() > max_angular_impulse:
		torque_impulse = torque_impulse.normalized() * max_angular_impulse
	expected_angular_velocity = current_angular_velocity + torque_impulse * current_inertia.inverse()
	rigidbody.apply_torque_impulse(torque_impulse)
	#print("current_rotation ", current_rotation.get_euler() * (180.0 / PI))
