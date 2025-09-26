extends Node

@export var is_enabled: bool = false

static var last_request_timestamp = 0

static func request():
	last_request_timestamp = Time.get_ticks_msec()
	
func _physics_process(delta: float) -> void:
	var since_last_request = (Time.get_ticks_msec() - last_request_timestamp) / 1000.0 
	if since_last_request < 2.0 || !is_enabled:
		Engine.time_scale = lerp(Engine.time_scale, 0.2, 20.0 * delta)
	else:
		Engine.time_scale = lerp(Engine.time_scale, 1.0, 10.0 * delta)
