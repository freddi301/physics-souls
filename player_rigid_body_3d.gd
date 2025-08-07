extends RigidBody3D

var movement_max_velocity: float = 5.0
var movement_max_acceleration: float = 10.0
var jump_velocity = 6.0

var input_direction := Vector3.ZERO
var jump_charge := 0.0

var is_touching_rigidbody: bool = false

func _ready() -> void:
	pass

func _process(delta: float) -> void:
	pass

func _physics_process(delta: float) -> void:
	_check_if_on_ground()
	if is_on_ground:
		move()
	

var is_on_ground: bool = false

func _check_if_on_ground() -> void:
	var space_state = get_world_3d().direct_space_state
	var from = global_transform.origin
	var to = from - Vector3.UP * 0.5
	var query = PhysicsRayQueryParameters3D.create(from, to)
	query.exclude = [self]
	var result = space_state.intersect_ray(query)
	if result and abs(result.position.y) < 0.05:
		is_on_ground = true
	else:
		is_on_ground = false

func move() -> void:
	var target_velocity = input_direction.normalized() * movement_max_velocity
	var delta_velocity = (target_velocity - linear_velocity).normalized() * movement_max_acceleration
	apply_central_force(delta_velocity * mass)
	
func jump() -> void:
	apply_impulse(Vector3.UP * jump_velocity * mass)
	jump_charge = 0

func _input(event: InputEvent) -> void:
	input_direction = Vector3.ZERO

	var forward = -transform.basis.z
	var right = transform.basis.x

	if Input.is_action_pressed("move_forward"):
		input_direction += forward
	if Input.is_action_pressed("move_back"):
		input_direction -= forward
	if Input.is_action_pressed("move_right"):
		input_direction += right
	if Input.is_action_pressed("move_left"):
		input_direction -= right

	if is_on_ground && Input.is_action_just_released("jump"):
		jump()
		
		
