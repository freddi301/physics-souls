extends Node3D

@export var body_rigidbody : RigidBody3D;

class PlayerInputDevice:
	var movement_direction = Vector2.ZERO

var main_player_input = PlayerInputDevice.new()

func _input(event: InputEvent) -> void:
	for device_id in Input.get_connected_joypads():
		var x = Input.get_joy_axis(device_id, JOY_AXIS_LEFT_X)
		var y = Input.get_joy_axis(device_id, JOY_AXIS_LEFT_Y)
		var axis = Vector2(x, y)
		main_player_input.movement_direction = axis
		break

func _physics_process(delta: float) -> void:

	# Maximum sustainable running power in watts
	var max_running_power = 448.0  # W

	# Get movement input from stick
	var movement_input_direction = Vector3(
		main_player_input.movement_direction.x,
		0,
		main_player_input.movement_direction.y
	)

	# Transform input to world relative to player facing
	var forward_vector = -body_rigidbody.global_transform.basis.z
	var right_vector = body_rigidbody.global_transform.basis.x
	var movement_direction_world = forward_vector * -movement_input_direction.z + right_vector * movement_input_direction.x

	# Project current velocity onto desired movement direction
	var current_velocity_in_direction = body_rigidbody.linear_velocity.dot(movement_direction_world)

	# Calculate power-limited force (F = P / v)
	var power_limited_force = min(
		max_running_power,
		abs(max_running_power / current_velocity_in_direction)
	)

	# Apply the force along the movement direction
	body_rigidbody.apply_central_force(movement_direction_world * power_limited_force)

	print(body_rigidbody.linear_velocity.length())
