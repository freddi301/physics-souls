
var current_position: Vector3 # of rigidbody
var linear_velocity: Vector3 # of rigidbody
var mass: float # of rigidbody
var gravity: Vector3 = Vector3.ZERO
var target_position: Vector3
var max_speed: float = INF
var max_acceleration: float = INF
var max_force: float = INF

var delta_time: float = 1.0 / Engine.physics_ticks_per_second

func get_impulse() -> Vector3:
	var to_target = target_position - current_position
	var direction = to_target.normalized()
	var distance = to_target.length()
	var my_damping = clamp(pow(distance * 15, 3), 0, 1)
	assert(my_damping >= 0 && my_damping <= 1)
	var target_speed = sqrt(2.0 * max_acceleration * distance)
	target_speed = min(target_speed, max_speed)
	target_speed *= my_damping
	var target_velocity = direction * target_speed
	var current_velocity = linear_velocity
	var delta_velocity = target_velocity - current_velocity
	var max_delta = max_acceleration * delta_time
	if delta_velocity.length() > max_delta:
		delta_velocity = delta_velocity.normalized() * max_delta
	var impulse = delta_velocity * mass
	if impulse.length() > max_force:
		impulse = impulse.normalized() * max_force * delta_time
	return impulse
