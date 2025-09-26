extends Node3D

const Humanoid = preload("res://demo2/humanoid/Humanoid.gd")

@export var humanoid: Humanoid
@export var team: String:
	get: return humanoid.team
	set(value): humanoid.team = value
