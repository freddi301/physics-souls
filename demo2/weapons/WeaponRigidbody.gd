@tool
extends "res://demo2/physics/MultiplayerRigidBody3D.gd"

const WeaponRigidbody = preload("res://demo2/weapons/WeaponRigidbody.gd")
const MathUtils = preload("res://demo2/utils/MathUtils.gd")

# TODO redo sword model
# TODO subdivide sword parts, assign different damage multiplier to parts

func _ready() -> void:
	var center_of_mass_helper: Node3D = get_node("CenterOfMass")
	assert(center_of_mass_mode == CENTER_OF_MASS_MODE_CUSTOM)
	assert(center_of_mass.is_equal_approx(center_of_mass_helper.position))

@export var distance_pivot: Node3D
var min_distance = 0.2
var max_distance = 0.5 # TODO set as Humanoid.arm_length watchout for some reason it yields 0

@export var apply_distance_constraint: bool = true
func _process(delta: float) -> void:
	if Engine.is_editor_hint() && apply_distance_constraint && distance_pivot:
		var from_pivot = global_position - distance_pivot.global_position
		var distance = from_pivot.length()
		var direction = from_pivot.normalized()
		var new_distance = clamp(distance, min_distance, max_distance)
		if !is_equal_approx(new_distance, distance):
			var new_position = distance_pivot.global_position + direction * new_distance
			var position_delta = new_position - global_position
			position_delta = MathUtils.vector3_clamp_length(position_delta, 0.4 * delta)
			global_position += position_delta
			

func _integrate_forces(state: PhysicsDirectBodyState3D) -> void:
	
	if Engine.is_editor_hint():
		return
	
	check_colliding_damageables(state)
	
	limit_distance_from_body()
	

func check_colliding_damageables(state: PhysicsDirectBodyState3D) -> void:

	var contact_indexes_by_collider = {}
	
	for contact_index in range(state.get_contact_count()):
		
		var collider = state.get_contact_collider_object(contact_index)
		if !contact_indexes_by_collider.has(collider):
			contact_indexes_by_collider[collider] = []
		(contact_indexes_by_collider[collider] as Array).append(contact_index)
		
	var should_stuck = false;
		
	for collider in contact_indexes_by_collider:
		
		var contact_indexes = contact_indexes_by_collider[collider]
		
		var contacts_position_sum: Vector3 = Vector3.ZERO
		var contacts_normal_sum: Vector3 = Vector3.ZERO
		var impact_speed_sum: float = 0.0
		var impact_energy_sum: float = 0
		
		for contact_index in contact_indexes:
			
			var local_contact_position = state.get_contact_local_position(contact_index)
			var colllider_contact_position = state.get_contact_collider_position(contact_index)
			var average_contact_position = (local_contact_position + colllider_contact_position) / 2
			contacts_position_sum += average_contact_position
			
			var contact_normal = state.get_contact_local_normal(contact_index)
			contacts_normal_sum += contact_normal.normalized()
			var relative_velocity = state.get_contact_local_velocity_at_position(contact_index) - state.get_contact_collider_velocity_at_position(contact_index)
			var impact_speed = relative_velocity.dot(contact_normal)
			impact_speed_sum += impact_speed
			
			var impact_energy = 0.5 * mass * pow(impact_speed, 2)
			
			# this accounts for impact or press damage
			if impact_speed < 0: # body is entering
				impact_energy_sum += impact_energy
			# TODO encode thrust damage
			# TODO encode cut damage
		
		if contact_indexes.size() > 0:
		
			var total_impact_energy = impact_energy_sum / contact_indexes.size()
			var contacts_average_position = contacts_position_sum / contact_indexes.size()
			var contacts_average_normal = contacts_normal_sum / contact_indexes.size()
			var up = -(get_gravity()).normalized()
			if contacts_average_normal.dot(up) > 0.99:
				up = Vector3.FORWARD # fixes colinear warning
			var contacts_average_rotation = Basis.looking_at(contacts_average_normal, up).get_rotation_quaternion()
			var impact_speed_average = impact_speed_sum / contact_indexes.size()
					
			if collider.has_method("on_damage"):
				
				collider.on_damage(
					contacts_average_position,
					contacts_average_rotation,
					total_impact_energy * Engine.time_scale
				)
			
				should_stuck = true
				
	# simulate that the weapon is stuck
	# TODO apply the impulse at impact point
	if should_stuck:
		state.apply_central_impulse(-(state.linear_velocity * 0.2 * Engine.time_scale))

func limit_distance_from_body():
	
	var to_weapon = global_position - distance_pivot.global_position
	var to_weapon_direction = to_weapon.normalized()
	var to_weapon_distance = to_weapon.length()
	to_weapon_distance = clamp(to_weapon_distance, min_distance, max_distance)
	global_position = distance_pivot.global_position + to_weapon_direction * to_weapon_distance
