extends Node3D

const BodyPart = preload("res://demo2/player/BodyPart.gd")
const Commands = preload("res://demo2/player/commands.gd")

const MoveRigidbodyToDirection = preload("res://demo2/deprecated/MoveRigidbodyToDirection.gd")
const MoveRigidbodyToPosition = preload("res://demo2/deprecated/MoveRigidbodyToPosition.gd")
const RotateRigidbodyToRotation = preload("res://demo2/deprecated/RotateRigidbodyToRotation.gd")

const LinearPositionController = preload("res://demo2/physics/LinearPositionController.gd")
const AngularRotationController = preload("res://demo2/physics/AngularRotationController.gd")

@onready var commands: Commands = %Commands
@onready var is_remote_controlled_player = name == "Remote_" + str(multiplayer.get_unique_id())
@onready var is_splitscreen_player = name.substr(0, 6) == "Local_"

func _ready() -> void:
	
	if is_remote_controlled_player:
		%Camera3D.current = true
		%Commands.set_multiplayer_authority(multiplayer.get_unique_id())
	
	%IdLabel.text = name
	
	assert(total_weight == 80)
	
	weapon_ready()

func _physics_process(delta: float) -> void:
	
	camera_physics_process(delta)
	
	if health_fraction > 0.0:
	
		var ground = get_ground()
		var ground_distance = ground.position.distance_to(torso_rigidbody.global_position) if ground != null else INF
		
		if ground_distance <= leg_length:
		
			do_vertical_movement(ground, ground_distance)
			
			do_horizontal_movement(ground)
			
		do_angular_movement()
			
		set_weapon_positioning()
			
		weapon_physics_process(delta)

# ---
# Camera
# ---

var camera_input: Vector3 = Vector3.ZERO
var camera_sensitivity = 2.0

@onready var camera = %Camera3D
@onready var camera_pivot = %CameraPivotNode3D
@onready var camera_pivot_offset = camera_pivot.position;

func get_camera_yaw_basis() -> Basis:
	var yaw = camera_pivot.global_basis.get_euler().y
	var yaw_basis = Basis(Vector3.UP, yaw)
	return yaw_basis

func camera_physics_process(delta) -> void:
	
	camera_pivot.rotation.y += camera_input.y * camera_sensitivity * delta
	camera_pivot.rotation.x += camera_input.x * camera_sensitivity * delta
	camera_pivot.rotation.x = clamp(camera_pivot.rotation.x, -deg_to_rad(85), deg_to_rad(85))
	camera_pivot.global_position = torso_rigidbody.global_position + camera_pivot_offset
	
	if is_remote_controlled_player || is_splitscreen_player:
		commands.rotation = get_camera_yaw_basis().get_rotation_quaternion()

# ---
# Body parts
# ---

@onready var torso_rigidbody: BodyPart = %TorsoRigidBody3D
@onready var total_weight = torso_rigidbody.mass

# ---
# Weapons
# ---

var reference_weapon_mass = 2.0 # heavy longsword, so the force remains same for different weight weapons 
var weapon_speed_scale = 4.0 # helper to tweak gameplay speed
var weapon_linear_speed = 1.0 * weapon_speed_scale # should take 1 sec from left to right
var weapon_angular_speed = deg_to_rad(90) * weapon_speed_scale # should take 1 sec doing a 90deg turn
var weapon_acceleration_scale = (1.0 / (1.0 / 60.0)) # (1.0 / delta) means goes to full speed in 1 frame
var weapon_linear_acceleration = weapon_linear_speed * weapon_acceleration_scale
var weapon_angular_acceleration = weapon_angular_speed * weapon_acceleration_scale

@export var weapon_rigidbody: RigidBody3D
@onready var weapon_linear_controller: LinearPositionController
@onready var weapon_angular_controller: AngularRotationController

func weapon_ready() -> void:
	weapon_linear_controller = LinearPositionController.new()
	weapon_linear_controller.rigidbody = weapon_rigidbody
	add_child(weapon_linear_controller)
	weapon_angular_controller = AngularRotationController.new()
	weapon_angular_controller.rigidbody = weapon_rigidbody
	add_child(weapon_angular_controller)

func weapon_physics_process(delta: float) -> void:
	
	weapon_linear_controller.target_position = torso_rigidbody.global_transform * commands.weapon_position
	weapon_linear_controller.max_linear_speed = weapon_linear_speed
	weapon_linear_controller.max_linear_acceleration = weapon_linear_acceleration
	weapon_linear_controller.max_linear_force = weapon_linear_acceleration * reference_weapon_mass
	# TODO apply inverse impulse to torso
	# TODO apply torso movement to weapon
	
	weapon_angular_controller.target_rotation = torso_rigidbody.global_basis.get_rotation_quaternion() * commands.weapon_rotation
	weapon_angular_controller.max_angular_speed = weapon_angular_speed
	weapon_angular_controller.max_angular_acceleration = weapon_angular_acceleration
	weapon_angular_controller.max_angular_force = weapon_angular_acceleration * reference_weapon_mass
	# TODO apply inverse impulse to torso
	# TODO apply torso movement to weapon

# ---
# Movement
# ---

var leg_length = 1.24

# ---
# Horizontal movement
# ---

var peak_movement_speed = weapon_linear_speed
var peak_movement_acceleration = weapon_linear_acceleration
	
func do_horizontal_movement(ground: RigidbodyRaycastHit) -> void:
	
	var movement_direction_world = %Commands.movement
	
	var horizontal_movement = MoveRigidbodyToDirection.new()
	horizontal_movement.linear_velocity = torso_rigidbody.linear_velocity
	horizontal_movement.mass = total_weight
	horizontal_movement.target_velocity = movement_direction_world * peak_movement_speed
	horizontal_movement.max_acceleration = peak_movement_acceleration
	horizontal_movement.max_force = peak_movement_acceleration * total_weight

	var impulse = horizontal_movement.get_impulse()
	torso_rigidbody.apply_central_impulse(impulse)
	if (ground.rigidbody is RigidBody3D):
		ground.rigidbody.apply_impulse(-impulse, ground.offset)

# ---
# Vertical movement
# ---

var peak_jump_speed = 5
var peak_jump_acceleration = 20

func do_vertical_movement(ground: RigidbodyRaycastHit, ground_distance: float) -> void:
	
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
	
	var impulse = vertical_movement.get_impulse()
	if ground.rigidbody is StaticBody3D || ground.rigidbody.mass > 100: # ugly fix to not walk on swords
		torso_rigidbody.apply_central_impulse(impulse)
	#ground.rigidbody.apply_impulse(-impulse, ground.offset) # TODO fix this
	
	weapon_rigidbody.apply_central_impulse((impulse / total_weight) * weapon_rigidbody.mass)

class RigidbodyRaycastHit:
	var rigidbody: PhysicsBody3D
	var position: Vector3
	var offset: Vector3:
		get:
			return position - rigidbody.global_position

func get_ground() -> RigidbodyRaycastHit:
	var space_state = torso_rigidbody.get_world_3d().direct_space_state
	var from = torso_rigidbody.global_position
	var to = from + torso_rigidbody.get_gravity().normalized() * leg_length
	var query = PhysicsRayQueryParameters3D.create(from, to)
	query.exclude = [torso_rigidbody]
	var result = space_state.intersect_ray(query)
	if result:
		var hit = RigidbodyRaycastHit.new()
		hit.rigidbody = result.collider
		hit.position = result.position
		return hit
	else:
		return null
		
# ---
# Angular movement
# ---

var peak_angular_speed = weapon_angular_speed
var peak_angular_acceleration = weapon_angular_acceleration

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


# ---
# Weapon moves
# ---

# TODO refactor to own file

class WeaponPositioning:
	var position: Vector3
	var rotation: Quaternion
	func _init(position: Vector3, rotation: Quaternion) -> void:
		self.position = position
		self.rotation = rotation

func positionin_distance(positioning: WeaponPositioning) -> float:
	var position_distance = (torso_rigidbody.global_transform * positioning.position).distance_to(weapon_rigidbody.global_position) / 1.2
	var rotation_distance = (weapon_rigidbody.global_basis.get_rotation_quaternion() * ((torso_rigidbody.global_transform * Transform3D(positioning.rotation)).basis.get_rotation_quaternion()).inverse()).get_angle() / PI
	return position_distance * rotation_distance

func get_closest(positionings: Array):
	var closest: WeaponPositioning = positionings[0]
	for positioning in positionings:
		if positionin_distance(positioning) < positionin_distance(closest):
			closest = positioning
	return closest

var wp: WeaponPositioning:
	set(value):
		commands.weapon_position = value.position
		commands.weapon_rotation = value.rotation


var wp_a = WeaponPositioning.new(Vector3( 0.5,  0.4, -0.4), Quaternion(Vector3( 1, -1,  0).normalized(), deg_to_rad(90)))
var wp_b = WeaponPositioning.new(Vector3(-0.5, -0.4, -0.4), Quaternion(Vector3( 0,  0,  1).normalized(), deg_to_rad(0)))
var wp_c = WeaponPositioning.new(Vector3( 0.5,  0.4, -0.4), Quaternion(Vector3( 0,  0,  1).normalized(), deg_to_rad(0)))

func set_weapon_positioning() -> void:
	match commands.attack:
		Commands.Attack.Square:
			match commands.attack_stage:
				0:
					var closest = get_closest([wp_a, wp_b, wp_c])
					match closest:
						wp_a:
							commands.attack_stage = 1
							wp = wp_b
						wp_b:
							commands.attack_stage = 1
							wp = wp_c
						wp_c:
							commands.attack_stage = 1
							wp = wp_a

# ---
# Health
# ---

@onready var health_indicator: MeshInstance3D = %HealthIndicator
var max_health: float = 200.0
var current_health: float = max_health
var health_fraction: float:
	get:
		return current_health / max_health
func change_health(health_delta: float) -> void:
	current_health = clamp(current_health + health_delta, 0, max_health)
	health_indicator.scale.x = health_fraction
	health_indicator.scale.z = health_fraction
