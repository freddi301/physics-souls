
static func float_clamp_length(number: float, max_length: float) -> float:
	if abs(number) > max_length:
		return sign(number) * max_length
	return number

static func vector3_clamp_length(vector: Vector3, max_length: float) -> Vector3:
	if vector.length() > max_length:
		return vector.normalized() * max_length
	return vector
