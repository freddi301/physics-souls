extends Node3D

@export var body_rigidbody : RigidBody3D;

# husain bolt
var peak_movement_speed = 12.4
var peak_movement_acceleration = 9.5
var peak_movement_power = 2600
var average_movement_power = 815

# D.J. Stephens
var peak_jump_speed = 5
var peak_jump_acceleration = 20
var peak_jump_power = 4700

var leg_length = 1.0

class PlayerInput:
	var movement = Vector3.ZERO

var main_player_input : PlayerInput = PlayerInput.new()

func _input(event: InputEvent) -> void:
	for device_id in Input.get_connected_joypads():
		var x = Input.get_joy_axis(device_id, JOY_AXIS_LEFT_X)
		var z = Input.get_joy_axis(device_id, JOY_AXIS_LEFT_Y)
		main_player_input.movement = Vector3(x, 0, z)
		break
	if event is InputEventKey:
		var key_vector = Vector3.ZERO
		if Input.is_key_pressed(KEY_W):
			key_vector.z -= 1
		if Input.is_key_pressed(KEY_S):
			key_vector.z += 1
		if Input.is_key_pressed(KEY_A):
			key_vector.x -= 1
		if Input.is_key_pressed(KEY_D):
			key_vector.x += 1
		var magnitude = 1.0 if Input.is_key_pressed(KEY_SHIFT) else 0.5
		main_player_input.movement = key_vector.normalized() * magnitude
		
		

func _physics_process(delta: float) -> void:
	
	var ground_distance = get_ground_distance_sphere(body_rigidbody, leg_length)
	var is_on_ground = ground_distance <= leg_length
	
	var movement_direction_world = (
		-body_rigidbody.global_transform.basis.z * -main_player_input.movement.z +
		body_rigidbody.global_transform.basis.x * main_player_input.movement.x +
		body_rigidbody.global_transform.basis.y * main_player_input.movement.y
	)
	
	print(body_rigidbody.linear_velocity.length())

	if is_on_ground:
		body_rigidbody.apply_central_force(-body_rigidbody.get_gravity() * body_rigidbody.mass)
		var current_speed_along = body_rigidbody.linear_velocity.dot(movement_direction_world.normalized())
		var max_power = average_movement_power + (peak_movement_power - average_movement_power) * max(0, 1 - current_speed_along / peak_movement_speed)
		move_rigidbody_to_target(
			body_rigidbody,
			body_rigidbody.global_position +
				movement_direction_world.normalized() * 10 +
				-body_rigidbody.get_gravity().normalized() * max(0, leg_length - ground_distance),
			max(1, movement_direction_world.length() * peak_movement_speed),
			peak_movement_acceleration,
			max_power,
			delta
		)

static func get_ground_distance_ray(rigidbody: RigidBody3D, max: float) -> float:
	var space_state = rigidbody.get_world_3d().direct_space_state
	var from = rigidbody.global_position
	var to = from + rigidbody.get_gravity().normalized() * max
	var query = PhysicsRayQueryParameters3D.create(from, to)
	query.exclude = [rigidbody]
	var result = space_state.intersect_ray(query)
	if result:
		return from.distance_to(result.position)
	else:
		return INF
		
static func get_ground_distance_sphere(rigidbody: RigidBody3D, leg_length: float) -> float:
	var sphere_shape := SphereShape3D.new()
	sphere_shape.radius = leg_length * 0.4
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = sphere_shape
	query.transform = Transform3D(Basis(), rigidbody.global_position)
	query.motion = rigidbody.get_gravity().normalized() * leg_length * 0.6
	query.exclude = [rigidbody]
	var space_state = rigidbody.get_world_3d().direct_space_state
	var result = space_state.cast_motion(query)
	if result[0] == 1 && result[1] == 1:
		return INF
	else:
		return leg_length * 0.6 * result[1] + leg_length * 0.4

static func move_rigidbody_to_target(
	rigidbody: RigidBody3D,
	target_position: Vector3,
	max_speed: float,
	max_acceleration: float,
	max_power: float,
	delta_time: float
) -> void:
	var to_target = target_position - rigidbody.global_position
	var direction = to_target.normalized()
	var distance = to_target.length()
	var target_acceleration_velocity = direction * max_speed
	var distance_to_decelerate = pow(max_speed, 2) / (max_acceleration * 2)
	var target_deceleration_speed = min(sqrt(max_acceleration * 2 * distance), max_speed)
	var target_deceleration_velocity = direction * target_deceleration_speed
	var target_velocity = target_deceleration_velocity if distance <= distance_to_decelerate else target_acceleration_velocity
	var current_velocity = rigidbody.linear_velocity
	var delta_velocity = target_velocity - current_velocity
	var max_delta_velocity = max_acceleration * delta_time
	if delta_velocity.length() > max_delta_velocity:
		delta_velocity = delta_velocity.normalized() * max_delta_velocity
	var impulse = delta_velocity * rigidbody.mass
	var impulse_direction = impulse.normalized()
	var max_impulse_magnitude = get_impulse_magnitude(rigidbody, impulse_direction * max_power * delta_time)
	if impulse.length() > max_impulse_magnitude:
		impulse = impulse_direction * max_impulse_magnitude
	var force = impulse / delta_time
	rigidbody.apply_central_force(force)

static func get_impulse_magnitude(
	rigidbody: RigidBody3D,
	energy_vector: Vector3
) -> float:
	var impulse_direction = energy_vector.normalized()
	var desired_delta_ke = energy_vector.length()
	var mass = rigidbody.mass
	var current_velocity = rigidbody.linear_velocity
	var velocity_along_direction = current_velocity.dot(impulse_direction)
	var max_delta_ke = 0.5 * mass * (velocity_along_direction * velocity_along_direction + 1e-10)
	var min_delta_ke = -0.5 * mass * (velocity_along_direction * velocity_along_direction)
	var clamped_delta_ke = clamp(desired_delta_ke, min_delta_ke, max_delta_ke)
	var discriminant = mass * mass * velocity_along_direction * velocity_along_direction + 2 * mass * clamped_delta_ke
	var impulse_magnitude_positive = -mass * velocity_along_direction + sqrt(discriminant)
	var impulse_magnitude_negative = -mass * velocity_along_direction - sqrt(discriminant)
	var chosen_impulse_magnitude = impulse_magnitude_positive if impulse_magnitude_positive > 0 else impulse_magnitude_negative
	return chosen_impulse_magnitude
