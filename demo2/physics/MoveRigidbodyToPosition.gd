static func get_impulse(
	current_position: Vector3, # of rigidbody
	linear_velocity: Vector3, # of rigidbody
	mass: float, # of rigidbody
	target_position: Vector3,
	max_speed: float,
	max_acceleration: float,
	delta_time: float
) -> Vector3:
	var to_target = target_position - current_position
	var direction = to_target.normalized()
	var distance = to_target.length()
	var target_speed = min(sqrt(2.0 * max_acceleration * distance), max_speed)
	var target_velocity = direction * target_speed
	var current_velocity = linear_velocity
	var delta_velocity = target_velocity - current_velocity
	var max_delta = max_acceleration * delta_time
	if delta_velocity.length() > max_delta:
		delta_velocity = delta_velocity.normalized() * max_delta
	var impulse = delta_velocity * mass
	return impulse
