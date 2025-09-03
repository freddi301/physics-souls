extends Node

const PlayerClass = preload("res://demo2/player/player.gd")

@export var player: PlayerClass

func _input(event: InputEvent) -> void:
	
	var is_local_player = player.name == "Remote_" + str(multiplayer.get_unique_id())
	
	var device_index = 0
	for device_id in Input.get_connected_joypads():
		device_index += 1
		var is_splitscreen_player = player.name == "Local_" + str(device_index)
		if is_local_player || is_splitscreen_player:
			handle_joypad(device_id)
			
	if is_local_player || player.name == "Local_1":
		if event is InputEventKey: # so it does not override joypad
			handle_keyboard()
				
func handle_keyboard() -> void:

		var movement_vector = Vector3.ZERO
		if Input.is_key_pressed(KEY_W):
			movement_vector.z -= 1
		if Input.is_key_pressed(KEY_S):
			movement_vector.z += 1
		if Input.is_key_pressed(KEY_A):
			movement_vector.x -= 1
		if Input.is_key_pressed(KEY_D):
			movement_vector.x += 1
		var movement_magnitude = 0.5
		if Input.is_key_pressed(KEY_SHIFT):
			movement_magnitude = 1.0
		if Input.is_key_pressed(KEY_CTRL):
			movement_magnitude = 0.2
		player.commands.movement = movement_vector.normalized() * movement_magnitude
		
		var camera_vector = Vector3.ZERO
		if Input.is_key_pressed(KEY_Q):
			camera_vector.y += 1
		if Input.is_key_pressed(KEY_E):
			camera_vector.y -= 1
		if Input.is_key_pressed(KEY_R):
			camera_vector.x += 1
		if Input.is_key_pressed(KEY_F):
			camera_vector.x -= 1
		player.commands.camera = camera_vector

func handle_joypad(device_id) -> void:
	
	var x = Input.get_joy_axis(device_id, JOY_AXIS_LEFT_X)
	var z = Input.get_joy_axis(device_id, JOY_AXIS_LEFT_Y)
	player.commands.movement = Vector3(x, 0, z)
	
	var camera_y = Input.get_joy_axis(device_id, JOY_AXIS_RIGHT_X)
	var camera_x = Input.get_joy_axis(device_id, JOY_AXIS_RIGHT_Y)
	player.commands.camera = Vector3(-camera_x, -camera_y, 0)
