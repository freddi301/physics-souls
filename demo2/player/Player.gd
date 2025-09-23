extends Node

const Humanoid = preload("res://demo2/humanoid/Humanoid.gd")

@export var humanoid: Humanoid

func _ready() -> void:
	if is_remote_controlled_player:
		humanoid.commands.set_multiplayer_authority(multiplayer.get_unique_id())
	
	imaginary_target_ready()

func _physics_process(_delta: float) -> void:
	
	if is_remote_controlled_player || is_splitscreen_player:
		humanoid.commands.camera_rotation = camera.yaw_basis.get_rotation_quaternion()
	
	if !was_there_recent_action && humanoid.commands.movement_direction.length() > 0.1:
		humanoid.commands.action = "Walk"
		var movement_direction = humanoid.commands.movement_direction
		humanoid.commands.torso_target_position = humanoid.torso_rigidbody.global_position + movement_direction * 0.10

# ---
# Camera
# ---

const PlayerCamera = preload("res://demo2/player/PlayerCamera.gd")
@export var camera: PlayerCamera

# ---
# Multiplayer
# ---

var is_remote_controlled_player: bool:
	get:
		return name == "Remote_" + str(multiplayer.get_unique_id())
var is_splitscreen_player: bool:
	get:
		return name.substr(0, 6) == "Local_"

# ---
# Weapon moves
# ---

var last_action_timestamp: int = 0
var was_there_recent_action: bool:
	get:
		return Time.get_ticks_msec() - last_action_timestamp < (1.0 / humanoid.weapon_speed_scale) * 2.0 * 1000

func do_action(action_name: String) -> void:
	last_action_timestamp = Time.get_ticks_msec()
	
	var closest_target = humanoid.get_closest_target()
	if !closest_target || closest_target.global_position.distance_to(humanoid.torso_rigidbody.global_position) > 3.0:
		imaginary_target.global_position = humanoid.torso_rigidbody.global_position + (humanoid.commands.movement_direction if humanoid.commands.movement_direction.length() > 0.1 else humanoid.commands.camera_rotation * Vector3.FORWARD) * 2.0
		closest_target = imaginary_target
		
	humanoid.do_action(action_name, closest_target)

# ---
# Imaginary target
# ---

var imaginary_target: Node3D

func imaginary_target_ready():
	
	imaginary_target = Node3D.new()
	imaginary_target.name = "ImaginaryTarget"
	add_child(imaginary_target)
