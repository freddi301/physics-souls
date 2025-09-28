shader_type spatial;
render_mode blend_mix;

uniform vec4 blood_color : source_color;
uniform float strength;
uniform sampler2D noise_texture;

#include "res://artistic/toon_light.gdshaderinc"

void fragment() {
    float noise = texture(noise_texture, UV).r;
    ALBEDO = blood_color.rgb;
    ALPHA = step(1.0 - strength, noise) * blood_color.a;
}

//  inherits toon lighting
void light() {
	
	DIFFUSE_LIGHT += toon_diffuse(
		ALBEDO,
		NORMAL,
		LIGHT,
		ATTENUATION,
		LIGHT_COLOR
	);
	
	SPECULAR_LIGHT += toon_specular(
		0.5,
		0.6,
		ALBEDO,
		VIEW,
		NORMAL,
		LIGHT,
		ATTENUATION,
		LIGHT_COLOR,
		false
	);
	
}
