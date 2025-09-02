static func get_impulse(
	rigidbody: RigidBody3D,
	target_rotation_quaternion: Quaternion,
	max_angular_speed: float,
	max_angular_acceleration: float,
	delta: float
) -> Vector3:
	var current_rotation_quaternion = rigidbody.global_transform.basis.get_rotation_quaternion()
	if target_rotation_quaternion.dot(current_rotation_quaternion) < 0.0:
		target_rotation_quaternion = -target_rotation_quaternion
	var delta_rotation_quaternion = target_rotation_quaternion * current_rotation_quaternion.inverse()
	var angular_distance = delta_rotation_quaternion.get_angle()
	var rotation_axis = delta_rotation_quaternion.get_axis()
	
	var current_angular_velocity = rigidbody.angular_velocity
	var my_damping = 0.5 + 0.5 * pow(angular_distance / PI, 2)
	var target_speed = sqrt(max_angular_acceleration * 2 * angular_distance)
	target_speed = min(target_speed, max_angular_speed)
	target_speed *= my_damping
	var target_angular_velocity = rotation_axis * target_speed
	var delta_angular_velocity = target_angular_velocity - current_angular_velocity
	var max_delta = max_angular_acceleration * delta
	if delta_angular_velocity.length() > max_delta:
		delta_angular_velocity = delta_angular_velocity.normalized() * max_delta
	var current_inertia = rigidbody.get_inverse_inertia_tensor().inverse()
	var torque_impulse = delta_angular_velocity * current_inertia
	return torque_impulse
