float linearize(float light_strength) {
	return 1.0 - acos(light_strength) / (0.5 * PI);
}

vec3 toon_light(
	vec3 surface_normal,
	vec3 light_direction,
	float light_attenuation,
	vec3 light_color
) {
	
	float dot_product = dot(surface_normal, light_direction);
	float shadow = step(0.5, light_attenuation * step(0.0, dot_product));
	float light_strength = dot_product * shadow;
	float light_linear = linearize(light_strength); 
	
	float banded = 0.0;
	
	if (shadow <= 0.0) {
		banded = 0.2;
	} else if (light_strength < 0.5) {
		float treshold_linear = linearize(0.5);
		banded = 0.25 + 0.25 * light_linear / treshold_linear;
	} else {
		float treshold_linear = linearize(0.5);
		banded = 0.75 + 0.25 * (light_linear - treshold_linear) / (1.0 - treshold_linear);
	}
	
	vec3 diffuse_light = banded * light_color / PI;
	return diffuse_light;
	
}