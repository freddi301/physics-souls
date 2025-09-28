shader_type spatial;
render_mode unshaded;

uniform sampler2D screen_texture : hint_screen_texture;

uniform sampler3D noise_texture;

varying vec3 model_position;

void vertex() {
	model_position = VERTEX;
}

void fragment() {
	vec3 color = texture(screen_texture, SCREEN_UV).rgb;
	float noise = texture(noise_texture, model_position).r;
	//noise = smoothstep(0.3, 0.8, noise);
	//ALBEDO = mix(color, vec3(1.0), noise * 0.7);
	//ALBEDO = mod(model_position, 0.2) * 5.0;
	//ALBEDO = texture(screen_texture, SCREEN_UV).rgb;
	//ALPHA = pow(texture(noise_texture, model_position).r, 2);
	//ALPHA = 0.0;
	ALBEDO = color;
}
