extends Node

var sensitivity: float = 3.0

var input_delta: Vector3 = Vector3.ZERO

const Player = preload("res://player/Player.gd")
const Humanoid = preload("res://humanoid/Humanoid.gd")

@export var player: Player
@export var camera: Camera3D
@export var pivot: Node3D
@onready var pivot_offset: Vector3 = pivot.position;

# only during physics process
var yaw_basis: Basis:
	get:
		var gravity_direction: Vector3 = player.humanoid.torso_rigidbody.get_gravity().normalized()
		if gravity_direction.length() == 0.0:
			gravity_direction = Vector3.UP
		var yaw: float = pivot.global_basis.get_euler().y
		return Basis(-gravity_direction, yaw)

func _ready() -> void:
	
	if player.is_remote_controlled_player:
		camera.current = true

func _physics_process(delta: float) -> void:
	
	# TODO rotate camera slightly in the direction of the player is walking in

	pivot.rotation.y += input_delta.y * sensitivity * delta / Engine.time_scale

# TODO reenable
	#pivot.rotation.x += clamp(input_delta.x, 0.4, 0.9) * 2.0 * sensitivity * 0.3 * delta / Engine.time_scale
	#pivot.rotation.x = clamp(pivot.rotation.x, -deg_to_rad(85), deg_to_rad(85))

	pivot.global_position = player.humanoid.torso_rigidbody.global_position + pivot_offset

	if lockon_target:
		
		var gravity_direction = player.humanoid.torso_rigidbody.get_gravity().normalized();
		var look_rotation = Basis.looking_at(lockon_target.global_position - pivot.global_position, -gravity_direction).get_rotation_quaternion()
		var target_rotation = Quaternion.from_euler(Vector3(0.0, deg_to_rad(25.0), 0.0)) * look_rotation
		pivot.rotation.y = lerp_angle(pivot.rotation.y, target_rotation.get_euler().y, sensitivity * delta / Engine.time_scale)
			
		if (
			lockon_target && lockon_target.position.distance_to(player.humanoid.torso_rigidbody.global_position) > max_lockon_distance ||
			lockon_target && lockon_target.get_parent() is Humanoid && !lockon_target.get_parent().is_alive
		):
			lockon_target = null
			lockon()
			
# TODO auto lock on on new targets once close enough
# keep track of a toggle, only player can switch it
# toggle on means keep locking on new targets
# toggle off means do not automatically cok on targets

var max_lockon_distance: float = 20.0
var lockon_target: Node3D
func lockon() -> void:
	pivot.rotation.x = 0.0
	if lockon_target:
		lockon_target = null
		return
	var closest_target = player.humanoid.get_closest_target()
	if closest_target && player.humanoid.torso_rigidbody.global_position.distance_to(closest_target.global_position) < max_lockon_distance:
		lockon_target = closest_target
