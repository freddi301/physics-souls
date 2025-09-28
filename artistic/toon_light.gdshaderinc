#include "oklab_color.gdshaderinc"

float linearize(float light_strength) {
	return 1.0 - acos(light_strength) / (0.5 * PI);
}

vec3 toon_diffuse(
	vec3 surface_color,
	vec3 surface_normal,
	vec3 light_direction,
	float light_attenuation,
	vec3 light_color
) {
	
	float n_l = dot(surface_normal, light_direction);
	float shadow = step(0.5, light_attenuation * step(0.0, n_l));
	float light_strength = n_l * shadow;
	float light_linear = linearize(light_strength); 
	
	float banded = 0.0;
	
	if (shadow <= 0.0) {
		banded = 0.2;
	} else if (light_strength < 0.5) {
		float treshold_linear = linearize(0.5);
		banded = 0.5;
		//banded = 0.25 + 0.25 * light_linear / treshold_linear;
		//banded = 0.25 + 0.25 * light_strength / 0.5;
	} else {
		float treshold_linear = linearize(0.5);
		banded = 1.0;
		//banded = 0.75 + 0.25 * (light_linear - treshold_linear) / (1.0 - treshold_linear);
		//banded = 0.75 + 0.25 * (light_strength - 0.5) / 0.5;
	}
	
	vec3 diffuse_light = banded * light_color / PI;
	
	return diffuse_light;
	
}

vec3 toon_specular(
	float roughness_,
	float metallic_,
	vec3 surface_color,
	vec3 view_direction,
	vec3 surface_normal,
	vec3 light_direction,
	float light_attenuation,
	vec3 light_color,
	bool blinn
) {
	float n_l = dot(surface_normal, light_direction);
	float shadow = step(0.5, light_attenuation * step(0.0, n_l));
	float r_v = max(dot(reflect(-light_direction, surface_normal), view_direction), 0.0); // phong
	float n_h = max(dot(surface_normal, normalize(light_direction + view_direction)), 0.0); // blinnn
	float shininess = mix(126.0, 1.0, roughness_);
    float spec = pow(blinn ? n_h : r_v, shininess) * pow(1.0 - roughness_, 2.0) * shadow;
	vec3 environment_reflection_color = vec3(1.0); // setting to white for simplicity
	vec3 specular_color = environment_reflection_color * mix(vec3(1.0), surface_color, metallic_);
	return light_color * specular_color * spec;
}