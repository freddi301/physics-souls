extends RigidBody3D

const hit_particles_scene = preload("res://demo2/weapons/weapon_hit_gpu_particles_3d.tscn")
	
func _physics_process(delta: float) -> void:
	pass

func _integrate_forces(state: PhysicsDirectBodyState3D) -> void:
	
	#print("COUNT ", state.get_contact_count())
	
	var contact_indexes_by_collider = {}
	
	for contact_index in range(state.get_contact_count()):
		
		var collider = state.get_contact_collider_object(contact_index)
		if not contact_indexes_by_collider.has(collider):
			contact_indexes_by_collider[collider] = []
		(contact_indexes_by_collider[collider] as Array).append(contact_index)
		
	for collider in contact_indexes_by_collider:
		on_per_collider_contacts(state, collider, contact_indexes_by_collider[collider])

func on_per_collider_contacts(state: PhysicsDirectBodyState3D, collider: PhysicsBody3D, contact_indexes: Array) -> void:
	
	#print(collider, contact_indexes.size())
	
	var contacts_position_sum = Vector3.ZERO
	
	var impact_energy_sum = 0
	
	for contact_index in contact_indexes:
		
		var local_contact_position = state.get_contact_local_position(contact_index)
		var colllider_contact_position = state.get_contact_collider_position(contact_index)
		var average_contact_position = (local_contact_position + colllider_contact_position) / 2
		contacts_position_sum += average_contact_position
		
		var contact_normal = state.get_contact_local_normal(contact_index)
		var contact_impact = state.get_contact_impulse(contact_index)
		var relative_velocity = state.get_contact_local_velocity_at_position(contact_index) - state.get_contact_collider_velocity_at_position(contact_index)
		var impact_speed = relative_velocity.dot(contact_normal)
		
		var impact_energy = 0.5 * mass * pow(impact_speed, 2)
		
		if impact_speed < 0: # body is entering
			impact_energy_sum += impact_energy
			
		#print(contact_index, "  ", impact_speed, "  ", state.get_contact_local_velocity_at_position(contact_index).length(), "  ", state.get_contact_collider_velocity_at_position(contact_index).length())
	
	var total_impact_energy = impact_energy_sum / contact_indexes.size()
	
	var contacts_average_position = contacts_position_sum / contact_indexes.size()
	
	if (total_impact_energy > 5):
		spawn_hit_particle(contacts_average_position, total_impact_energy)
	
func spawn_hit_particle(hit_position: Vector3, amount: float) -> void:
	var particle_instance = hit_particles_scene.instantiate() as GPUParticles3D
	get_tree().current_scene.add_child(particle_instance)
	particle_instance.global_position = hit_position
	particle_instance.amount = amount
	
static func get_global_point_velocity(rigidbody: RigidBody3D, point: Vector3)->Vector3:
	return rigidbody.linear_velocity + rigidbody.angular_velocity.cross(point - rigidbody.global_transform.origin)
