#include "res://artistic/oklab_color.gdshaderinc"

vec3 toon_second_albedo(vec3 unlit_color, sampler2D screen_texture, vec2 screen_uv){
	vec3 lit_color = texture(screen_texture, screen_uv).rgb;
	vec3 light = lit_color / unlit_color;
	//float luminance = 0.2126 * light.r + 0.7152 * light.g + 0.0722 * light.b;
	float intensity = (lit_color.x + lit_color.g + lit_color.b) / 3.0;
	vec3 unlit_color_oklab = linear_to_oklab(unlit_color);
	vec3 final_color_oklab = unlit_color_oklab;
	if (intensity <= 0.2) final_color_oklab = alter_oklab_clamped(unlit_color_oklab, 0.0, 0.7, 0.0, 0.4, 0.0);
	else if (intensity <= 0.6) final_color_oklab = alter_oklab_clamped(unlit_color_oklab, 0.0, 1.0, 0.0, 1.0, 0.0);
	else if (intensity <= 1.0) final_color_oklab = alter_oklab_clamped(unlit_color_oklab, 0.0, 0.9, 0.0, 1.15, 0.0);
	else if (intensity > 1.0) final_color_oklab = alter_oklab_clamped(unlit_color_oklab, 0.0, 0.2, 0.0, 1.3, 0.0);
	vec3 final_color = (oklab_to_linear(final_color_oklab));
	return final_color;
}