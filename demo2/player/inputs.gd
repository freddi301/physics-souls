extends Node

const Player = preload("res://demo2/player/Player.gd")
const Commands = preload("res://demo2/player/Commands.gd")

@export var player: Player

var movement_displacement: float = 1.0

func _input(event: InputEvent) -> void:
	
	var device_index = 0
	for device_id in Input.get_connected_joypads():
		device_index += 1
		var is_splitscreen_player = player.name == "Local_" + str(device_index)
		if player.is_remote_controlled_player || is_splitscreen_player:
			handle_joypad(device_id)
			
	if player.is_remote_controlled_player || player.name == "Local_1":
		if event is InputEventKey: # so it does not override joypad
			handle_keyboard_rotation()
			if event.is_pressed() && !event.is_echo():
				handle_keyboard_movement()
				handle_keyboard_weapon()
				handle_keyboard_weapon_movement_debug()
				
func handle_keyboard_movement() -> void:
	
	var movement_vector = Vector3.ZERO
	if Input.is_key_pressed(KEY_W):
		movement_vector.z -= 1
	if Input.is_key_pressed(KEY_S):
		movement_vector.z += 1
	if Input.is_key_pressed(KEY_A):
		movement_vector.x -= 1
	if Input.is_key_pressed(KEY_D):
		movement_vector.x += 1
	var movement_magnitude = 0.0
	if Input.is_key_pressed(KEY_SHIFT):
		movement_magnitude = 1.0
	if Input.is_key_pressed(KEY_CTRL):
		movement_magnitude = 0.5
	if movement_magnitude > 0.0:
		player.commands.torso_target_position = player.torso_rigidbody.global_position + player.commands.camera_rotation * movement_vector.normalized() * movement_magnitude * movement_displacement 
	if Input.is_key_pressed(KEY_SHIFT) && Input.is_key_pressed(KEY_CTRL):
		player.commands.torso_target_rotation = player.commands.camera_rotation

func handle_keyboard_rotation() -> void:
	
	var camera_vector = Vector3.ZERO
	if Input.is_key_pressed(KEY_Q):
		camera_vector.y += 1
	if Input.is_key_pressed(KEY_E):
		camera_vector.y -= 1
	if Input.is_key_pressed(KEY_R):
		camera_vector.x += 1
	if Input.is_key_pressed(KEY_F):
		camera_vector.x -= 1
	player.camera.input_delta = camera_vector
		
func handle_keyboard_weapon() -> void:
	if Input.is_key_pressed(KEY_G):
		player.do_action("Start")
	if Input.is_key_pressed(KEY_V):
		player.do_action("End")

func handle_joypad(device_id) -> void:

	var movement_x = Input.get_joy_axis(device_id, JOY_AXIS_LEFT_X)
	var movement_z = Input.get_joy_axis(device_id, JOY_AXIS_LEFT_Y)
	if Input.is_joy_button_pressed(device_id, JOY_BUTTON_LEFT_STICK):
		player.commands.torso_target_position = player.torso_rigidbody.global_position + player.commands.camera_rotation * Vector3(movement_x, 0, movement_z) * movement_displacement
	
	var camera_y = Input.get_joy_axis(device_id, JOY_AXIS_RIGHT_X)
	var camera_x = Input.get_joy_axis(device_id, JOY_AXIS_RIGHT_Y)
	player.camera.input_delta = Vector3(-camera_x, -camera_y, 0)
	if Input.is_joy_button_pressed(device_id, JOY_BUTTON_RIGHT_STICK):
		player.commands.torso_target_rotation = player.commands.camera_rotation
	
	if Input.is_joy_button_pressed(device_id, JOY_BUTTON_B):
		player.do_action("Start")
	if Input.is_joy_button_pressed(device_id, JOY_BUTTON_X):
		player.do_action("End")

# O< U> Y^ Hv
func handle_keyboard_weapon_movement_debug() -> void:

	if Input.is_key_pressed(KEY_K) && Input.is_key_pressed(KEY_L):
		player.commands.weapon_target_position = Vector3(0.4, 0.4, -0.3)
	elif Input.is_key_pressed(KEY_K) && Input.is_key_pressed(KEY_J):
		player.commands.weapon_target_position = Vector3(-0.4, 0.4, -0.3)
	elif Input.is_key_pressed(KEY_K):
		player.commands.weapon_target_position = Vector3(0, 0.8, -0.3)
	elif Input.is_key_pressed(KEY_I):
		player.commands.weapon_target_position = Vector3(0, -0.1, -0.3)
	elif Input.is_key_pressed(KEY_J):
		player.commands.weapon_target_position = Vector3(-0.6, 0, -0.3)
	elif Input.is_key_pressed(KEY_L):
		player.commands.weapon_target_position = Vector3(0.6, 0, -0.3)
	
	if Input.is_key_pressed(KEY_Y) && Input.is_key_pressed(KEY_O) && Input.is_key_pressed(KEY_U):
		player.commands.weapon_target_rotation = Quaternion(Vector3(1,0,0), deg_to_rad(45))
	elif Input.is_key_pressed(KEY_H) && Input.is_key_pressed(KEY_O) && Input.is_key_pressed(KEY_U):
		player.commands.weapon_target_rotation = Quaternion(Vector3(-1,0,0), deg_to_rad(45))
	elif Input.is_key_pressed(KEY_O) && Input.is_key_pressed(KEY_U):
		player.commands.weapon_target_rotation = Quaternion(Vector3(0,0,1), deg_to_rad(0))
	elif Input.is_key_pressed(KEY_Y) && Input.is_key_pressed(KEY_O):
		player.commands.weapon_target_rotation = Quaternion(Vector3(1,-1,0).normalized(), deg_to_rad(85))
	elif Input.is_key_pressed(KEY_Y) && Input.is_key_pressed(KEY_U):
		player.commands.weapon_target_rotation = Quaternion(Vector3(1,1,0).normalized(), deg_to_rad(85))
	elif Input.is_key_pressed(KEY_H) && Input.is_key_pressed(KEY_O):
		player.commands.weapon_target_rotation = Quaternion(Vector3(-1,-1,0).normalized(), deg_to_rad(85))
	elif Input.is_key_pressed(KEY_H) && Input.is_key_pressed(KEY_U):
		player.commands.weapon_target_rotation = Quaternion(Vector3(-1,1,0).normalized(), deg_to_rad(85))
	elif Input.is_key_pressed(KEY_O):
		player.commands.weapon_target_rotation = Quaternion(Vector3(0,-1,0), deg_to_rad(85))
	elif Input.is_key_pressed(KEY_U):
		player.commands.weapon_target_rotation = Quaternion(Vector3(0,1,0), deg_to_rad(85))
	elif Input.is_key_pressed(KEY_Y):
		player.commands.weapon_target_rotation = Quaternion(Vector3(1,0,0), deg_to_rad(85))
	elif Input.is_key_pressed(KEY_H):
		player.commands.weapon_target_rotation = Quaternion(Vector3(0,0,1), deg_to_rad(0))
