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

	player.head_mesh.global_rotation = player.commands.camera_rotation.get_euler()

	pivot.rotation.y += input_delta.y * sensitivity * delta

	# for now disabled because it glithes weapon moves
	# var reference_yaw: float = player.torso_rigidbody.global_transform.basis.get_euler().y
	# var relative_yaw: float = wrapf(pivot.rotation.y - reference_yaw, -PI, PI)
	# relative_yaw = clamp(relative_yaw, -deg_to_rad(175), deg_to_rad(175))
	# pivot.rotation.y = reference_yaw + relative_yaw

	pivot.rotation.x += input_delta.x * sensitivity * delta
	pivot.rotation.x = clamp(pivot.rotation.x, -deg_to_rad(85), deg_to_rad(85))

	pivot.global_position = player.torso_rigidbody.global_position + pivot_offset
