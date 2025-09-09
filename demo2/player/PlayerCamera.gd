extends Node

var sensitivity: float = 2.0

var input_delta: Vector3 = Vector3.ZERO

const Player = preload("res://demo2/player/Player.gd")

@export var player: Player
@onready var camera: Camera3D = %Camera3D
@onready var pivot: Node3D = %CameraPivot
@onready var pivot_offset: Vector3 = pivot.position;

# only during physics process
var yaw_basis: Basis:
	get:
		var gravity_direction = player.torso_rigidbody.get_gravity().normalized()
		if gravity_direction.length() == 0.0:
			gravity_direction = Vector3.UP
		var yaw = pivot.global_basis.get_euler().y
		return Basis(-gravity_direction, yaw)

func _ready() -> void:
	if player.is_remote_controlled_player:
		camera.current = true

func _physics_process(delta: float) -> void:
	pivot.rotation.y += input_delta.y * sensitivity * delta
	pivot.rotation.x += input_delta.x * sensitivity * delta
	pivot.rotation.x = clamp(pivot.rotation.x, -deg_to_rad(85), deg_to_rad(85))
	pivot.global_position = player.torso_rigidbody.global_position + pivot_offset
