extends "res://bot/HumanoidBot.gd"

const MathUtils = preload("res://utils/MathUtils.gd")

func _ready() -> void:
	track_aggro_target()

var aggro_target: Node3D

func _physics_process(_delta: float) -> void:
	
	if aggro_target && !was_there_recent_action():
		
		var single_movement_distance = 1.0
		var me_g_pos = humanoid.torso_rigidbody.global_position
		var tg_g_pos = aggro_target.global_position
		
		var flee_at_distance = 1.2
		if me_g_pos.distance_to(tg_g_pos) < flee_at_distance:
			humanoid.commands.movement_direction = tg_g_pos.direction_to(me_g_pos) * single_movement_distance
			do_action("Square")
			return
		
		var from_target = me_g_pos - tg_g_pos
		var rand_rotation = Quaternion.from_euler(Vector3(0.0, deg_to_rad((randf() * 2.0 - 1.0) * 90), 0.0))
		var attack_at_distance = 1.2
		var attack_position = tg_g_pos + rand_rotation * MathUtils.vector3_clamp_length(from_target, attack_at_distance)
		var to_attack_position = attack_position - me_g_pos
		if to_attack_position.length() - randf() * 0.3 < single_movement_distance:
			humanoid.commands.movement_direction = MathUtils.vector3_clamp_length(to_attack_position, single_movement_distance)
			do_action("Triangle")
			return
		
		var defense_at_distance = 2.8
		var defense_position = tg_g_pos + rand_rotation * from_target.normalized() * defense_at_distance
		var to_defense_position = defense_position - me_g_pos
		humanoid.commands.movement_direction = MathUtils.vector3_clamp_length(to_defense_position, single_movement_distance)
		if (randf() > 0.2): do_action("Cross")
		else: do_action("Triangle")
		return

func track_aggro_target():
	var closest_target = humanoid.get_closest_target()
	if (closest_target && closest_target.global_position.distance_to(humanoid.torso_rigidbody.global_position) < 5.0):
		aggro_target = closest_target
		humanoid.set_head_look_at_target(aggro_target)
	else:
		aggro_target = null
	await get_tree().create_timer(1.0).timeout
	track_aggro_target()

var last_action_timestamp: int = 0
func was_there_recent_action() -> bool:
	return Time.get_ticks_msec() - last_action_timestamp < humanoid.weapon_base_action_duration * 1000

func do_action(action_name: String):
	last_action_timestamp = Time.get_ticks_msec()
	humanoid.do_action(action_name, aggro_target)
