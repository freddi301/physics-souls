extends Node

const MathUtils = preload("res://demo2/utils/MathUtils.gd")

@export var rigidbody: RigidBody3D
@export var target_position: Vector3
@export var max_linear_speed: float = 1.0
@export var max_linear_acceleration: float = 100.0
@export var max_linear_force: float = 100.0

@export var enabled: bool = true

@onready var expected_linear_velocity: Vector3 = rigidbody.linear_velocity

const Stopping = preload("res://demo2/physics/Stopping.gd")

func _physics_process(delta: float) -> void:
	
	assert(rigidbody is RigidBody3D)
	assert(target_position is Vector3)
	assert(max_linear_speed >= 0)
	assert(max_linear_acceleration >= 0.0)
	assert(max_linear_force >= 0.0)
	
	# TODO optionally implement formulas for objects with damping
	assert(rigidbody.linear_damp == 0.0)
	assert(rigidbody.linear_damp_mode == RigidBody3D.DAMP_MODE_REPLACE)
	
	if !enabled:
		expected_linear_velocity = rigidbody.linear_velocity
		return
	
	
	var current_position = rigidbody.global_position
	var linear_delta_space = target_position - current_position
	var linear_distance = linear_delta_space.length()
	var linear_direction = linear_delta_space.normalized()
	var current_linear_velocity = rigidbody.linear_velocity

	var target_linear_speed_along = linear_distance / delta # in one frame
	target_linear_speed_along = min(target_linear_speed_along, max_linear_speed)
	var mass = rigidbody.mass
	var stopping_linear_speed_along = Stopping.get_speed_discrete(
		max(0.0, min(max_linear_acceleration, max_linear_force / mass)),
		linear_distance,
		delta
	) * 0.9
	target_linear_speed_along = min(target_linear_speed_along, stopping_linear_speed_along)
	
	var target_linear_velocity = linear_direction * target_linear_speed_along
	var delta_linear_velocity = target_linear_velocity - current_linear_velocity
	delta_linear_velocity = MathUtils.vector3_clamp_length(delta_linear_velocity, max_linear_acceleration * delta)
	var external_delta_linear_velocity = current_linear_velocity - expected_linear_velocity
	delta_linear_velocity -= external_delta_linear_velocity
	delta_linear_velocity = MathUtils.vector3_clamp_length(delta_linear_velocity, (max_linear_force / mass) * delta)
	
	var linear_impulse = delta_linear_velocity * mass
	assert(linear_impulse.length() < max_linear_force * delta + 0.001)
	expected_linear_velocity = current_linear_velocity + linear_impulse / mass 
	rigidbody.apply_central_impulse(linear_impulse)
	
