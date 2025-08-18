extends RigidBody3D

# TODO refactor to a script with @export body_rigidbody: RigidBody3D

@export var weapon_rigidbody: RigidBody3D

var target_ground_distance = 1.0
var movement_max_speed = 5.0
var movement_max_acceleration = 10.0
var rotation_max_angular_speed = 10
var rotation_max_angular_acceleration = 20
var jump_velocity = 6.0
var weapon_max_speed = 5.0
var weapon_max_acceleration = 40.0

var movement_input_direction = Vector3.ZERO
var rotation_input_direction = Vector3.ZERO
var weapon_input_direction = Vector3.ZERO
var weapon_input_rotation = Basis.looking_at(-transform.basis.z, Vector3.UP).get_rotation_quaternion()

func _physics_process(delta: float) -> void:
	_check_ground_distance()
	if ground_distance < (target_ground_distance * 0.9):
		apply_central_force(Vector3.UP * 10 * mass)
	if is_on_ground():
		apply_central_force(-get_gravity() * mass)
		rotate_me()
		move_me()
	move_weapon(delta)
	
var ground_distance = 0
func _check_ground_distance() -> void:
	var space_state = get_world_3d().direct_space_state
	var from = global_transform.origin
	var to = from - Vector3.UP * target_ground_distance
	var query = PhysicsRayQueryParameters3D.create(from, to)
	query.exclude = [self]
	var result = space_state.intersect_ray(query)
	if result:
		ground_distance = from.distance_to(result.position)
	else:
		ground_distance = INF
func is_on_ground() -> bool:
	return ground_distance <= target_ground_distance
	

func move_me() -> void:
	var target_velocity = movement_input_direction.normalized() * movement_max_speed
	var delta_velocity = (target_velocity - linear_velocity).normalized() * movement_max_acceleration
	apply_central_force(delta_velocity * mass)

func rotate_me() -> void:
	var target_rotation_angular_velocity = Vector3(0, -rotation_input_direction.x, 0) * rotation_max_angular_speed
	var current_inertia = weapon_rigidbody.get_inverse_inertia_tensor().inverse()
	var delta_rotation_angular_velocity = (target_rotation_angular_velocity - angular_velocity).normalized() * rotation_max_angular_acceleration * current_inertia
	apply_torque(delta_rotation_angular_velocity)
	# TODO this is too naive but works
	
func jump() -> void:
	apply_impulse(Vector3.UP * jump_velocity * mass)
	# TODO this is too naive but works
	
func move_weapon(delta: float) -> void:
	# TODO check again, there is little overshoot
	var target_position = global_position + weapon_input_direction.normalized()
	var difference = target_position - weapon_rigidbody.global_position
	var direction = difference.normalized()
	var target_acceleration_velocity = direction * weapon_max_speed
	var distance = difference.length()
	var distance_to_decelerate = pow(weapon_max_speed, 2) / (weapon_max_acceleration * 2)
	var target_deceleration_speed = sqrt(weapon_max_acceleration * 2 * distance)
	var target_deceleration_velocity = direction * target_deceleration_speed
	var target_velocity = target_deceleration_velocity if distance <= distance_to_decelerate else target_acceleration_velocity
	var delta_velocity = clamp_length((target_velocity - weapon_rigidbody.linear_velocity) * (1 / delta), weapon_max_acceleration)
	# TODO fix jitter close to final position 
	weapon_rigidbody.apply_central_force(delta_velocity * weapon_rigidbody.mass + linear_velocity * weapon_rigidbody.mass)

	var target_rotation = weapon_input_rotation
	var current_rotation = weapon_rigidbody.global_transform.basis.get_rotation_quaternion()
	var difference_rotation = (target_rotation * current_rotation.inverse()).normalized()
	var current_inertia = weapon_rigidbody.get_inverse_inertia_tensor().inverse()
	var angle = difference_rotation.get_angle()
	if angle > PI:
		angle -= TAU
	elif angle < -PI:
		angle += TAU
	weapon_rigidbody.apply_torque(difference_rotation.get_axis() * angle * 20 * current_inertia)
	# damping
	weapon_rigidbody.apply_torque(-weapon_rigidbody.angular_velocity * (1/delta) * 0.05 * current_inertia)
	
	# TODO with forces
	#weapon_rigidbody.lock_rotation = true
	#weapon_rigidbody.rotation = weapon_input_rotation.get_euler()

func _input(event: InputEvent) -> void:
	movement_input_direction = Vector3.ZERO
	rotation_input_direction = Vector3.ZERO
	var forward = -transform.basis.z
	var right = transform.basis.x
	
	#if event is InputEventKey && event.pressed:
		#if event.physical_keycode == KEY_W:
			#movement_input_direction += forward
		#if event.physical_keycode == KEY_S:
			#movement_input_direction -= forward
		#if event.physical_keycode == KEY_D:
			#movement_input_direction += right
		#if event.physical_keycode == KEY_A:
			#movement_input_direction -= right
			#
		#if event.physical_keycode == KEY_E:
			#rotation_input_direction = Vector3.RIGHT
		#if event.physical_keycode == KEY_Q:
			#rotation_input_direction = Vector3.LEFT
			#
		#if is_on_ground() && event.physical_keycode == KEY_SPACE:
			#jump()

		#var up = transform.basis.y
		#weapon_input_direction = Vector3.ZERO
		#if event.physical_keycode == KEY_L:
			#weapon_input_direction += right
			#weapon_input_rotation = Basis.looking_at(right, Vector3.UP).get_rotation_quaternion()
		#elif event.physical_keycode == KEY_J:
			#weapon_input_direction -= right
			#weapon_input_rotation = Basis.looking_at(-right, Vector3.UP).get_rotation_quaternion()
		#elif event.physical_keycode == KEY_I:
			#weapon_input_direction += up
			#weapon_input_rotation = Basis.looking_at(up, right).get_rotation_quaternion()
		#elif event.physical_keycode == KEY_K:
			#weapon_input_direction -= up
			#weapon_input_rotation = Basis.looking_at(-up, Vector3.UP).get_rotation_quaternion()
		#if weapon_input_direction.length() == 0:
			#weapon_input_direction += forward
			#weapon_input_rotation = Basis.looking_at(forward, Vector3.UP).get_rotation_quaternion()

func clamp_length(vector: Vector3, length: float) -> Vector3:
	if vector.length() <= length:
		return vector
	else:
		return vector.normalized() * length
