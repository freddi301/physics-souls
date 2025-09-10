extends Node

@export var rigidbody: RigidBody3D
@export var target_linear_velocity: Vector3 = Vector3.ZERO # direction * mas_speed
@export var max_linear_acceleration: float = 100.0
@export var max_linear_force: float = 100.0
@export var enabled: bool = true

@onready var expected_linear_velocity = rigidbody.linear_velocity

func _physics_process(delta: float) -> void:
	
	if !enabled:
		return
	
	assert(rigidbody is RigidBody3D)
	assert(target_linear_velocity is Vector3)
	assert(max_linear_acceleration >= 0.0)
	assert(max_linear_force >= 0.0)
	
	# TODO optionally implemnt formulas for objects with damping
	assert(rigidbody.linear_damp == 0.0)
	assert(rigidbody.linear_damp_mode == RigidBody3D.DAMP_MODE_REPLACE)
	
	var current_linear_velocity = rigidbody.linear_velocity
	var external_delta_linear_velocity = current_linear_velocity - expected_linear_velocity
	var delta_linear_velocity = target_linear_velocity - current_linear_velocity - external_delta_linear_velocity
	var max_delta_linear_speed = max_linear_acceleration * delta
	if delta_linear_velocity.length() > max_delta_linear_speed:
		delta_linear_velocity = delta_linear_velocity.normalized() * max_delta_linear_speed
	var mass = rigidbody.mass
	var linear_impulse = delta_linear_velocity * mass
	var max_linear_impulse = max_linear_force * delta
	if linear_impulse.length() > max_linear_impulse:
		linear_impulse = linear_impulse.normalized() * max_linear_impulse
	expected_linear_velocity = current_linear_velocity + linear_impulse / mass
	rigidbody.apply_central_impulse(linear_impulse)
