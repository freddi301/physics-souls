extends Node

@export var rigidbody_a: RigidBody3D
@export var rigidbody_b: RigidBody3D

@export var min_distance: float = 0
@export var max_distance: float = INF

# Baumgarte stabilization factor (0 = elastic, 1 stiff)
@export_range(0, 1) var positional_correction_factor: float = 1.0
# Damping factor (0 = no damping, 1 = full damping)
@export_range(0, 1) var damping_factor: float = 0.1

#@export var max_speed = INF TODO
@export var max_acceleration = INF
@export var max_force = INF
#@export var max_power = INF TODO

func _physics_process(delta: float) -> void:
	
	assert(rigidbody_a != null)
	assert(rigidbody_b != null)
	assert(min_distance >= 0)
	assert(max_distance >= 0)
	assert(min_distance <= max_distance)
	assert(positional_correction_factor >= 0 && positional_correction_factor <= 1)
	assert(damping_factor >= 0 && damping_factor <= 1)
	assert(max_acceleration >= 0)
	assert(max_force >= 0)

	var position_delta: Vector3 = rigidbody_b.global_position - rigidbody_a.global_position
	var direction: Vector3 = position_delta.normalized()
	var current_distance: float = position_delta.length()
	
	if current_distance == 0.0:
		return
	
	var target_distance = null
	if current_distance < min_distance:
		target_distance = min_distance
	if current_distance > max_distance:
		target_distance = max_distance
	if target_distance == null:
		return
		
	var distance_error: float = current_distance - target_distance

	var relative_velocity: Vector3 = rigidbody_b.linear_velocity  - rigidbody_a.linear_velocity
	var velocity_along_direction: float = relative_velocity.dot(direction)

	var inverse_mass_a: float = 1.0 / rigidbody_a.mass
	var inverse_mass_b: float = 1.0 / rigidbody_b.mass
	var effective_mass: float = inverse_mass_a + inverse_mass_b
	
	if effective_mass == 0.0:
		return

	# Baumgarte positional correction
	var positional_bias: float = positional_correction_factor * distance_error / delta
	
	var velocity_change = -(velocity_along_direction * (1.0 - damping_factor) + positional_bias)
	velocity_change = clamp(velocity_change, -max_acceleration * delta, max_acceleration * delta)

	var impulse_magnitude: float = velocity_change / effective_mass
	impulse_magnitude = clamp(impulse_magnitude, -max_force * delta, max_force * delta)

	var impulse_vector: Vector3 = direction * impulse_magnitude

	rigidbody_a.apply_impulse(-impulse_vector)
	rigidbody_b.apply_impulse( impulse_vector)
	
static func get_global_point_velocity(rigidbody: RigidBody3D, point: Vector3)->Vector3:
	return rigidbody.linear_velocity + rigidbody.angular_velocity.cross(point - rigidbody.global_transform.origin)
