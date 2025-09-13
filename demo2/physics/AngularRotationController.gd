extends Node

const MathUtils = preload("res://demo2/utils/MathUtils.gd")
const StoppingSpeed = preload("res://demo2/physics/Stopping.gd")

@export var rigidbody: RigidBody3D
@export var target_rotation: Quaternion
@export var max_angular_speed: float = deg_to_rad(180) * 1.0
@export var max_angular_acceleration: float = deg_to_rad(180) * 100.0
@export var max_angular_force: float = deg_to_rad(180) * 100.0
@export var enabled: bool = true

@onready var expected_angular_velocity = rigidbody.angular_velocity

# TODO remove this temporary hack
func _physics_process(_delta: float) -> void:
	
	var current_rotation: Quaternion = rigidbody.global_transform.basis.get_rotation_quaternion()
	var delta_quaternion: Quaternion = target_rotation * current_rotation.inverse()
	var angle = delta_quaternion.get_angle()
	var axis = delta_quaternion.get_axis()
	if angle > PI:
		angle -= TAU
	if abs(angle) < 0.001:
		return
	var torque: Vector3 = axis * min(angle * 5.0, max_angular_acceleration) * rigidbody.mass
	torque -= rigidbody.angular_velocity * rigidbody.mass * (PI - angle)
	rigidbody.apply_torque(torque)


func _physics_process_to_refactor(delta: float) -> void:
	
	assert(rigidbody is RigidBody3D)
	assert(target_rotation is Quaternion)
	assert(max_angular_speed >= 0.0)
	assert(max_angular_acceleration >= 0.0)
	assert(max_angular_force >= 0.0)
	
	# TODO optionally implement formulas for objects with damping
	assert(rigidbody.linear_damp == 0.0)
	assert(rigidbody.linear_damp_mode == RigidBody3D.DAMP_MODE_REPLACE)
	
	if !enabled:
		expected_angular_velocity = rigidbody.angular_velocity
		return
	
	var current_rotation = rigidbody.global_basis.get_rotation_quaternion()
	if target_rotation.dot(current_rotation) < 0.0:
		target_rotation = -target_rotation
	var angular_delta_space = target_rotation * current_rotation.inverse()
	var angular_distance = angular_delta_space.get_angle()
	var angular_direction = angular_delta_space.get_axis()
	var current_angular_velocity = rigidbody.angular_velocity
	
	var target_angular_speed_along = angular_distance / delta # in one frame
	target_angular_speed_along = min(target_angular_speed_along, max_angular_speed)
	var current_inverse_inertia = rigidbody.get_inverse_inertia_tensor()
	var current_inertia = current_inverse_inertia.inverse()
	var stopping_angular_speed_along = StoppingSpeed.get_speed_discrete(
	 	min(
			max_angular_acceleration,
			(current_inverse_inertia * angular_direction * max_angular_force).length()
		),
		angular_distance,
		delta
	) * 0.9
	target_angular_speed_along = min(target_angular_speed_along, stopping_angular_speed_along)

	var target_angular_velocity = angular_direction * target_angular_speed_along
	var delta_angular_velocity = target_angular_velocity - current_angular_velocity
	delta_angular_velocity = MathUtils.vector3_clamp_length(delta_angular_velocity, max_angular_acceleration * delta)
	#var external_delta_angular_velocity = current_angular_velocity - expected_angular_velocity
	#delta_angular_velocity -= external_delta_angular_velocity # TODO reenable
	delta_angular_velocity = MathUtils.vector3_clamp_length(
		delta_angular_velocity,
		(current_inverse_inertia * delta_angular_velocity.normalized() * max_angular_force).length() * delta
	)

	var angular_impulse = current_inertia * delta_angular_velocity
	assert(angular_impulse.length() < max_angular_force * delta + 0.001)
	expected_angular_velocity = current_angular_velocity + current_inverse_inertia * angular_impulse
	rigidbody.apply_torque_impulse(angular_impulse)
	
	
static func get_max_angular_force(inertia: Basis, target_acceleration: float) -> float:
	"""
	Returns a scalar max angular force that guarantees the given angular acceleration
	in any rotation direction.
	"""
	# For simplicity, approximate max eigenvalue with max diagonal element
	# (good conservative estimate)
	var inertia_max = max(inertia[0][0], inertia[1][1], inertia[2][2])
	return inertia_max * target_acceleration
