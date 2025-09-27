extends Node

var action: String
var movement_direction: Vector3 # world 0.0 - 1.0
var camera_rotation: Quaternion = Quaternion.IDENTITY # world
var torso_target_position: Vector3 # world
var torso_target_rotation: Quaternion # world
var weapon_target_position: Vector3 = Vector3.FORWARD * 0.5 # relative to torso
var weapon_target_rotation: Quaternion = Quaternion.IDENTITY # relative to torso
