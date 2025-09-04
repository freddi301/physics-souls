extends Node

const PlayerClass = preload("res://demo2/player/player.gd")
const Commands = preload("res://demo2/player/commands.gd")

@export var player: PlayerClass

func _input(event: InputEvent) -> void:
	
	var device_index = 0
	for device_id in Input.get_connected_joypads():
		device_index += 1
		var is_splitscreen_player = player.name == "Local_" + str(device_index)
		if player.is_remote_controlled_player || is_splitscreen_player:
			handle_joypad(device_id)
			
	if player.is_remote_controlled_player || player.name == "Local_1":
		if event is InputEventKey: # so it does not override joypad
			handle_keyboard_movement()
			handle_keyboard_rotation()
			if event.is_pressed():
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
		var movement_magnitude = 1.0
		if Input.is_key_pressed(KEY_SHIFT):
			movement_magnitude = 0.5
		if Input.is_key_pressed(KEY_CTRL):
			movement_magnitude = 0.1
		player.commands.movement = player.get_camera_yaw_basis() * movement_vector.normalized() * movement_magnitude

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
		player.camera_input = camera_vector
		
func handle_keyboard_weapon() -> void:
	if Input.is_key_pressed(KEY_G):
		player.commands.attack = Commands.Attack.Square
		player.commands.attack_stage = 0

func handle_joypad(device_id) -> void:
	
	var x = Input.get_joy_axis(device_id, JOY_AXIS_LEFT_X)
	var z = Input.get_joy_axis(device_id, JOY_AXIS_LEFT_Y)
	player.commands.movement = player.get_camera_yaw_basis() * Vector3(x, 0, z)
	
	var camera_y = Input.get_joy_axis(device_id, JOY_AXIS_RIGHT_X)
	var camera_x = Input.get_joy_axis(device_id, JOY_AXIS_RIGHT_Y)
	player.camera_input = Vector3(-camera_x, -camera_y, 0)
	
	if Input.is_joy_button_pressed(device_id, JOY_BUTTON_A):
		player.commands.attack = Commands.Attack.Square
		player.commands.attack_stage = 0

# O< U> Y^ Hv
func handle_keyboard_weapon_movement_debug() -> void:

	if Input.is_key_pressed(KEY_K) && Input.is_key_pressed(KEY_L):
		player.commands.weapon_position = Vector3(0.4, 0.4, -0.3)
	elif Input.is_key_pressed(KEY_K) && Input.is_key_pressed(KEY_J):
		player.commands.weapon_position = Vector3(-0.4, 0.4, -0.3)
	elif Input.is_key_pressed(KEY_K):
		player.commands.weapon_position = Vector3(0, 0.8, -0.3)
	elif Input.is_key_pressed(KEY_I):
		player.commands.weapon_position = Vector3(0, -0.1, -0.3)
	elif Input.is_key_pressed(KEY_J):
		player.commands.weapon_position = Vector3(-0.6, 0, -0.3)
	elif Input.is_key_pressed(KEY_L):
		player.commands.weapon_position = Vector3(0.6, 0, -0.3)
	
	if Input.is_key_pressed(KEY_Y) && Input.is_key_pressed(KEY_O) && Input.is_key_pressed(KEY_U):
		player.commands.weapon_rotation = Quaternion(Vector3(1,0,0), deg_to_rad(45))
	elif Input.is_key_pressed(KEY_H) && Input.is_key_pressed(KEY_O) && Input.is_key_pressed(KEY_U):
		player.commands.weapon_rotation = Quaternion(Vector3(-1,0,0), deg_to_rad(45))
	elif Input.is_key_pressed(KEY_O) && Input.is_key_pressed(KEY_U):
		player.commands.weapon_rotation = Quaternion(Vector3(0,0,1), deg_to_rad(0))
	elif Input.is_key_pressed(KEY_Y) && Input.is_key_pressed(KEY_O):
		player.commands.weapon_rotation = Quaternion(Vector3(1,-1,0).normalized(), deg_to_rad(85))
	elif Input.is_key_pressed(KEY_Y) && Input.is_key_pressed(KEY_U):
		player.commands.weapon_rotation = Quaternion(Vector3(1,1,0).normalized(), deg_to_rad(85))
	elif Input.is_key_pressed(KEY_H) && Input.is_key_pressed(KEY_O):
		player.commands.weapon_rotation = Quaternion(Vector3(-1,-1,0).normalized(), deg_to_rad(85))
	elif Input.is_key_pressed(KEY_H) && Input.is_key_pressed(KEY_U):
		player.commands.weapon_rotation = Quaternion(Vector3(-1,1,0).normalized(), deg_to_rad(85))
	elif Input.is_key_pressed(KEY_O):
		player.commands.weapon_rotation = Quaternion(Vector3(0,-1,0), deg_to_rad(85))
	elif Input.is_key_pressed(KEY_U):
		player.commands.weapon_rotation = Quaternion(Vector3(0,1,0), deg_to_rad(85))
	elif Input.is_key_pressed(KEY_Y):
		player.commands.weapon_rotation = Quaternion(Vector3(1,0,0), deg_to_rad(85))
	elif Input.is_key_pressed(KEY_H):
		player.commands.weapon_rotation = Quaternion(Vector3(0,0,1), deg_to_rad(0))
