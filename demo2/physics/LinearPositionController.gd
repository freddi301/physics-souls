extends Node

@export var rigidbody: RigidBody3D
@export var target_position: Vector3 = Vector3.ZERO
@export var max_linear_speed: float = 1.0
@export var max_linear_acceleration: float = 100.0
@export var max_linear_force: float = 100.0
@export var enabled: bool = true

@onready var expected_linear_velocity = rigidbody.linear_velocity

const StoppingSpeed = preload("res://demo2/physics/StoppingSpeed.gd")

func _physics_process(delta: float) -> void:
	
	if !enabled:
		return
	
	assert(rigidbody is RigidBody3D)
	assert(target_position is Vector3)
	assert(max_linear_speed >= 0)
	assert(max_linear_acceleration >= 0.0)
	assert(max_linear_force >= 0.0)
	
	# TODO optionally implement formulas for objects with damping
	assert(rigidbody.linear_damp == 0.0)
	assert(rigidbody.linear_damp_mode == RigidBody3D.DAMP_MODE_REPLACE)
	
	var current_position = rigidbody.global_position
	var current_linear_velocity = rigidbody.linear_velocity
	var external_delta_linear_velocity = current_linear_velocity - expected_linear_velocity
	external_delta_linear_velocity *= 0.0 # TODO reneable
	var linear_to_target = target_position - current_position
	var linear_direction = linear_to_target.normalized()
	var linear_distance = linear_to_target.length()
	#var target_linear_speed = StoppingSpeed.get_continuous(max_linear_acceleration, linear_distance)
	#var target_linear_speed = StoppingSpeed.get_continuous_damped(max_linear_acceleration, linear_distance)
	var target_linear_speed = StoppingSpeed.get_discrete_approximate(max_linear_acceleration, linear_distance, delta)
	#var target_linear_speed = StoppingSpeed.get_discrete_iterative(max_linear_acceleration, linear_distance, delta)
	target_linear_speed = min(target_linear_speed, max_linear_speed)
	var target_linear_velocity = linear_direction * target_linear_speed
	var damping = pow(clamp(linear_distance, 0.0, 0.5) * 2.0, 3) # TODO tune or remove this damping
	target_linear_velocity *= damping
	var mass = rigidbody.mass
	var delta_linear_velocity = target_linear_velocity - current_linear_velocity * 0.5 - external_delta_linear_velocity #TODO remove current_linear_velocity * 0.5 damping
	var max_delta_linear_speed = max_linear_acceleration * delta
	if delta_linear_velocity.length() > max_delta_linear_speed:
		delta_linear_velocity = delta_linear_velocity.normalized() * max_delta_linear_speed
	var linear_impulse = delta_linear_velocity * mass
	var max_linear_impulse = max_linear_force * delta
	if linear_impulse.length() > max_linear_impulse:
		linear_impulse = linear_impulse.normalized() * max_linear_impulse
	expected_linear_velocity = current_linear_velocity + linear_impulse / mass
	rigidbody.apply_central_impulse(linear_impulse)
	#print("---")
	#print("current_position ", current_position)
	#print("current_linear_velocity ", current_linear_velocity)
	#print("linear_impulse ", linear_impulse)
	#print("expected_linear_velocity ", expected_linear_velocity)
	#print("external_delta_linear_velocity ", external_delta_linear_velocity)
	#print("stopping_speed_continuous ", stopping_speed_continuous(max_linear_acceleration, linear_distance))
	#print("stopping_speed_discrete_approximate ", stopping_speed_discrete_approximate(max_linear_acceleration, linear_distance, delta))
	#print("stopping_speed_discrete_iterative ", stopping_speed_discrete_iterative(max_linear_acceleration, linear_distance, delta))
