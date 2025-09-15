shader_type spatial;
render_mode unshaded, fog_disabled;

#include "noise.gdshaderinc"
#include "color.gdshaderinc"
#include "edge.gdshaderinc"

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;
uniform sampler2D normal_roughness_texture : hint_normal_roughness_texture, repeat_disable, filter_nearest;
uniform sampler2D depth_texture : hint_depth_texture, repeat_disable, filter_nearest;

void vertex() {

	POSITION = vec4(VERTEX.xy, 1.0, 1.0);

}

void fragment() {

	vec3 color = textureLod(screen_texture, SCREEN_UV, 0.0).rgb;

    vec3 normal = textureLod(normal_roughness_texture, SCREEN_UV, 0.0).xyz * 2.0 - 1.0;

    float depth = textureLod(depth_texture, SCREEN_UV, 0.0).r;

	#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	vec3 ndc = vec3(SCREEN_UV, depth) * 2.0 - 1.0;
	#else
	vec3 ndc = vec3(SCREEN_UV * 2.0 - 1.0, depth);
	#endif

	vec4 view = INV_PROJECTION_MATRIX * vec4(ndc, 1.0);
	vec3 view_position = view.xyz / view.w;

	vec4 world = INV_VIEW_MATRIX * INV_PROJECTION_MATRIX * vec4(ndc, 1.0);
  	vec3 world_position = world.xyz / world.w;
	
	float color_outline = sobel3_color(screen_texture, SCREEN_UV);
	float normal_outline = sobel3_normal(normal_roughness_texture, SCREEN_UV);
	float depth_outline = sobel3_depth(depth_texture, SCREEN_UV);
	float combine_outline = 0.0;
	combine_outline = max(combine_outline, depth_outline);
	combine_outline = max(combine_outline, pow(normal_outline, 1));
	combine_outline = max(combine_outline, pow(color_outline, 1));
	
	float paper_1 = perlin(vec4(world_position * 10.0, 0.0));
	float paper_2 = perlin(vec4(world_position * 200.0, 0.0));
	
	vec3 out_color = color;
	
	vec3 pastel_color = vec3(sqrt(color.r), sqrt(color.g), sqrt(color.b));

	out_color = rgb2hsv(out_color);
	
	out_color = hsv2rgb(out_color);
	
	out_color = mix(pastel_color, vec3(0.0), combine_outline);


	//ALBEDO.rgb = vec3(color_outline);
	//ALBEDO.rgb = vec3(normal_outline);
	//ALBEDO.rgb = vec3(depth_outline);
	//ALBEDO.rgb = vec3(combine_outline);
	ALBEDO.rgb = out_color;

}