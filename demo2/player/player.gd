extends Node3D

@export var body_rigidbody: RigidBody3D
@export var camera_pivot: Node3D

var camera_sensitivity = 2.0

# Husain Bolt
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
	var camera = Vector3.ZERO

var main_player_input : PlayerInput = PlayerInput.new()

func _input(event: InputEvent) -> void:
	
	for device_id in Input.get_connected_joypads():
		
		var x = Input.get_joy_axis(device_id, JOY_AXIS_LEFT_X)
		var z = Input.get_joy_axis(device_id, JOY_AXIS_LEFT_Y)
		main_player_input.movement = Vector3(x, 0, z)
		
		var camera_y = Input.get_joy_axis(device_id, JOY_AXIS_RIGHT_X)
		var camera_x = Input.get_joy_axis(device_id, JOY_AXIS_RIGHT_Y)
		main_player_input.camera = Vector3(-camera_x, -camera_y, 0)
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
		var magnitude = 0.5
		if Input.is_key_pressed(KEY_SHIFT):
			magnitude = 1.0
		if Input.is_key_pressed(KEY_CTRL):
			magnitude = 0.2
		main_player_input.movement = key_vector.normalized() * magnitude
		
		var key_camera_vector = Vector3.ZERO
		if Input.is_key_pressed(KEY_Q):
			key_camera_vector.y += 1
		if Input.is_key_pressed(KEY_E):
			key_camera_vector.y -= 1
		main_player_input.camera = key_camera_vector
		
func _process(delta: float) -> void:
	
	camera_pivot.rotation.y += main_player_input.camera.y * camera_sensitivity * delta
	camera_pivot.rotation.x += main_player_input.camera.x * camera_sensitivity * delta

func _physics_process(delta: float) -> void:
	
	#print(body_rigidbody.linear_velocity.length())
	
	var ground_distance = get_ground_distance_sphere(body_rigidbody, leg_length)
	var is_on_ground = ground_distance <= leg_length
	
	var yaw = camera_pivot.global_transform.basis.get_euler().y
	var yaw_basis = Basis(Vector3.UP, yaw)
	
	var movement_direction_world = yaw_basis * main_player_input.movement

	if is_on_ground:
		
		body_rigidbody.apply_central_force(-body_rigidbody.get_gravity() * body_rigidbody.mass)
		var vertical_impulse = get_stand_up_impulse(
			body_rigidbody,
			leg_length,
			peak_jump_speed,
			peak_jump_acceleration,
			peak_jump_power,
			delta
		)
		body_rigidbody.apply_central_impulse(vertical_impulse)
		
		var current_speed_along = body_rigidbody.linear_velocity.dot(movement_direction_world.normalized())
		var max_power = peak_movement_power # if current_speed_along < peak_movement_speed else average_movement_power
		var horizontal_impulse = get_move_rigidbody_to_direction_impulse(
			body_rigidbody,
			movement_direction_world * peak_movement_speed,
			peak_movement_acceleration,
			max_power,
			delta
		)
		body_rigidbody.apply_central_impulse(horizontal_impulse)

static func get_ground_distance_ray(rigidbody: RigidBody3D, length: float) -> float:
	var space_state = rigidbody.get_world_3d().direct_space_state
	var from = rigidbody.global_position
	var to = from + rigidbody.get_gravity().normalized() * length
	var query = PhysicsRayQueryParameters3D.create(from, to)
	query.exclude = [rigidbody]
	var result = space_state.intersect_ray(query)
	if result:
		return from.distance_to(result.position)
	else:
		return INF
		
static func get_ground_distance_sphere(rigidbody: RigidBody3D, length: float) -> float:
	var sphere_shape := SphereShape3D.new()
	sphere_shape.radius = length * 0.4
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = sphere_shape
	query.transform = Transform3D(Basis(), rigidbody.global_position)
	query.motion = rigidbody.get_gravity().normalized() * length * 0.6
	query.exclude = [rigidbody]
	var space_state = rigidbody.get_world_3d().direct_space_state
	var result = space_state.cast_motion(query)
	if result[0] == 1 && result[1] == 1:
		return INF
	else:
		return length * 0.6 * result[1] + length * 0.4

static func get_stand_up_impulse(
	rigidbody: RigidBody3D,
	height: float,
	max_speed: float,
	max_acceleration: float,
	max_power: float,
	delta_time: float
) -> Vector3:
	var ground_distance = get_ground_distance_sphere(rigidbody, height)
	if ground_distance > height:
		return Vector3.ZERO
	var distance = height - ground_distance
	var current_speed = rigidbody.linear_velocity.dot(-rigidbody.get_gravity().normalized())
	var target_speed = min(max_speed, sqrt(2 * rigidbody.get_gravity().length() * distance))
	var delta_speed = target_speed - current_speed
	if delta_speed < 0.0:
		return Vector3.ZERO
	var max_delta_speed = max_acceleration * delta_time
	if delta_speed > max_delta_speed:
		delta_speed = delta_speed * max_delta_speed
	var delta_velocity = -rigidbody.get_gravity().normalized() * delta_speed
	var impulse = delta_velocity * rigidbody.mass
	var impulse_direction = impulse.normalized()
	var max_impulse_magnitude = get_impulse_for_energy(
		-rigidbody.get_gravity().normalized() * current_speed,
		rigidbody.mass,
		impulse_direction * max_power * delta_time
	).length()
	if impulse.length() > max_impulse_magnitude:
		impulse = impulse_direction * max_impulse_magnitude
	return impulse

static func get_move_rigidbody_to_direction_impulse(
	rigidbody: RigidBody3D,
	target_velocity: Vector3,
	max_acceleration: float,
	max_power: float,
	delta_time: float
) -> Vector3:
	var direction = target_velocity.normalized()
	var current_velocity = rigidbody.linear_velocity
	var delta_velocity = target_velocity - current_velocity
	var max_delta_velocity = max_acceleration * delta_time
	if delta_velocity.length() > max_delta_velocity:
		delta_velocity = delta_velocity.normalized() * max_delta_velocity
	var impulse = delta_velocity * rigidbody.mass
	var impulse_direction = impulse.normalized()
	var max_impulse_magnitude = get_impulse_for_energy(
		rigidbody.linear_velocity,
		rigidbody.mass,
		impulse_direction * max_power * delta_time
	).length()
	if impulse.length() > max_impulse_magnitude:
		impulse = impulse_direction * max_impulse_magnitude
	return impulse

static func get_move_rigidbody_to_position_impulse(
	current_position: Vector3,
	linear_velocity: Vector3,
	mass: float,
	target_position: Vector3,
	max_speed: float,
	max_acceleration: float,
	max_power: float,
	delta_time: float
) -> Vector3:
	var to_target = target_position - current_position
	var direction = to_target.normalized()
	var distance = to_target.length()
	var target_acceleration_velocity = direction * max_speed
	var distance_to_decelerate = pow(max_speed, 2) / (max_acceleration * 2)
	var target_deceleration_speed = min(sqrt(max_acceleration * 2 * distance), max_speed)
	var target_deceleration_velocity = direction * target_deceleration_speed
	var target_velocity = target_deceleration_velocity if distance <= distance_to_decelerate else target_acceleration_velocity
	var current_velocity = linear_velocity
	var delta_velocity = target_velocity - current_velocity
	var max_delta_velocity = max_acceleration * delta_time
	if delta_velocity.length() > max_delta_velocity:
		delta_velocity = delta_velocity.normalized() * max_delta_velocity
	var impulse = delta_velocity * mass
	var impulse_direction = impulse.normalized()
	var max_impulse_magnitude = get_impulse_for_energy(
		linear_velocity,
		mass,
		impulse_direction * max_power * delta_time
	).length()
	if impulse.length() > max_impulse_magnitude:
		impulse = impulse_direction * max_impulse_magnitude
	return impulse

static func get_impulse_for_energy(
	linear_velocity: Vector3,
	mass: float,
	energy_vector: Vector3
) -> Vector3:	
	var direction = energy_vector.normalized()
	var desired_delta_ke = energy_vector.length()
	var velocity_along := linear_velocity.dot(direction)
	# Solve for the new velocity magnitude along direction to get the desired ΔKE
	# KE = 0.5 * m * v^2  →  v_new = sqrt(max(v^2 + 2*ΔKE/m, 0))
	var target_velocity = sqrt(velocity_along * velocity_along + 2.0 * desired_delta_ke / mass)
	# Pick the sign that moves along the desired direction
	if velocity_along < 0.0 and target_velocity > 0.0:
		target_velocity = -target_velocity
	var delta_velocity = target_velocity - velocity_along
	var impulse = delta_velocity * mass * direction
	return impulse
