extends GPUParticles3D

@export var cleanup_delay: float = 0.1

func _ready():
	if one_shot:
		emitting = true
		restart()
		_schedule_cleanup()

func _schedule_cleanup():
	var total_time = lifetime + cleanup_delay
	await get_tree().create_timer(total_time).timeout
	queue_free()
