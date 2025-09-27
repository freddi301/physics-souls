shader_type spatial;
render_mode blend_mix;

uniform vec4 blood_color : source_color;
uniform float strength;
uniform sampler2D noise_texture;

void fragment() {
    float noise = texture(noise_texture, UV).r;
    ALBEDO = blood_color.rgb;
    ALPHA = step(1.0 - strength, noise) * blood_color.a;
}

// this was copied, keep updated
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
