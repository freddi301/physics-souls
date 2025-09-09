extends Node

@export var rigidbody: RigidBody3D
@export var target_position: Vector3 = Vector3.ZERO
@export var max_linear_speed: float = 1.0
@export var max_linear_acceleration: float = 100.0
@export var max_linear_force: float = 100.0

@onready var expected_linear_velocity = rigidbody.linear_velocity

func _physics_process(delta: float) -> void:
	
	assert(rigidbody is RigidBody3D)
	assert(target_position is Vector3)
	assert(max_linear_speed >= 0)
	assert(max_linear_acceleration >= 0.0)
	assert(max_linear_force >= 0.0)
	
	# TODO optionally implemnt formulas for objects with damping
	assert(rigidbody.linear_damp == 0.0)
	assert(rigidbody.linear_damp_mode == RigidBody3D.DAMP_MODE_REPLACE)
	
	var current_position = rigidbody.global_position
	var current_linear_velocity = rigidbody.linear_velocity
	var external_delta_linear_velocity = current_linear_velocity - expected_linear_velocity
	var linear_to_target = target_position - current_position
	var linear_direction = linear_to_target.normalized()
	var linear_distance = linear_to_target.length()
	var target_linear_speed = stopping_speed_discrete_approximate(max_linear_acceleration, linear_distance, delta)
	target_linear_speed = min(target_linear_speed, max_linear_speed)
	var target_linear_velocity = linear_direction * target_linear_speed
	var mass = rigidbody.mass
	var delta_linear_velocity = target_linear_velocity - current_linear_velocity - external_delta_linear_velocity
	var max_delta_linear_speed = max_linear_acceleration * delta
	if delta_linear_velocity.length() > max_delta_linear_speed:
		delta_linear_velocity = delta_linear_velocity.normalized() * max_delta_linear_speed
	var linear_impulse = delta_linear_velocity * mass
	var max_linear_impulse = max_linear_force * delta
	if linear_impulse.length() > max_linear_impulse:
		linear_impulse = linear_impulse.normalized() * max_linear_impulse
	expected_linear_velocity = current_linear_velocity + linear_impulse / mass
	#print("---")
	#print("current_position ", current_position)
	#print("current_linear_velocity ", current_linear_velocity)
	#print("linear_impulse ", linear_impulse)
	#print("expected_linear_velocity ", expected_linear_velocity)
	#print("external_delta_linear_velocity ", external_delta_linear_velocity)
	#print("stopping_speed_continuous ", stopping_speed_continuous(max_linear_acceleration, linear_distance))
	#print("stopping_speed_discrete_approximate ", stopping_speed_discrete_approximate(max_linear_acceleration, linear_distance, delta))
	#print("stopping_speed_discrete_iterative ", stopping_speed_discrete_iterative(max_linear_acceleration, linear_distance, delta))
	rigidbody.apply_central_impulse(linear_impulse)


static func stopping_speed_continuous(acceleration: float, distance: float) -> float:
	if acceleration <= 0.0 or distance <= 0.0:
		return 0.0
	return sqrt(2.0 * acceleration * distance)


static func stopping_speed_discrete_approximate(acceleration: float, distance: float, delta: float) -> float:
	if acceleration <= 0.0 or distance <= 0.0 or delta <= 0.0:
		return 0.0
	var acceleration_step = acceleration * delta
	var stopping_speed = (-acceleration_step + sqrt(acceleration_step * acceleration_step + 8.0 * acceleration * distance)) * 0.5
	stopping_speed = max(0.0, stopping_speed)
	return stopping_speed


static func stopping_speed_discrete_iterative(acceleration: float, distance: float, delta: float, iterations: int = 8) -> float:
	if acceleration <= 0.0 or distance <= 0.0 or delta <= 0.0:
		return 0.0
	var stopping_speed = sqrt(2.0 * acceleration * distance)
	for iteration_index in range(iterations):
		var number_of_steps = int(round(stopping_speed / (acceleration * delta)))
		if number_of_steps <= 0:
			number_of_steps = 1
		var corrected_stopping_speed = sqrt(
			2.0 * acceleration * distance / (1.0 + 1.0 / float(number_of_steps))
		)
		if is_equal_approx(corrected_stopping_speed, stopping_speed):
			stopping_speed = corrected_stopping_speed
			break
		stopping_speed = corrected_stopping_speed
	return stopping_speed
