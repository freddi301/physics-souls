@tool
extends Node3D

@export var remove_self = true;

func _ready():
	if !Engine.is_editor_hint():
		visible = false
		if remove_self:
			queue_free()
