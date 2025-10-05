shader_type spatial;
render_mode unshaded;

#include "oklab_color.gdshaderinc"

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;

uniform vec3 albedo: source_color;

void fragment() {
	vec3 lit_color = texture(screen_texture, SCREEN_UV).rgb;
	vec3 unlit_color = albedo;
	vec3 light = lit_color / unlit_color;
	float luminance = 0.2126 * light.r + 0.7152 * light.g + 0.0722 * light.b;
	float intensity = (light.r + light.g + light.b) / 3.0;
	float energy = sqrt(light.r * light.r + light.g * light.g + light.b * light.b);
	
	//float banded = luminance;
	//if (luminance <= 0.2) banded = 0.2;
	//else if (luminance <= 0.8) banded = 0.5;
	//else if (luminance <= 1.7) banded = 1.0;
	//else if (luminance > 1.7) banded = luminance;
	//ALBEDO = unlit_color * banded;
	
	vec3 unlit_color_oklab = linear_to_oklab((unlit_color));
	vec3 final_color_oklab = unlit_color_oklab;
	if (luminance <= 0.2) final_color_oklab = alter_oklab_clamped(unlit_color_oklab, 0.0, 0.8, 0.0, 0.3, 0.0);
	else if (luminance <= 0.8) final_color_oklab = alter_oklab_clamped(unlit_color_oklab, 0.0, 1.0, 0.0, 1.0, 0.0);
	else if (luminance <= 1.7) final_color_oklab = alter_oklab_clamped(unlit_color_oklab, 0.0, 0.9, 0.0, 1.15, 0.0);
	else if (luminance > 1.7) final_color_oklab = alter_oklab_clamped(unlit_color_oklab, 0.0, 0.2, 0.0, 1.3, 0.0);
	vec3 final_color_srgb = (oklab_to_linear(final_color_oklab));
	ALBEDO = final_color_srgb;
	
	//ALBEDO = lit_color;
	//ALBEDO = unlit_color;
	//ALBEDO = light;
	//ALBEDO = vec3(luminance);
	//ALBEDO = vec3(intensity);
	//ALBEDO = vec3(energy);
}
