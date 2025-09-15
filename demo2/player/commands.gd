extends Node

const Player = preload("res://demo2/player/Player.gd")

@export var player: Player

var camera_rotation: Quaternion = Quaternion.IDENTITY # world
var movement: Vector3 # relative to camera and torso magnitude 0.0 - 1.0
var action: String
var torso_target_position: Vector3 # world
var torso_target_rotation: Quaternion # world
var weapon_target_position: Vector3 = Vector3.FORWARD * 0.5 # relative to torso
var weapon_target_rotation: Quaternion = Quaternion.IDENTITY # relative to torso

func _ready() -> void:
	if player.is_remote_controlled_player:
		set_multiplayer_authority(multiplayer.get_unique_id())

func _physics_process(_delta: float) -> void:
	if player.is_remote_controlled_player || player.is_splitscreen_player:
		camera_rotation = player.camera.yaw_basis.get_rotation_quaternion()
