# TODO recheck if get_discrete_approximate is enough

static func get_continuous(acceleration: float, distance: float) -> float:
	if acceleration <= 0.0 or distance <= 0.0:
		return 0.0
	return sqrt(2.0 * acceleration * distance)


static func get_discrete_approximate(acceleration: float, distance: float, delta: float) -> float:
	if acceleration <= 0.0 or distance <= 0.0 or delta <= 0.0:
		return 0.0
	var acceleration_step = acceleration * delta
	var stopping_speed = (-acceleration_step + sqrt(acceleration_step * acceleration_step + 8.0 * acceleration * distance)) * 0.5
	stopping_speed = max(0.0, stopping_speed)
	return stopping_speed

# this at the moment produces a lot of vibration
static func get_discrete_iterative(acceleration: float, distance: float, delta: float, iterations: int = 8) -> float:
	if acceleration <= 0.0 or distance <= 0.0 or delta <= 0.0:
		return 0.0
	var stopping_speed = sqrt(2.0 * acceleration * distance)
	for iteration_index in range(iterations):
		var number_of_steps = int(round(stopping_speed / (acceleration * delta)))
		if number_of_steps <= 0:
			number_of_steps = 1
		var corrected_stopping_speed = sqrt(
			2.0 * acceleration * distance / (1.0 + 1.0 / float(number_of_steps))
		)
		if is_equal_approx(corrected_stopping_speed, stopping_speed):
			stopping_speed = corrected_stopping_speed
			break
		stopping_speed = corrected_stopping_speed
	return stopping_speed
