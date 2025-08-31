extends Node

const MyPlayer = preload("res://demo2/player/player.gd")

@export var movement: Vector3

func _input(event: InputEvent) -> void:
	
	var player : MyPlayer = get_node("..")
	
	if player.name != "Player_" + str(multiplayer.get_unique_id()):
		return
		
	var yaw = player.camera_pivot.global_transform.basis.get_euler().y
	var yaw_basis = Basis(Vector3.UP, yaw)
	
	for device_id in Input.get_connected_joypads():
		
		var x = Input.get_joy_axis(device_id, JOY_AXIS_LEFT_X)
		var z = Input.get_joy_axis(device_id, JOY_AXIS_LEFT_Y)
		movement = yaw_basis * Vector3(x, 0, z)
		
		var camera_y = Input.get_joy_axis(device_id, JOY_AXIS_RIGHT_X)
		var camera_x = Input.get_joy_axis(device_id, JOY_AXIS_RIGHT_Y)
		player.player_input_camera = Vector3(-camera_x, -camera_y, 0)
		break
		
	if event is InputEventKey:
		var key_vector = Vector3.ZERO
		if Input.is_key_pressed(KEY_W):
			key_vector.z -= 1
		if Input.is_key_pressed(KEY_S):
			key_vector.z += 1
		if Input.is_key_pressed(KEY_A):
			key_vector.x -= 1
		if Input.is_key_pressed(KEY_D):
			key_vector.x += 1
		var magnitude = 0.5
		if Input.is_key_pressed(KEY_SHIFT):
			magnitude = 1.0
		if Input.is_key_pressed(KEY_CTRL):
			magnitude = 0.2
		movement = yaw_basis * key_vector.normalized() * magnitude
		
		var key_camera_vector = Vector3.ZERO
		if Input.is_key_pressed(KEY_Q):
			key_camera_vector.y += 1
		if Input.is_key_pressed(KEY_E):
			key_camera_vector.y -= 1
		player.player_input_camera = key_camera_vector
