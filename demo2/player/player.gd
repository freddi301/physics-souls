extends Node3D

# TODO refactor

const MoveRigidbodyToDirection = preload("res://demo2/physics/MoveRigidbodyToDirection.gd")
const DistanceJoint3D = preload("res://demo2/physics/DistanceJoint3D.gd")

@onready var commands = %Commands
@onready var sword_rigidbody = %SwordRigidBody3D

# TODO fix newton second and third law for vertical and horizontal mevement
# apply inverse force to the point of contact with ground
# this will fix things like stanign on a sword
	
func set_commands_multiplayer_authority(id: int) -> void:
	%Commands.set_multiplayer_authority(id)

func _ready() -> void:
	if name == "Remote_" + str(multiplayer.get_unique_id()):
		%Camera3D.current = true
		set_commands_multiplayer_authority(multiplayer.get_unique_id())
	%IdLabel.text = name

func _physics_process(delta: float) -> void:
	
	camera_physics_process(delta)
	
	var ground_distance = min(
		get_ground_distance_ray(),
		get_ground_distance_sphere()
	)
	
	if ground_distance <= leg_length:
	
		do_vertical_movement(ground_distance, delta)
		
		do_horizontal_movement(delta)
		
		do_angular_movement(delta)

# ---
# Camera
# ---

var camera_sensitivity = 2.0

@onready var camera = %Camera3D
@onready var camera_pivot = %CameraPivotNode3D
@onready var camera_pivot_offset = camera_pivot.position;

func get_camera_yaw_basis() -> Basis:
	var yaw = camera_pivot.global_transform.basis.get_euler().y
	var yaw_basis = Basis(Vector3.UP, yaw)
	return yaw_basis

func camera_physics_process(delta) -> void:
	
	camera_pivot.rotation.y += commands.camera.y * camera_sensitivity * delta
	camera_pivot.rotation.x += commands.camera.x * camera_sensitivity * delta
	camera_pivot.global_position = body_rigidbody.global_position + camera_pivot_offset
	
	%Commands.rotation = get_camera_yaw_basis().get_rotation_quaternion()

# ---
# Movement
# ---

@onready var body_rigidbody = %BodyRigidBody3D
var leg_length = 1.0

# ---
# Horizontal movement
# ---

# Husain Bolt
var peak_movement_speed = 12.4
var peak_movement_acceleration = 9.5
var peak_movement_power = 2600
var average_movement_power = 815
	
func do_horizontal_movement(delta) -> void:
	
	var movement_direction_world = get_camera_yaw_basis() * %Commands.movement
	
	var horizontal_movement_impulse = MoveRigidbodyToDirection.get_impulse(
		body_rigidbody.linear_velocity,
		body_rigidbody.mass,
		movement_direction_world * peak_movement_speed,
		peak_movement_acceleration,
		delta
	)
	body_rigidbody.apply_central_impulse(horizontal_movement_impulse)

# ---
# Vertical movement
# ---

# D.J. Stephens
var peak_jump_speed = 5
var peak_jump_acceleration = 20
var peak_jump_power = 4700

func do_vertical_movement(ground_distance: float, delta: float) -> void:
	body_rigidbody.apply_central_force(-body_rigidbody.get_gravity() * body_rigidbody.mass)
	var vertical_movement_impulse = get_stand_up_impulse(
		body_rigidbody,
		leg_length,
		ground_distance,
		peak_jump_speed,
		peak_jump_acceleration,
		delta
	)
	body_rigidbody.apply_central_impulse(vertical_movement_impulse)
	
# TODO try refactor to MoveRigidbodyToPosition
static func get_stand_up_impulse(
	rigidbody: RigidBody3D,
	height: float,
	ground_distance: float,
	max_speed: float,
	max_acceleration: float,
	delta_time: float
) -> Vector3:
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
	return impulse

func get_ground_distance_ray() -> float:
	var space_state = body_rigidbody.get_world_3d().direct_space_state
	var from = body_rigidbody.global_position
	var to = from + body_rigidbody.get_gravity().normalized() * leg_length
	var query = PhysicsRayQueryParameters3D.create(from, to)
	query.exclude = [body_rigidbody]
	var result = space_state.intersect_ray(query)
	if result:
		return from.distance_to(result.position)
	else:
		return INF
		
func get_ground_distance_sphere() -> float:
	var sphere_shape := SphereShape3D.new()
	sphere_shape.radius = leg_length * 0.4
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = sphere_shape
	query.transform = Transform3D(Basis(), body_rigidbody.global_position)
	query.motion = body_rigidbody.get_gravity().normalized() * leg_length * 0.6
	query.exclude = [body_rigidbody]
	var space_state = body_rigidbody.get_world_3d().direct_space_state
	var result = space_state.cast_motion(query)
	if result[0] == 1 && result[1] == 1:
		return INF
	else:
		return leg_length * 0.6 * result[1] + leg_length * 0.4

# ---
# Angular movement
# ---

# athletic turn
var peak_angular_speed = deg_to_rad(600)
var peak_angular_acceleration = deg_to_rad(2000)

func do_angular_movement(delta: float) -> void:
	
	var target_rotation_quaternion = %Commands.rotation
	var current_rotation_quaternion = body_rigidbody.global_transform.basis.get_rotation_quaternion()
	if target_rotation_quaternion.dot(current_rotation_quaternion) < 0.0:
		target_rotation_quaternion = -target_rotation_quaternion
	var delta_rotation_quaternion = target_rotation_quaternion * current_rotation_quaternion.inverse()
	var angular_distance = delta_rotation_quaternion.get_angle()
	var rotation_axis = delta_rotation_quaternion.get_axis()
	
	# TODO still too naive from here on
	var current_angular_velocity = body_rigidbody.angular_velocity
	var target_speed = min(sqrt(peak_angular_acceleration * 2 * angular_distance) * 0.7, peak_angular_speed)
	var target_angular_velocity = rotation_axis * target_speed
	var delta_angular_velocity = target_angular_velocity - current_angular_velocity
	var max_delta = peak_angular_acceleration * delta
	if delta_angular_velocity.length() > max_delta:
		delta_angular_velocity = delta_angular_velocity.normalized() * max_delta
	var current_inertia = body_rigidbody.get_inverse_inertia_tensor().inverse()
	var torque_impulse = delta_angular_velocity * current_inertia
	body_rigidbody.apply_torque_impulse(torque_impulse)
