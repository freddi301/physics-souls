var current_rotation_quaternion: Quaternion
var target_rotation_quaternion: Quaternion
var current_angular_velocity: Vector3
var current_inertia: Basis
var max_angular_speed: float = INF
var max_angular_acceleration: float = INF
var max_angular_force: float = INF

var delta: float = 1.0 / Engine.physics_ticks_per_second

func get_impulse() -> Vector3:
	
	if target_rotation_quaternion.dot(current_rotation_quaternion) < 0.0:
		target_rotation_quaternion = -target_rotation_quaternion
	var delta_rotation_quaternion = target_rotation_quaternion * current_rotation_quaternion.inverse()
	var angular_distance = delta_rotation_quaternion.get_angle()
	var rotation_axis = delta_rotation_quaternion.get_axis()
	var max_delta = max_angular_acceleration * delta
	
	var my_damping = clamp(pow((angular_distance / PI) * 15, 3), 0, 1)
	assert(my_damping >= 0 && my_damping <= 1)
	var target_speed = sqrt(max_angular_acceleration * 2 * angular_distance)
	target_speed = min(target_speed, max_angular_speed)
	target_speed *= my_damping
	var target_angular_velocity = rotation_axis * target_speed
	var delta_angular_velocity = target_angular_velocity - current_angular_velocity
	if delta_angular_velocity.length() > max_delta:
		delta_angular_velocity = delta_angular_velocity.normalized() * max_delta
	var torque_impulse = delta_angular_velocity * current_inertia
	if torque_impulse.length() > max_angular_force * delta:
		torque_impulse = torque_impulse.normalized() * max_angular_force * delta
	return torque_impulse
