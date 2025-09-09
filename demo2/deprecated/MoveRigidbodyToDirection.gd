
var linear_velocity: Vector3 # of rigidbody
var mass: float # of rigidbody
var target_velocity: Vector3 # direction * max_speed
var max_acceleration: float = INF
var max_force: float = INF

var delta_time: float = 1.0 / Engine.physics_ticks_per_second

func get_impulse() -> Vector3:
	var current_velocity = linear_velocity
	var delta_velocity = target_velocity - current_velocity
	var max_delta_velocity = max_acceleration * delta_time
	if delta_velocity.length() > max_delta_velocity:
		delta_velocity = delta_velocity.normalized() * max_delta_velocity
	var impulse = delta_velocity * mass
	if impulse.length() > max_force * delta_time:
		impulse = impulse.normalized() * max_force * delta_time
	return impulse
