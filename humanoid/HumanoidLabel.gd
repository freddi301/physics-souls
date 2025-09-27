@tool
extends Label3D

@export var humanoid: Node3D

func _ready() -> void:
	text = humanoid.name

func _enter_tree() -> void:
	text = humanoid.name
