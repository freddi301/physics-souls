extends Node3D

const Humanoid = preload("res://demo2/humanoid/Humanoid.gd")
const Commands = preload("res://demo2/humanoid/Commands.gd")
const SlowMotion = preload("res://demo2/SlowMotion.gd")

func _ready() -> void:
	torso_ready()
	weapon_ready()
	assert(is_equal_approx(
		weapon_base_action_duration,
		torso_base_action_duration
	))
	body_mesh.set_surface_override_material(0, body_mesh.get_active_material(0).duplicate(true))

func _physics_process(delta: float) -> void:
	action_physics_process(delta)
	torso_physics_process(delta)
	joint_physics_process(delta)
	weapon_physics_process(delta)

# ---
# Commands
# ---

@export var commands: Commands

# ---
# Body parts
# ---

static var leg_length: float = 1.1
static var arm_length: float = 0.5

# ---
# Weapons
# ---

# TODO linear and angular speed, acceleration and force should be vector3 because the limits are not the same for every axis
static var weapon_speed_scale: float = (1.0 / 0.60) # helper to tweak gameplay speed, (1.0 / 0.75) means basic action should take 0.75 sec
#static var weapon_speed_scale: float = (1.0 / 1.0)
static var weapon_base_action_distance: float = 2.0 * arm_length
static var weapon_linear_speed: float = weapon_base_action_distance * weapon_speed_scale # should take 1 sec from left to right
static var weapon_angular_speed: float = deg_to_rad(90) * weapon_speed_scale # should take 1 sec doing a 90deg turn
#static var weapon_acceleration_scale: float = (1.0 / (1.0 / 60.0)) # (1.0 / delta) means goes to full speed in 1 frame
static var weapon_acceleration_scale: float = 1.0 / 0.1 # (1.0 / 0.2) means goes to full speed in 0.2 seconds
#static var weapon_acceleration_scale: float = 1.0 / 10.0
static var weapon_linear_acceleration: float = weapon_linear_speed * weapon_acceleration_scale
static var weapon_angular_acceleration: float = weapon_angular_speed * weapon_acceleration_scale
static var reference_weapon_mass: float = 2.0 # heavy longsword, so the force remains same for different weight weapons
static var weapon_linear_force: float = 2.0 * weapon_linear_acceleration * reference_weapon_mass
static var weapon_angular_force: float = 2.0 * weapon_angular_acceleration * reference_weapon_mass
#@onready var weapon_angular_force: float = 2.0 * AngularRotationController.get_max_angular_force( # TODO rescale on reference_weapon inertia
	#weapon_rigidbody.get_inverse_inertia_tensor().inverse(),
	#weapon_angular_acceleration
#)
	
static var weapon_base_action_duration: float = get_base_action_duration(
	weapon_linear_speed,
	weapon_linear_acceleration,
	weapon_base_action_distance
)

const LinearPositionController = preload("res://demo2/physics/LinearPositionController.gd")
const AngularRotationController = preload("res://demo2/physics/AngularRotationController.gd")

@export var weapon_rigidbody: RigidBody3D
@onready var weapon_linear_controller: LinearPositionController
@onready var weapon_angular_controller: AngularRotationController

var is_weapon_nearby: bool:
	get:
		return weapon_rigidbody.global_position.distance_to(torso_rigidbody.global_position) < 3.0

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
static var movement_base_action_distance = 1.0
static var movement_linear_speed: float = movement_base_action_distance * weapon_speed_scale
static var movement_linear_acceleration: float = movement_linear_speed * weapon_acceleration_scale
@onready var movement_linear_force: float =  2.0 * movement_linear_acceleration * body_weight
static var movement_angular_speed: float = weapon_angular_speed
static var movement_angular_acceleration: float = movement_angular_speed * weapon_acceleration_scale # TODO IMPORTANT max acceleration along gravity should be zero, i cant attract myself to the ground
@onready var movement_angular_force: float = 2.0 * movement_angular_acceleration * body_weight
#@onready var movement_angular_force: float = AngularRotationController.get_max_angular_force( # TODO rescale on body_weight or reference body shape
	#torso_rigidbody.get_inverse_inertia_tensor().inverse(),
	#movement_angular_acceleration
#)

static var torso_base_action_duration: float = get_base_action_duration(
	movement_linear_speed,
	movement_linear_acceleration,
	movement_base_action_distance
)

func torso_ready() -> void:
	
	assert(torso_rigidbody.center_of_mass.is_equal_approx(Vector3.ZERO))
	torso_rigidbody.add_to_group("lockon_target")
	commands.torso_target_position = torso_rigidbody.global_position
	commands.torso_target_rotation = torso_rigidbody.global_basis.get_rotation_quaternion()
	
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

	var target_ground = get_ground(commands.torso_target_position)
	if target_ground:
		var target_ground_distance = target_ground.contact_position.distance_to(commands.torso_target_position)
		var standing_offset = -gravity_direction * (leg_length * 0.99 - target_ground_distance)
		commands.torso_target_position += standing_offset
	
	torso_linear_controller.enabled = is_on_ground && is_alive
	torso_linear_controller.target_position = commands.torso_target_position
	torso_linear_controller.max_linear_velocity = Vector3.ONE * movement_linear_speed * (commands.movement_direction.length() if commands.action == "Walk" else 1.0)
	torso_linear_controller.max_linear_acceleration = movement_linear_acceleration
	torso_linear_controller.max_linear_force = movement_linear_force
	torso_linear_controller.braking = commands.action != "Walk"
	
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
	if !is_weapon_nearby || !is_alive:
		return
		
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

@export var body_mesh: MeshInstance3D

var max_health: float = 100.0
@export var current_health: float = max_health
var health_fraction: float:
	get:
		return current_health / max_health
var is_alive: bool:
	get:
		return current_health > 0
func change_health(health_delta: float) -> void:
	if (current_health + health_delta <= 0): SlowMotion.request()
	current_health = clamp(current_health + health_delta, 0, max_health)
	body_mesh.get_surface_override_material(0).next_pass.set_shader_parameter("strength", 1.0 - health_fraction);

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
# AI
# ---

@export var team: String = "" 

var current_target: Node3D

func get_closest_target() -> Node3D:
	var targets = get_tree().get_nodes_in_group("lockon_target")
	var closest_target: Node3D
	var closest_distance: float = INF
	for target in targets:
		if target == torso_rigidbody: continue
		if target.get_parent() is Humanoid:
			if !target.get_parent().is_alive: continue
			if team && target.get_parent().team == team: continue
		var distance = target.global_position.distance_to(torso_rigidbody.global_position)
		if distance < closest_distance:
			closest_target = target
			closest_distance = distance
	return closest_target
	
# ---
# Mesh animation
# ---

@export var head_look_at_modifier: LookAtModifier3D
func set_head_look_at_target(target: Node3D):
	if target:
		head_look_at_modifier.target_node = target.get_path()
	else:
		head_look_at_modifier.target_node = "void"

# ---
# Utils
# ---

static func get_base_action_duration(max_speed: float, acceleration: float, distance: float) -> float:
	var delta = 1.0 / Engine.physics_ticks_per_second
	var traveled = 0.0
	var speed = 0.0
	var duration = 0.0
	while speed < max_speed:
		speed += acceleration * delta
		traveled += speed * delta
		duration += delta
	var acceleration_distance = traveled
	var acceleration_time = duration
	assert(acceleration_distance * 2.0 < distance)
	return acceleration_time * 2.0 + distance / max_speed

# ---
# Weapon moves
# ---

# TODO make this better

@onready var moveset: Node3D = load("res://demo2/weapons/longsword/LongswordMoveset.tscn").instantiate()

var current_action_target: Node3D

func do_action(action_name: String, target: Node3D):
	
	var avoid_zero = torso_rigidbody.global_basis * Vector3.FORWARD * 0.001
	
	current_action_target = target

	for action in moveset.get_children():
		if action.name != action_name:
			continue
		var humanoid_next: Humanoid = action.get_node("Humanoid")
		var torso_next: RigidBody3D = humanoid_next.torso_rigidbody
		var weapon_next: RigidBody3D = humanoid_next.weapon_rigidbody
		
		var target_position = target.global_position
		var up = -torso_rigidbody.get_gravity().normalized()
		var dir = (target_position - torso_rigidbody.global_position - commands.movement_direction + avoid_zero).normalized();
		var action_basis = Basis.looking_at(dir - up * dir.dot(up));
		
		commands.action = action_name
		commands.torso_target_position = torso_rigidbody.global_position + commands.movement_direction # action_basis * torso_next.position
		commands.torso_target_rotation = action_basis.get_rotation_quaternion() * torso_next.basis.get_rotation_quaternion()
		commands.weapon_target_position = torso_next.basis.inverse() * (weapon_next.position - torso_next.position)
		commands.weapon_target_rotation = (torso_next.basis.inverse() * weapon_next.basis).get_rotation_quaternion()

func action_physics_process(_delta: float) -> void:
	
	var avoid_zero = torso_rigidbody.global_basis * Vector3.FORWARD * 0.001
	
	if !current_action_target:
		return

	for action in moveset.get_children():
		if action.name != commands.action:
			continue
		var humanoid_next: Humanoid = action.get_node("Humanoid")
		var torso_next: RigidBody3D = humanoid_next.torso_rigidbody
		var weapon_next: RigidBody3D = humanoid_next.weapon_rigidbody
		
		var target_position = current_action_target.global_position
		var up = -torso_rigidbody.get_gravity().normalized()
		var dir = (target_position - torso_rigidbody.global_position + avoid_zero).normalized();
		var action_basis = Basis.looking_at(dir - up * dir.dot(up));
		
		commands.torso_target_rotation = action_basis.get_rotation_quaternion() * torso_next.basis.get_rotation_quaternion()
		commands.weapon_target_position = torso_next.basis.inverse() * (weapon_next.position - torso_next.position)
		commands.weapon_target_rotation = (torso_next.basis.inverse() * weapon_next.basis).get_rotation_quaternion()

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
