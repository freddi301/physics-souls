extends Node

@export var movement: Vector3 = Vector3.ZERO # world
@export var rotation: Quaternion = Quaternion.IDENTITY # world
@export var weapon_position: Vector3 = Vector3.FORWARD * 0.5
@export var weapon_direction: Quaternion = Quaternion(Vector3.RIGHT, deg_to_rad(-90))
