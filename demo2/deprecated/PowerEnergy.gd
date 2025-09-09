extends Node

static func energy_to_impulse(
	linear_velocity: Vector3, # of rigidbody
	mass: float, # of rigidbody
	energy_vector: Vector3 # direction * joules
) -> Vector3:
	var direction = energy_vector.normalized()
	var desired_delta_ke = energy_vector.length()
	var velocity_along := linear_velocity.dot(direction)
	# Solve for the new velocity magnitude along direction to get the desired ΔKE
	# KE = 0.5 * m * v^2  →  v_new = sqrt(max(v^2 + 2*ΔKE/m, 0))
	var target_velocity = sqrt(velocity_along * velocity_along + 2.0 * desired_delta_ke / mass)
	# Pick the sign that moves along the desired direction
	if velocity_along < 0.0 and target_velocity > 0.0:
		target_velocity = -target_velocity
	var delta_velocity = target_velocity - velocity_along
	var impulse = delta_velocity * mass * direction
	return impulse

static func limit_impulse_energy(
	linear_velocity: Vector3, # of rigidbody
	mass: float, # of rigidbody
	impulse: Vector3, # direction * newton / delta
	max_energy: float
) -> Vector3:
	var direction = impulse.normalized()
	var max_impulse_magnitude = energy_to_impulse(
		linear_velocity,
		mass,
		impulse.normalized() * max_energy
	).length()
	if impulse.length() > max_impulse_magnitude:
		impulse = direction * max_impulse_magnitude
	return impulse
