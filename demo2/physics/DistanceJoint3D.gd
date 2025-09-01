var rigidbody_a: RigidBody3D
var offset_a: Vector3 = Vector3.ZERO

var rigidbody_b: RigidBody3D
var offset_b: Vector3 = Vector3.ZERO

var target_distance: float

# Baumgarte stabilization factor (0-1), 1.0 is stiff
var positional_correction_factor: float = 1.0
# Damping factor (0 = no damping, 1 = full damping)
var damping_factor: float = 0.1
# Maximum velocity change allowed per physics step
var maximum_velocity_change: float = 10.0

var physics_delta: float = 1.0 / Engine.get_physics_ticks_per_second()

func act() -> void:
	
	assert(rigidbody_a != null)
	assert(rigidbody_b != null)
	assert(target_distance != null)

	# Compute global positions of anchor points
	var anchor_a_global: Vector3 = rigidbody_a.global_position + rigidbody_a.global_transform.basis * offset_a
	var anchor_b_global: Vector3 = rigidbody_b.global_position + rigidbody_b.global_transform.basis * offset_b

	# Vector from anchor A to anchor B
	var vector_between_anchors: Vector3 = anchor_b_global - anchor_a_global
	var current_distance: float = vector_between_anchors.length()
	if current_distance == 0.0:
		return

	# Direction from A to B
	var direction_unit_vector: Vector3 = vector_between_anchors / current_distance
	var distance_error: float = current_distance - target_distance

	# Compute velocities at anchor points
	var velocity_at_anchor_a: Vector3 = rigidbody_a.linear_velocity + rigidbody_a.angular_velocity.cross(offset_a)
	var velocity_at_anchor_b: Vector3 = rigidbody_b.linear_velocity + rigidbody_b.angular_velocity.cross(offset_b)

	var relative_velocity: Vector3 = velocity_at_anchor_b - velocity_at_anchor_a
	var velocity_along_direction: float = relative_velocity.dot(direction_unit_vector)

	# Effective mass along the constraint (approximate)
	var inverse_mass_a: float = 1.0 / rigidbody_a.mass
	var inverse_mass_b: float = 1.0 / rigidbody_b.mass
	var effective_mass: float = inverse_mass_a + inverse_mass_b
	if effective_mass == 0.0:
		return

	# Baumgarte positional correction
	var positional_bias: float = positional_correction_factor * distance_error / physics_delta

	# Impulse magnitude with damping
	var impulse_magnitude: float = -(velocity_along_direction * (1.0 - damping_factor) + positional_bias) / effective_mass

	# Clamp impulse to avoid excessive velocity changes
	var maximum_impulse: float = maximum_velocity_change / effective_mass
	impulse_magnitude = clamp(impulse_magnitude, -maximum_impulse, maximum_impulse)

	var impulse_vector: Vector3 = direction_unit_vector * impulse_magnitude

	# Apply impulses at the anchor points
	rigidbody_a.apply_impulse(-impulse_vector, offset_a)
	rigidbody_b.apply_impulse( impulse_vector, offset_b)
