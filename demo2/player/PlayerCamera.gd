extends Node

var sensitivity: float = 2.0

var input_delta: Vector3 = Vector3.ZERO

const Player = preload("res://demo2/player/Player.gd")

@export var player: Player
@export var camera: Camera3D
@export var pivot: Node3D
@onready var pivot_offset: Vector3 = pivot.position;

# only during physics process
var yaw_basis: Basis:
	get:
		var gravity_direction: Vector3 = player.torso_rigidbody.get_gravity().normalized()
		if gravity_direction.length() == 0.0:
			gravity_direction = Vector3.UP
		var yaw: float = pivot.global_basis.get_euler().y
		return Basis(-gravity_direction, yaw)

func _ready() -> void:
	if player.is_remote_controlled_player:
		camera.current = true

func _physics_process(delta: float) -> void:

	# todo reenable
	#player.head_mesh.global_rotation = player.commands.camera_rotation.get_euler()

	pivot.rotation.y += input_delta.y * sensitivity * delta

	pivot.rotation.x += input_delta.x * sensitivity * delta
	pivot.rotation.x = clamp(pivot.rotation.x, -deg_to_rad(85), deg_to_rad(85))

	pivot.global_position = player.torso_rigidbody.global_position + pivot_offset

	if lockon_target:
		var look_rotation = Basis.looking_at(lockon_target.global_position - pivot.global_position, -player.torso_rigidbody.get_gravity().normalized()).get_euler()
		pivot.rotation.y = lerp_angle(pivot.rotation.y, look_rotation.y, sensitivity * delta)
		if lockon_target.position.distance_to(player.torso_rigidbody.global_position) > max_lockon_distance:
			lockon_target = null

var max_lockon_distance: float = 20.0
var lockon_target: Node3D
func lockon() -> void:
	if lockon_target:
		lockon_target = null
		return
	lockon_target = get_closest_target()
func get_closest_target():
	var targets = get_tree().get_nodes_in_group("lockon_target")
	var closest_target: Node3D
	var closest_distance: float = INF
	for target in targets:
		if target == player.torso_rigidbody:
			continue
		var distance = target.position.distance_to(player.torso_rigidbody.global_position)
		if distance > max_lockon_distance:
			continue
		if distance < closest_distance:
			closest_target = target
			closest_distance = distance
	return closest_target
