shader_type spatial;
render_mode unshaded, fog_disabled;
//
//#include "outline.gdshaderinc"
//#include "watercolor.gdshaderinc"
//#include "color.gdshaderinc"
//
uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform sampler2D depth_texture : hint_depth_texture, repeat_disable, filter_linear_mipmap;
#if CURRENT_RENDERER == RENDERER_FORWARD_PLUS
uniform sampler2D normal_roughness_texture : hint_normal_roughness_texture, repeat_disable, filter_linear;
#endif

uniform sampler2D noise_texture : filter_linear;

void vertex() {

	POSITION = vec4(VERTEX.xy, 1.0, 1.0);

}

void fragment() {
	
	vec3 color = texture(screen_texture, SCREEN_UV).rgb;
	
	//float outline = world_outline_3(
		//depth_texture,
		//SCREEN_UV,
		//PROJECTION_MATRIX,
		//INV_PROJECTION_MATRIX,
		//VIEW_MATRIX,
		//INV_VIEW_MATRIX,
		//CAMERA_POSITION_WORLD
	//);
	//
	//color = rgb_to_linear(color);
	//color = rgb_to_hsl(color);
	////color.y *= 1.0 + outline * 0.5;
	//color.z = color.z * (1.0 - outline * 0.9);
	//color = hsl_to_rgb(color);
	//color = linear_to_rgb(color);
	//
	//ALBEDO.rgb = watercolor(screen_texture, SCREEN_UV, noise_texture);
	////ALBEDO.rgb = vec3(outline);
	////ALBEDO.rgb = vec3(color * outline);
	ALBEDO.rgb = color;
}