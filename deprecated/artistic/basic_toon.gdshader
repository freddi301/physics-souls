shader_type spatial;

#include "color.gdshaderinc"

uniform vec3 albedo : source_color = vec3(1.0);

varying vec3 model_position;

void vertex() {
	
	model_position = VERTEX;
	
}

void fragment() {
	
	ALBEDO = rotate_hue_okhsl(albedo, (model_position.y - 0.5) * 0.2);
	
}

void light() {
	
	float NLA = clamp(dot(NORMAL, LIGHT), 0.0, 1.0) * ATTENUATION;
	
	float banded = 1.0;
	
	if (NLA < 0.2) {
		banded = 0.3;
	} else if (NLA < 0.7) {
		banded = 0.9;
	} else {
		banded = 1.5;
	}
	
	if (NLA>0.1&&NLA<0.2) {
		banded *= 0.85;
	} else if (NLA>0.7&&NLA<0.74) {
		banded *= 0.55;
	}

    DIFFUSE_LIGHT += banded * LIGHT_COLOR / PI;
}
