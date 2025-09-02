static func get_impulse(
	linear_velocity: Vector3, # of rigidbody
	mass: float, # of rigidbody
	target_velocity: Vector3, # direction * speed
	max_acceleration: float,
	delta_time: float
) -> Vector3:
	var current_velocity = linear_velocity
	var delta_velocity = target_velocity - current_velocity
	var max_delta_velocity = max_acceleration * delta_time
	if delta_velocity.length() > max_delta_velocity:
		delta_velocity = delta_velocity.normalized() * max_delta_velocity
	var impulse = delta_velocity * mass
	return impulse
