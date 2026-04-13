shader_type spatial;
render_mode unshaded;

#include "../oklab_color.gdshaderinc"
#include "res://artistic/toon/toon_second_inc.gdshaderinc"

uniform sampler2D screen_texture : hint_screen_texture;

uniform vec3 albedo : source_color;
uniform sampler3D noise_texture;

varying vec3 model_position;

void vertex() {
	model_position = VERTEX;
}

void fragment() {
	vec3 color = toon_second_albedo(albedo, screen_texture, SCREEN_UV);
	vec2 screen_size = vec2(textureSize(screen_texture, 0));
	vec2 mapper_size = vec2(screen_size.x / max(screen_size.x, screen_size.y), screen_size.y / max(screen_size.x, screen_size.y));
	vec2 pixel_size = 1.0 / vec2(screen_size);
		vec2 screen_uv = SCREEN_UV * mapper_size;

	float paper = max(step(0.01, mod(screen_uv.x, 0.02)), step(0.01, mod(screen_uv.y, 0.02)));
	paper = max(sin(screen_uv.x * 2000.0), sin(screen_uv.y * 2000.0)) * smoothstep(0.4, 1.0, texture(noise_texture, vec3(screen_uv * 20.0, 0.0)).r);
	float granulation = texture(noise_texture, vec3(SCREEN_UV * mapper_size, 0.0) * 20.0).r;
	granulation = smoothstep(0.6, 1.0, granulation);
	float wash = texture(noise_texture, vec3(SCREEN_UV * mapper_size, 0.0) * 0.5).r;
	wash = smoothstep(0.0, 1.0, wash);
	vec3 color_oklab = linear_to_oklab(color);
	color_oklab = alter_oklab_clamped(
		color_oklab,
		0.0,
		1.0, 0.0 - 0.03 * paper + 0.15 * granulation - 0.1 * wash,
		1.0, 0.0 + 0.03 * paper - 0.2 * granulation + 0.1 * wash
	);
	vec3 final_color = oklab_to_linear(color_oklab);
	ALBEDO = final_color;
	//ALBEDO = vec3(granulation_noise);

}
