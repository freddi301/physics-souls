extends Node3D

const MoveRigidbodyToDirection = preload("res://demo2/physics/MoveRigidbodyToDirection.gd")
const MoveRigidbodyToPosition = preload("res://demo2/physics/MoveRigidbodyToPosition.gd")
const RotateRigidbodyToRotation = preload("res://demo2/physics/RotateRigidbodyToRotation.gd")

@onready var commands = %Commands

func _ready() -> void:
	
	if name == "Remote_" + str(multiplayer.get_unique_id()):
		%Camera3D.current = true
		%Commands.set_multiplayer_authority(multiplayer.get_unique_id())
	
	%IdLabel.text = name
	
	assert(total_weight == 80)

func _physics_process(delta: float) -> void:
	
	#print(torso_rigidbody.linear_velocity.length())
	
	camera_physics_process(delta)
	
	var ground_distance = get_ground_distance_ray()
	
	if ground_distance <= leg_length:
	
		do_vertical_movement(ground_distance)
		
		do_horizontal_movement()
		
		do_angular_movement()
		
		# TODO fix newton second and third law for vertical and horizontal mevement
		# apply inverse force to the point of contact with ground
		# this will fix things like stanign on a sword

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
	camera_pivot.rotation.x = clamp(camera_pivot.rotation.x, -deg_to_rad(85), deg_to_rad(85))
	camera_pivot.global_position = torso_rigidbody.global_position + camera_pivot_offset
	
	%Commands.rotation = get_camera_yaw_basis().get_rotation_quaternion()

# ---
# Body parts
# ---

@onready var torso_rigidbody: RigidBody3D = %TorsoRigidBody3D
@onready var head_rigidbody: RigidBody3D = %HeadRigidBody3D
@onready var right_hand_rigidbody: RigidBody3D = %RightHandRigidBody3D
@onready var total_weight = torso_rigidbody.mass + head_rigidbody.mass

# ---
# Movement
# ---

var leg_length = 1.0

# ---
# Horizontal movement
# ---

# Husain Bolt
var peak_movement_speed = 12.4
var peak_movement_acceleration = 9.5
var peak_movement_power = 2600
var average_movement_power = 815
	
func do_horizontal_movement() -> void:
	
	var movement_direction_world = get_camera_yaw_basis() * %Commands.movement
	
	var horizontal_movement = MoveRigidbodyToDirection.new()
	horizontal_movement.linear_velocity = torso_rigidbody.linear_velocity
	horizontal_movement.mass = total_weight
	horizontal_movement.target_velocity = movement_direction_world * peak_movement_speed
	horizontal_movement.max_acceleration = peak_movement_acceleration
	#horizontal_movement.max_force = peak_movement_acceleration * total_weight

	torso_rigidbody.apply_central_impulse(horizontal_movement.get_impulse())

# ---
# Vertical movement
# ---

# D.J. Stephens
var peak_jump_speed = 5
var peak_jump_acceleration = 20
var peak_jump_power = 4700

func do_vertical_movement(ground_distance: float) -> void:
	
	torso_rigidbody.apply_central_force(-torso_rigidbody.get_gravity() * total_weight)
	
	var antigravity_direction = -torso_rigidbody.get_gravity().normalized()
	var speed_along_antigravity = torso_rigidbody.linear_velocity.dot(antigravity_direction)
	
	var vertical_movement = MoveRigidbodyToPosition.new()
	vertical_movement.current_position = torso_rigidbody.global_position
	vertical_movement.linear_velocity = antigravity_direction * speed_along_antigravity
	vertical_movement.mass = total_weight
	vertical_movement.target_position = torso_rigidbody.global_position + antigravity_direction * (leg_length - ground_distance) * 0.9
	vertical_movement.max_speed = peak_jump_speed
	vertical_movement.max_acceleration = peak_jump_acceleration
	vertical_movement.max_force = peak_jump_acceleration * total_weight
	
	torso_rigidbody.apply_central_impulse(vertical_movement.get_impulse())

func get_ground_distance_ray() -> float:
	var space_state = torso_rigidbody.get_world_3d().direct_space_state
	var from = torso_rigidbody.global_position
	var to = from + torso_rigidbody.get_gravity().normalized() * leg_length
	var query = PhysicsRayQueryParameters3D.create(from, to)
	query.exclude = [torso_rigidbody]
	var result = space_state.intersect_ray(query)
	if result:
		return from.distance_to(result.position)
	else:
		return INF
		
#func DEPRECATED_get_ground_distance_sphere() -> float:
	#var sphere_shape := SphereShape3D.new()
	#sphere_shape.radius = leg_length * 0.4
	#var query := PhysicsShapeQueryParameters3D.new()
	#query.shape = sphere_shape
	#query.transform = Transform3D(Basis(), torso_rigidbody.global_position)
	#query.motion = torso_rigidbody.get_gravity().normalized() * leg_length * 0.6
	#query.exclude = [torso_rigidbody]
	#var space_state = torso_rigidbody.get_world_3d().direct_space_state
	#var result = space_state.cast_motion(query)
	#if result[0] == 1 && result[1] == 1:
		#return INF
	#else:
		#return leg_length * 0.6 * result[1] + leg_length * 0.4

# ---
# Angular movement
# ---

# athletic turn
var peak_angular_speed = deg_to_rad(600)
var peak_angular_acceleration = deg_to_rad(2000)

func do_angular_movement() -> void:
	
	var angular_movement = RotateRigidbodyToRotation.new()
	angular_movement.current_rotation_quaternion = torso_rigidbody.global_transform.basis.get_rotation_quaternion()
	angular_movement.target_rotation_quaternion = %Commands.rotation
	angular_movement.current_angular_velocity = torso_rigidbody.angular_velocity
	angular_movement.current_inertia = torso_rigidbody.get_inverse_inertia_tensor().inverse()
	angular_movement.max_angular_speed = peak_angular_speed
	angular_movement.max_angular_acceleration = peak_angular_acceleration
	angular_movement.max_angular_force = peak_angular_acceleration * total_weight

	torso_rigidbody.apply_torque_impulse(angular_movement.get_impulse())
