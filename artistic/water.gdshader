shader_type spatial;
render_mode blend_add;

uniform sampler2D screen_texture : hint_screen_texture;

uniform sampler3D noise_texture;

varying vec3 model_position;

void vertex() {
	model_position=VERTEX;
}

void fragment() {
	ALBEDO =  vec3(1.0);
	ALPHA = texture(noise_texture, model_position).r;
}
