class_name IntegrationChecks
extends Node3D

var elapsed_seconds: float = 0.0
var physics_delta: float = 1.0 / Engine.physics_ticks_per_second
var super_self: Node3D = self

func _ready() -> void:
	
	is_distance_sum_of_velocity_over_frames._ready()
	is_apply_force_same_impulse._ready()
	is_velocity_sum_of_impulse_per_frame._ready()
	check_distance_formula._ready()

func _physics_process(delta: float) -> void:
	
	is_distance_sum_of_velocity_over_frames._physics_process(delta)
	is_apply_force_same_impulse._physics_process(delta)
	is_velocity_sum_of_impulse_per_frame._physics_process(delta)
	check_distance_formula._physics_process(delta)
	
	elapsed_seconds += delta

class Outer:
	var outer: IntegrationChecks
	func _init(outer: IntegrationChecks) -> void:
		self.outer = outer

class IsDistanceSumOfVelocityOverFrames extends Outer:
	var speed = 2.0
	var rigidbody: RigidBody3D = RigidBody3D.new()
	func check(time: float) -> void:
		var expected_distance = time * speed
		var actual_distance = rigidbody.global_position.length()
		assert(is_equal_approx(actual_distance, expected_distance))
	func _ready() -> void:
		rigidbody.mass = 2
		rigidbody.linear_velocity = Vector3.FORWARD * speed
		rigidbody.gravity_scale = 0
		rigidbody.linear_damp = 0
		rigidbody.linear_damp_mode = RigidBody3D.DAMP_MODE_REPLACE
		outer.add_child(rigidbody)
	func _physics_process(delta: float) -> void:
		#print("TIME ", outer.elapsed_seconds)
		#print("VELOCITY ", rigidbody.linear_velocity)
		#print("POSITION ", rigidbody.global_position)
		if is_equal_approx(outer.elapsed_seconds, 1.0):
			check(1.0)
		if is_equal_approx(outer.elapsed_seconds, 2.0):
			check(2.0)
	
var is_distance_sum_of_velocity_over_frames = IsDistanceSumOfVelocityOverFrames.new(self)

class IsApplyForceSameImpulse extends Outer:
	var acceleration = 2.0
	var rigidbody_force: RigidBody3D = RigidBody3D.new()
	var rigidbody_impulse: RigidBody3D = RigidBody3D.new()
	func check() -> void:
		assert(rigidbody_force.linear_velocity == rigidbody_impulse.linear_velocity)
		assert(rigidbody_force.global_position == rigidbody_impulse.global_position)
	func create_rigidbody() -> RigidBody3D:
		var rigidbody: RigidBody3D = RigidBody3D.new()
		rigidbody.mass = 2
		rigidbody.gravity_scale = 0
		rigidbody.linear_damp = 0
		rigidbody.linear_damp_mode = RigidBody3D.DAMP_MODE_REPLACE
		outer.add_child(rigidbody)
		return rigidbody
	func _ready() -> void:
		rigidbody_force = create_rigidbody()
		rigidbody_impulse = create_rigidbody()
	func _physics_process(delta: float) -> void:
		#print("TIME ", outer.elapsed_seconds)
		#print("VELOCITY ", rigidbody_force.linear_velocity)
		#print("POSITION ", rigidbody_force.global_position)
		rigidbody_force.apply_central_force(Vector3.FORWARD * acceleration * rigidbody_force.mass)
		rigidbody_impulse.apply_central_impulse(Vector3.FORWARD * acceleration * rigidbody_impulse.mass * outer.physics_delta)
		check()
		
var is_apply_force_same_impulse = IsApplyForceSameImpulse.new(self)

class IsVelocitySumOfImpulsePerFrame extends Outer:
	var impulse = 0.2
	var rigidbody: RigidBody3D = RigidBody3D.new()
	func check() -> void:
		var time = outer.elapsed_seconds
		var acceleration = impulse / outer.physics_delta
		var current_speed = rigidbody.linear_velocity.length()
		var expected_speed = acceleration * time
		assert(is_equal_approx(current_speed, expected_speed))
	func create_rigidbody() -> RigidBody3D:
		var rigidbody: RigidBody3D = RigidBody3D.new()
		rigidbody.mass = 2
		rigidbody.gravity_scale = 0
		rigidbody.linear_damp = 0
		rigidbody.linear_damp_mode = RigidBody3D.DAMP_MODE_REPLACE
		outer.add_child(rigidbody)
		return rigidbody
	func _ready() -> void:
		rigidbody = create_rigidbody()
	func _physics_process(delta: float) -> void:
		#print("TIME ", outer.elapsed_seconds)
		#print("VELOCITY ", rigidbody.linear_velocity)
		#print("POSITION ", rigidbody.global_position)
		rigidbody.apply_central_impulse(Vector3.FORWARD * impulse * rigidbody.mass)
		#rigidbody.apply_central_force(Vector3.FORWARD * impulse * rigidbody.mass / delta)
		check()
		
var is_velocity_sum_of_impulse_per_frame = IsVelocitySumOfImpulsePerFrame.new(self)


class CheckDistanceFormula extends Outer:
	var acceleration = 2.0
	var rigidbody: RigidBody3D = RigidBody3D.new()
	func check(time: float) -> void:
		var current_speed = rigidbody.linear_velocity.length()
		var expected_speed = time * acceleration
		#print("CURRENT SPEED ", current_speed)
		#print("EXPECTED SPEED ", expected_speed)
		var current_distance = rigidbody.global_position.length()
		var expected_continous_distance = 0.5 * acceleration * pow(time, 2)
		var expected_discrete_distance = expected_continous_distance * (1.0 + 1.0 / (round(time / outer.physics_delta) if time > 0 else 1))
		#print("CURRENT DISTANCE ", current_distance)
		#print("EXPECTED CONTINOUS DISTANCE ", expected_continous_distance)
		#print("EXPECTED DISCRETE DISTANCE ", expected_discrete_distance)
		#assert(is_equal_approx(current_distance, expected_continous_distance)) # this formula doesn't work because discrete integration
		assert(is_equal_approx(current_distance, expected_discrete_distance))
	func create_rigidbody() -> RigidBody3D:
		var rigidbody: RigidBody3D = RigidBody3D.new()
		rigidbody.mass = 2
		rigidbody.gravity_scale = 0
		rigidbody.linear_damp = 0
		rigidbody.linear_damp_mode = RigidBody3D.DAMP_MODE_REPLACE
		outer.add_child(rigidbody)
		return rigidbody
	func _ready() -> void:
		rigidbody = create_rigidbody()
	func _physics_process(delta: float) -> void:
		#print("TIME ", outer.elapsed_seconds)
		#print("VELOCITY ", rigidbody.linear_velocity)
		#print("POSITION ", rigidbody.global_position)
		rigidbody.apply_central_force(Vector3.FORWARD * acceleration * rigidbody.mass)
		if outer.elapsed_seconds < 4.0: # floating point precision issues arise after
			check(outer.elapsed_seconds)
		
var check_distance_formula = CheckDistanceFormula.new(self)
