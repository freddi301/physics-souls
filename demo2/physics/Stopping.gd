# TODO recheck if get_discrete_approximate is enough

# here for reference, doesnt work wihtout more damping at call site
static func get_speed_continous(acceleration: float, distance: float) -> float:
	if acceleration <= 0.0 or distance <= 0.0:
		return 0.0
	return sqrt(2.0 * acceleration * distance)

static func get_speed_discrete(acceleration: float, distance: float, delta: float) -> float:
	if acceleration <= 0.0 or distance <= 0.0 or delta <= 0.0:
		return 0.0
	var iteration = 1
	var speed = 0.0
	var traveled = 0.0
	while traveled < distance && iteration < 1000:
		speed += acceleration * delta
		traveled += speed * delta
		iteration += 1
	if iteration > 900:
		print("BUG")
	return speed
