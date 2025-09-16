extends Node

const Player = preload("res://demo2/player/Player.gd")

@export var player: Player

var movement_displacement: float = 1.0

func _input(event: InputEvent) -> void:
	
	var device_index = 0
	for device_id in Input.get_connected_joypads():
		device_index += 1
		var is_splitscreen_player = player.name == "Local_" + str(device_index)
		if player.is_remote_controlled_player || is_splitscreen_player:
			handle_joypad(device_id, event)
			
	if player.is_remote_controlled_player || player.name == "Local_1":
		if event is InputEventKey: # so it does not override joypad
			handle_keyboard_rotation()
			handle_keyboard_movement(event)
			handle_keyboard_weapon(event)
			handle_keyboard_weapon_movement_debug(event)
				
func handle_keyboard_movement(event: InputEvent) -> void:
	
	if event.is_pressed() && !event.is_echo():
	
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
		player.humanoid.commands.movement_direction = player.camera.yaw_basis * Vector3(movement_vector.x, 0.0, movement_vector.z).normalized() * movement_magnitude

	if !(Input.is_key_pressed(KEY_W) || Input.is_key_pressed(KEY_A) || Input.is_key_pressed(KEY_S) || Input.is_key_pressed(KEY_D)):
		player.humanoid.commands.movement_direction = Vector3.ZERO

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

	if Input.is_key_pressed(KEY_SHIFT) && Input.is_key_pressed(KEY_CTRL):
		player.camera.lockon()
		pass
		
func handle_keyboard_weapon(event: InputEvent) -> void:
	
	if !(event.is_pressed() && !event.is_echo()):
		return
	
	if Input.is_key_pressed(KEY_G):
		player.do_action("Triangle")
	if Input.is_key_pressed(KEY_V):
		player.do_action("Square")
	if Input.is_key_pressed(KEY_B):
		player.do_action("Circle")
	if Input.is_key_pressed(KEY_C):
		player.do_action("Cross")

func handle_joypad(device_id, event: InputEvent) -> void:

	var movement_x = Input.get_joy_axis(device_id, JOY_AXIS_LEFT_X)
	var movement_z = Input.get_joy_axis(device_id, JOY_AXIS_LEFT_Y)
	player.humanoid.commands.movement_direction = player.camera.yaw_basis * Vector3(movement_x, 0.0, movement_z)
	
	var camera_y = Input.get_joy_axis(device_id, JOY_AXIS_RIGHT_X)
	var camera_x = Input.get_joy_axis(device_id, JOY_AXIS_RIGHT_Y)
	player.camera.input_delta = Vector3(-camera_x, -camera_y, 0)

	if event.is_pressed() && !event.is_echo():

		if Input.is_joy_button_pressed(device_id, JOY_BUTTON_RIGHT_STICK):
			player.camera.lockon()
		
		if event is InputEventJoypadButton:
			if Input.is_joy_button_pressed(device_id, JOY_BUTTON_B):
				player.do_action("Circle")
			if Input.is_joy_button_pressed(device_id, JOY_BUTTON_X):
				player.do_action("Square")
			if Input.is_joy_button_pressed(device_id, JOY_BUTTON_A):
				player.do_action("Cross")
			if Input.is_joy_button_pressed(device_id, JOY_BUTTON_Y):
				player.do_action("Triangle")

# O< U> Y^ Hv
func handle_keyboard_weapon_movement_debug(event: InputEvent) -> void:

	if !(event.is_pressed() && !event.is_echo()):
		return
		
	if Input.is_key_pressed(KEY_K) && Input.is_key_pressed(KEY_L):
		player.humanoid.commands.weapon_target_position = Vector3(0.4, 0.4, -0.3)
	elif Input.is_key_pressed(KEY_K) && Input.is_key_pressed(KEY_J):
		player.humanoid.commands.weapon_target_position = Vector3(-0.4, 0.4, -0.3)
	elif Input.is_key_pressed(KEY_K):
		player.humanoid.commands.weapon_target_position = Vector3(0, 0.8, -0.3)
	elif Input.is_key_pressed(KEY_I):
		player.humanoid.commands.weapon_target_position = Vector3(0, -0.1, -0.3)
	elif Input.is_key_pressed(KEY_J):
		player.humanoid.commands.weapon_target_position = Vector3(-0.6, 0, -0.3)
	elif Input.is_key_pressed(KEY_L):
		player.humanoid.commands.weapon_target_position = Vector3(0.6, 0, -0.3)
	
	if Input.is_key_pressed(KEY_Y) && Input.is_key_pressed(KEY_O) && Input.is_key_pressed(KEY_U):
		player.humanoid.commands.weapon_target_rotation = Quaternion(Vector3(1, 0, 0), deg_to_rad(45))
	elif Input.is_key_pressed(KEY_H) && Input.is_key_pressed(KEY_O) && Input.is_key_pressed(KEY_U):
		player.humanoid.commands.weapon_target_rotation = Quaternion(Vector3(-1, 0, 0), deg_to_rad(45))
	elif Input.is_key_pressed(KEY_O) && Input.is_key_pressed(KEY_U):
		player.humanoid.commands.weapon_target_rotation = Quaternion(Vector3(0, 0, 1), deg_to_rad(0))
	elif Input.is_key_pressed(KEY_Y) && Input.is_key_pressed(KEY_O):
		player.humanoid.commands.weapon_target_rotation = Quaternion(Vector3(1, -1, 0).normalized(), deg_to_rad(85))
	elif Input.is_key_pressed(KEY_Y) && Input.is_key_pressed(KEY_U):
		player.humanoid.commands.weapon_target_rotation = Quaternion(Vector3(1, 1, 0).normalized(), deg_to_rad(85))
	elif Input.is_key_pressed(KEY_H) && Input.is_key_pressed(KEY_O):
		player.humanoid.commands.weapon_target_rotation = Quaternion(Vector3(-1, -1, 0).normalized(), deg_to_rad(85))
	elif Input.is_key_pressed(KEY_H) && Input.is_key_pressed(KEY_U):
		player.humanoid.commands.weapon_target_rotation = Quaternion(Vector3(-1, 1, 0).normalized(), deg_to_rad(85))
	elif Input.is_key_pressed(KEY_O):
		player.humanoid.commands.weapon_target_rotation = Quaternion(Vector3(0, -1, 0), deg_to_rad(85))
	elif Input.is_key_pressed(KEY_U):
		player.humanoid.commands.weapon_target_rotation = Quaternion(Vector3(0, 1, 0), deg_to_rad(85))
	elif Input.is_key_pressed(KEY_Y):
		player.humanoid.commands.weapon_target_rotation = Quaternion(Vector3(1, 0, 0), deg_to_rad(85))
	elif Input.is_key_pressed(KEY_H):
		player.humanoid.commands.weapon_target_rotation = Quaternion(Vector3(0, 0, 1), deg_to_rad(0))
