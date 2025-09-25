shader_type spatial;
render_mode unshaded, fog_disabled;

#include "watercolor.gdshaderinc"

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform sampler2D depth_texture : hint_depth_texture, repeat_disable, filter_nearest;
#if CURRENT_RENDERER == RENDERER_FORWARD_PLUS
uniform sampler2D normal_roughness_texture : hint_normal_roughness_texture, repeat_disable, filter_linear;
#endif

uniform sampler2D noise_texture : filter_linear;

void vertex() {

	POSITION = vec4(VERTEX.xy, 1.0, 1.0);

}

void fragment() {

	vec3 color = texture(screen_texture, SCREEN_UV).rgb;

	#if CURRENT_RENDERER == RENDERER_FORWARD_PLUS
    vec3 normal = texture(normal_roughness_texture, SCREEN_UV).xyz * 2.0 - 1.0;
	#endif

    float depth = texture(depth_texture, SCREEN_UV).r;

	#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	vec3 ndc = vec3(SCREEN_UV, depth) * 2.0 - 1.0;
	#else
	vec3 ndc = vec3(SCREEN_UV * 2.0 - 1.0, depth);
	#endif

	vec4 view = INV_PROJECTION_MATRIX * vec4(ndc, 1.0);
	vec3 view_position = view.xyz / view.w;

	vec4 world = INV_VIEW_MATRIX * INV_PROJECTION_MATRIX * vec4(ndc, 1.0);
  	vec3 world_position = world.xyz / world.w;
	
	ALBEDO.rgb = watercolor(screen_texture, SCREEN_UV, noise_texture);

}