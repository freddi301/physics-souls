extends RigidBody3D

# TODO sync clocks and interpolate or replay

var received_global_position: Vector3
var received_global_rotation: Vector3
var received_linear_velocity: Vector3
var received_angular_velocity: Vector3
var received_physic_frame: int = 0

@rpc
func update_values(
	wire_global_position: Vector3,
	wire_global_rotation: Vector3,
	wire_linear_velocity: Vector3,
	wire_angular_velocity: Vector3,
	wire_physic_frame: int
) -> void:
	#print("received by ", multiplayer.get_unique_id())
	#print("received at", get_path())
	#print("wire_global_position ", wire_global_position)
	#print("wire_linear_velocity ", wire_linear_velocity)
	#print("wire_global_rotation ", wire_global_rotation)
	#print("wire_angular_velocity ", wire_angular_velocity)
	#print("wire_physic_frame ", wire_physic_frame)
	if wire_physic_frame > received_physic_frame:
		received_global_position = wire_global_position
		received_global_rotation = wire_global_rotation
		received_linear_velocity = wire_linear_velocity
		received_angular_velocity = wire_angular_velocity
		received_physic_frame = wire_physic_frame
		
func _ready() -> void:
	can_sleep = false # TODO let it sleep, send position on new connections, once clinet loaded level

func _integrate_forces(state: PhysicsDirectBodyState3D) -> void:
	#print("_integrate_forces")
	if is_multiplayer_authority():
		#print("sending by ", multiplayer.get_unique_id())
		#print("sending at ", get_path())
		update_values.rpc(
			global_position,
			global_rotation,
			linear_velocity,
			angular_velocity,
			Engine.get_physics_frames()
		)
	elif received_physic_frame:
		#print("global_position", global_position)
		#print("received_global_position", received_global_position)
		state.transform.origin = received_global_position
		state.transform.basis = Basis.from_euler(received_global_rotation)
		state.linear_velocity = received_linear_velocity
		state.angular_velocity = received_angular_velocity
