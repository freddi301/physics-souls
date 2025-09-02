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
	var target_acceleration_velocity = direction * max_speed
	var distance_to_decelerate = pow(max_speed, 2) / (max_acceleration * 2)
	var target_deceleration_speed = min(sqrt(max_acceleration * 2 * distance), max_speed)
	var target_deceleration_velocity = direction * target_deceleration_speed
	var target_velocity = target_deceleration_velocity if distance <= distance_to_decelerate else target_acceleration_velocity
	var current_velocity = linear_velocity
	var delta_velocity = target_velocity - current_velocity
	var max_delta_velocity = max_acceleration * delta_time
	if delta_velocity.length() > max_delta_velocity:
		delta_velocity = delta_velocity.normalized() * max_delta_velocity
	var impulse = delta_velocity * mass
	return impulse
