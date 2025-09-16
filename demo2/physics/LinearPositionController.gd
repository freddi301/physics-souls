extends Node

const MathUtils = preload("res://demo2/utils/MathUtils.gd")
const Stopping = preload("res://demo2/physics/Stopping.gd")

@export var rigidbody: RigidBody3D
@export var target_position: Vector3
@export var max_linear_velocity: Vector3 = Vector3.ONE
@export var max_linear_acceleration: float = 100.0
@export var max_linear_force: float = 100.0
@export var enabled: bool = true

@export var parent_rigidbody: RigidBody3D
@export var braking: bool = true

var current_linear_velocity: Vector3:
	get:
		if parent_rigidbody:
			return rigidbody.linear_velocity - parent_rigidbody.linear_velocity
		return rigidbody.linear_velocity

@onready var expected_linear_velocity: Vector3 = current_linear_velocity

func _physics_process(delta: float) -> void:
	
	assert(rigidbody is RigidBody3D)
	assert(target_position is Vector3)
	assert(max_linear_velocity.x >= 0 && max_linear_velocity.y >= 0 && max_linear_velocity.z >= 0)
	assert(max_linear_acceleration >= 0.0)
	assert(max_linear_force >= 0.0)
	
	# TODO optionally implement formulas for objects with damping
	assert(rigidbody.linear_damp == 0.0)
	assert(rigidbody.linear_damp_mode == RigidBody3D.DAMP_MODE_REPLACE)
	
	if !enabled:
		expected_linear_velocity = current_linear_velocity
		return
	
	var current_position: Vector3 = rigidbody.global_position
	var linear_delta_space: Vector3 = target_position - current_position
	var linear_distance: float = linear_delta_space.length()
	var linear_direction: Vector3 = linear_delta_space.normalized()

	var target_linear_speed_along: float = linear_distance / delta # in one frame
	target_linear_speed_along = MathUtils.vector3_clamp_lengths(
		linear_direction * target_linear_speed_along,
		max_linear_velocity
	).length()
	var mass: float = rigidbody.mass

	if braking:
		var stopping_linear_speed_along: float = Stopping.get_speed_discrete(
			min(max_linear_acceleration, max_linear_force / mass),
			linear_distance,
			delta
		) * 0.9
		target_linear_speed_along = min(target_linear_speed_along, stopping_linear_speed_along)
	
	var target_linear_velocity: Vector3 = linear_direction * target_linear_speed_along
	var delta_linear_velocity: Vector3 = target_linear_velocity - current_linear_velocity
	delta_linear_velocity = MathUtils.vector3_clamp_length(delta_linear_velocity, max_linear_acceleration * delta)
	var external_delta_linear_velocity: Vector3 = current_linear_velocity - expected_linear_velocity
	delta_linear_velocity -= external_delta_linear_velocity * 1.1
	delta_linear_velocity = MathUtils.vector3_clamp_length(delta_linear_velocity, (max_linear_force / mass) * delta)
	
	var linear_impulse: Vector3 = delta_linear_velocity * mass
	assert(linear_impulse.length() < max_linear_force * delta + 0.001)
	expected_linear_velocity = current_linear_velocity + linear_impulse / mass
	
	rigidbody.apply_central_impulse(linear_impulse)
