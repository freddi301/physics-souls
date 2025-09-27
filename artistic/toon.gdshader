shader_type spatial;

uniform vec3 albedo : source_color = vec3(1.0);

uniform sampler2D ramp;

#include "toon_light.gdshaderinc"

void fragment() {
	
	ALBEDO = albedo;
	
}

void light() {
	
	DIFFUSE_LIGHT += toon_light(
		NORMAL,
		LIGHT,
		ATTENUATION,
		LIGHT_COLOR
	);
	
	// TODO add specular light!
	
}
