extends Node3D

const Player = preload("res://demo2/player/Player.gd")

@export var id_label: Label3D

func _ready() -> void:
	id_label.text = name
	torso_rigidbody.add_to_group("lockon_target")
	commands.torso_target_position = torso_rigidbody.global_position
	commands.torso_target_rotation = torso_rigidbody.global_basis.get_rotation_quaternion()
	torso_ready()
	weapon_ready()
	camera.lockon.call_deferred()

func _physics_process(delta: float) -> void:
	torso_physics_process(delta)
	weapon_physics_process(delta)
	joint_physics_process(delta)
	action_physics_process(delta)
	
# ---
# Camera
# ---

const PlayerCamera = preload("res://demo2/player/PlayerCamera.gd")
@export var camera: PlayerCamera

# ---
# Commands
# ---

const Commands = preload("res://demo2/player/Commands.gd")

@export var commands: Commands
var is_remote_controlled_player: bool:
	get:
		return name == "Remote_" + str(multiplayer.get_unique_id())
var is_splitscreen_player: bool:
	get:
		return name.substr(0, 6) == "Local_"

# ---
# Body parts
# ---

var leg_length: float = 1.24
var arm_length: float = 0.5

@export var head_mesh: MeshInstance3D

# ---
# Weapons
# ---

# TODO linear and angular speed, acceleration and force should be vector3 because the limits are not the same for every axis
var weapon_speed_scale: float = (1.0 / 0.75) # helper to tweak gameplay speed
#var weapon_speed_scale: float = (1.0 / 1.0) # helper to tweak gameplay speed
var weapon_linear_speed: float = 2.0 * arm_length * weapon_speed_scale # should take 1 sec from left to right
var weapon_angular_speed: float = deg_to_rad(180) * weapon_speed_scale # should take 1 sec doing a 90deg turn
#var weapon_acceleration_scale: float = (1.0 / (1.0 / 60.0)) # (1.0 / delta) means goes to full speed in 1 frame
var weapon_acceleration_scale: float = 1.0 / 0.1 # (1.0 / 0.2) means goes to full speed in 0.2 seconds
#var weapon_acceleration_scale: float = 1.0 / 10.0
var weapon_linear_acceleration: float = weapon_linear_speed * weapon_acceleration_scale
var weapon_angular_acceleration: float = weapon_angular_speed * weapon_acceleration_scale
var reference_weapon_mass: float = 2.0 # heavy longsword, so the force remains same for different weight weapons
var weapon_linear_force: float = 2.0 * weapon_linear_acceleration * reference_weapon_mass
#var weapon_angular_force: float = 2.0 * weapon_angular_acceleration * reference_weapon_mass
@onready var weapon_angular_force: float = 2.0 * AngularRotationController.get_max_angular_force( # TODO rescale on reference_weapon inertia
	weapon_rigidbody.get_inverse_inertia_tensor().inverse(),
	weapon_angular_acceleration
)

const LinearPositionController = preload("res://demo2/physics/LinearPositionController.gd")
const AngularRotationController = preload("res://demo2/physics/AngularRotationController.gd")

@export var weapon_rigidbody: RigidBody3D
@onready var weapon_linear_controller: LinearPositionController
@onready var weapon_angular_controller: AngularRotationController

var is_weapon_nearby: bool:
	get:
		return weapon_rigidbody.global_position.distance_to(torso_rigidbody.global_position) < arm_length * 10.0

func weapon_ready() -> void:
	
	weapon_linear_controller = LinearPositionController.new()
	weapon_linear_controller.name = "WeaponLinearPositionController"
	weapon_linear_controller.parent_rigidbody = torso_rigidbody
	weapon_linear_controller.rigidbody = weapon_rigidbody
	add_child(weapon_linear_controller)
	
	weapon_angular_controller = AngularRotationController.new()
	weapon_angular_controller.name = "WeaponAngularRotationController"
	weapon_angular_controller.rigidbody = weapon_rigidbody
	add_child(weapon_angular_controller)

func weapon_physics_process(_delta: float) -> void:
	
	var gravity = torso_rigidbody.get_gravity()
		
	if is_weapon_nearby && is_alive:
		weapon_rigidbody.apply_central_force(-gravity * min(weapon_rigidbody.mass, reference_weapon_mass))
	
	weapon_linear_controller.enabled = is_weapon_nearby && is_alive
	weapon_linear_controller.target_position = torso_rigidbody.global_transform * commands.weapon_target_position
	weapon_linear_controller.max_linear_velocity = Vector3.ONE * weapon_linear_speed
	weapon_linear_controller.max_linear_acceleration = weapon_linear_acceleration
	weapon_linear_controller.max_linear_force = weapon_linear_force
	
	weapon_angular_controller.enabled = is_weapon_nearby && is_alive
	weapon_angular_controller.target_rotation = torso_rigidbody.global_basis.get_rotation_quaternion() * commands.weapon_target_rotation
	weapon_angular_controller.max_angular_speed = weapon_angular_speed
	weapon_angular_controller.max_angular_acceleration = weapon_angular_acceleration
	weapon_angular_controller.max_angular_force = weapon_angular_force
	# TODO apply inverse impulse to torso
	# TODO apply torso movement to weapon

# ---
# Movement
# ---

@export var torso_rigidbody: RigidBody3D
@onready var torso_linear_controller: LinearPositionController
@onready var torso_angular_controller: AngularRotationController

# TODO speed acceleration and force should be vector3 because the limits are not the same for every axis
var movement_linear_speed: float = weapon_linear_speed
var movement_linear_acceleration: float = movement_linear_speed * weapon_acceleration_scale
@onready var movement_linear_force: float =  2.0 * movement_linear_acceleration * body_weight
var movement_angular_speed: float = weapon_angular_speed
var movement_angular_acceleration: float = movement_angular_speed * weapon_acceleration_scale # TODO IMPORTANT max acceleration along gravity should be zero, i cant attract myself to the ground
@onready var movement_angular_force: float = 2.0 * movement_angular_acceleration * body_weight
#@onready var movement_angular_force: float = AngularRotationController.get_max_angular_force( # TODO rescale on body_weight or reference body shape
	#torso_rigidbody.get_inverse_inertia_tensor().inverse(),
	#movement_angular_acceleration
#)

func torso_ready() -> void:
	
	torso_linear_controller = LinearPositionController.new()
	torso_linear_controller.name = "TorsoLinearPositionController"
	torso_linear_controller.rigidbody = torso_rigidbody
	add_child(torso_linear_controller)
	
	torso_angular_controller = AngularRotationController.new()
	torso_angular_controller.name = "TorsoAngularRotationController"
	torso_angular_controller.rigidbody = torso_rigidbody
	add_child(torso_angular_controller)

func torso_physics_process(_delta: float) -> void:
	
	var ground = get_ground(torso_rigidbody.global_position)
	var ground_distance = ground.contact_position.distance_to(torso_rigidbody.global_position) if ground != null else INF
	var is_on_ground = ground_distance <= leg_length
	
	var gravity = torso_rigidbody.get_gravity()
	var gravity_direction = gravity.normalized()
	
	if is_on_ground && health_fraction > 0.0:
		torso_rigidbody.apply_central_force(-gravity * body_weight)
	
	if ground && ground.physics_body is RigidBody3D:
		ground.physics_body.apply_force(torso_rigidbody.get_gravity() * total_weight, ground.contact_offset)
	
	var should_walk = !was_there_recent_action
	if should_walk:
		var movement_direction = (camera.yaw_basis * commands.movement).normalized()
		commands.torso_target_position = torso_rigidbody.global_position + movement_direction * 0.10

	var target_ground = get_ground(commands.torso_target_position)
	if target_ground:
		var target_ground_distance = target_ground.contact_position.distance_to(commands.torso_target_position)
		var standing_offset = -gravity_direction * (leg_length * 0.99 - target_ground_distance)
		commands.torso_target_position += standing_offset
	
	torso_linear_controller.enabled = is_on_ground && is_alive
	torso_linear_controller.target_position = commands.torso_target_position
	torso_linear_controller.max_linear_velocity = Vector3.ONE * movement_linear_speed * (commands.movement.length() if should_walk else 1.0)
	torso_linear_controller.max_linear_acceleration = movement_linear_acceleration
	torso_linear_controller.max_linear_force = movement_linear_force
	torso_linear_controller.braking = !should_walk
	
	torso_angular_controller.enabled = is_alive
	torso_angular_controller.target_rotation = commands.torso_target_rotation
	torso_angular_controller.max_angular_speed = movement_angular_speed
	torso_angular_controller.max_angular_acceleration = movement_angular_acceleration
	torso_angular_controller.max_angular_force = movement_angular_force

class PhysicsBodyRaycastHit:
	var physics_body: PhysicsBody3D
	var contact_position: Vector3
	var contact_offset: Vector3:
		get:
			return contact_position - physics_body.global_position

func get_ground(from: Vector3) -> PhysicsBodyRaycastHit:
	var space_state = torso_rigidbody.get_world_3d().direct_space_state
	var gravity_direction = torso_rigidbody.get_gravity().normalized()
	var to = from + gravity_direction * 100
	var query = PhysicsRayQueryParameters3D.create(from, to)
	query.exclude = [torso_rigidbody, weapon_rigidbody]
	var result = space_state.intersect_ray(query)
	if result:
		var hit = PhysicsBodyRaycastHit.new()
		hit.physics_body = result.collider
		hit.contact_position = result.position
		return hit
	else:
		return null

# ---
# Joint
# ---

@onready var last_torso_position: Vector3 = torso_rigidbody.global_position
var last_weapon_linear_displacement = Vector3.ZERO

@onready var last_torso_rotation: Quaternion = torso_rigidbody.global_basis.get_rotation_quaternion()
@onready var last_weapon_position: Vector3 = weapon_rigidbody.global_position - torso_rigidbody.global_position
var last_weapon_angular_displacement = Vector3.ZERO

func joint_physics_process(delta: float) -> void:
	var torso_linear_space_delta = torso_rigidbody.global_position - last_torso_position
	var torso_linear_velocity_delta = torso_linear_space_delta / delta
	var weapon_linear_displacement = torso_linear_velocity_delta - last_weapon_linear_displacement
	weapon_rigidbody.apply_central_impulse(weapon_linear_displacement * weapon_rigidbody.mass)
	last_weapon_linear_displacement = torso_linear_velocity_delta
	last_torso_position = torso_rigidbody.global_position
	# TODO apply inverse impulse to torso
	
	var torso_angular_space_delta = torso_rigidbody.global_basis.get_rotation_quaternion() * last_torso_rotation.inverse()
	var rotated_weapon_position = torso_angular_space_delta * last_weapon_position
	var weapon_angular_velocity_delta = (rotated_weapon_position - last_weapon_position) / delta
	var weapon_angular_displacement = weapon_angular_velocity_delta - last_weapon_angular_displacement
	weapon_rigidbody.apply_central_impulse(weapon_angular_displacement * weapon_rigidbody.mass)
	last_weapon_angular_displacement = weapon_angular_velocity_delta
	last_torso_rotation = torso_rigidbody.global_basis.get_rotation_quaternion()
	last_weapon_position = weapon_rigidbody.global_position - torso_rigidbody.global_position
	# TODO apply inverse impulse to torso
	
# ---
# Health
# ---

@export var health_indicator: MeshInstance3D
var max_health: float = 100.0
@export var current_health: float = max_health
var health_fraction: float:
	get:
		return current_health / max_health
var is_alive: bool:
	get:
		return current_health > 0
func change_health(health_delta: float) -> void:
	current_health = clamp(current_health + health_delta, 0, max_health)
	health_indicator.scale.x = health_fraction
	health_indicator.scale.z = health_fraction

# ---
# Weight
# ---

var body_weight: float:
	get:
		var total: float = 0.0
		total += torso_rigidbody.mass
		assert(total == 80.0)
		return total
var equipment_weight: float:
	get:
		var total: float = 0.0
		if weapon_rigidbody && is_weapon_nearby:
			total += weapon_rigidbody.mass
		return total
var total_weight: float:
	get:
		return body_weight + equipment_weight

# ---
# Weapon moves
# ---

# TODO make this better

var last_action_timestamp: int = 0
var was_there_recent_action: bool:
	get:
		return Time.get_ticks_msec() - last_action_timestamp < (1.0 / weapon_speed_scale) * 1000

func do_action(action_name: String) -> void:
	last_action_timestamp = Time.get_ticks_msec()
	commands.action = action_name

@onready var moveset: Node3D = load("res://demo2/weapons/longsword/LongswordMoveset.tscn").instantiate()

func action_physics_process(_delta: float) -> void:
	if !was_there_recent_action:
		commands.action = ""
	for action in moveset.get_children():
		if action.name != commands.action:
			continue
		var player_next: Player = action.get_node("Player")
		var torso_next: RigidBody3D = player_next.torso_rigidbody
		var weapon_next: RigidBody3D = player_next.find_child("Longsword")
		
		var target_position: Vector3
		if camera.lockon_target:
			target_position = camera.lockon_target.global_position
		else:
			var closest_target = camera.get_closest_target()
			if closest_target && closest_target.global_position.distance_to(torso_rigidbody.global_position) < 1.0:
				target_position = closest_target.position
			else:
				target_position = torso_rigidbody.global_position + (camera.yaw_basis * commands.movement.normalized() if commands.movement.length() > 0.1 else camera.yaw_basis * Vector3.FORWARD) * 2.0
		
		var action_basis = Basis.looking_at(target_position - torso_rigidbody.global_position);
		commands.torso_target_position = target_position + action_basis * torso_next.position
		commands.torso_target_rotation = action_basis.get_rotation_quaternion() * torso_next.basis.get_rotation_quaternion()
		commands.weapon_target_position = torso_next.basis.inverse() * (weapon_next.position - torso_next.position)
		commands.weapon_target_rotation = (torso_next.basis.inverse() * weapon_next.basis).get_rotation_quaternion()
		

#
#func positionin_distance(positioning: WeaponPositioning) -> float:
	#var position_distance = (torso_rigidbody.global_transform * positioning.position).distance_to(weapon_rigidbody.global_position) / 1.2
	#var rotation_distance = (weapon_rigidbody.global_basis.get_rotation_quaternion() * ((torso_rigidbody.global_transform * Transform3D(positioning.rotation)).basis.get_rotation_quaternion()).inverse()).get_angle() / PI
	#return position_distance * rotation_distance
#
#func get_closest(positionings: Array):
	#var closest: WeaponPositioning = positionings[0]
	#for positioning in positionings:
		#if positionin_distance(positioning) < positionin_distance(closest):
			#closest = positioning
	#return closest
#
