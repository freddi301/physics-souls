extends Camera3D

@export var postprocess_mesh: MeshInstance3D
var target_camera: Camera3D

func _physics_process(_delta: float) -> void:
	if target_camera != null:
		global_transform = target_camera.global_transform
		fov = target_camera.fov
		near = target_camera.near
		far = target_camera.far
	if current:
		postprocess_mesh.show()
	else:
		postprocess_mesh.hide()
