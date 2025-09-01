extends Camera3D

var target_camera: Camera3D

func _process(delta: float) -> void:
	if target_camera != null:
		global_transform = target_camera.global_transform
