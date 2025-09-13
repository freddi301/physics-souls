extends MeshInstance3D

func _process(delta: float) -> void:
	assert(material_override is ShaderMaterial);
	var screen_size: Vector2 = get_viewport().get_visible_rect().size
	(material_override as ShaderMaterial).set_shader_parameter("screen_size", screen_size)
