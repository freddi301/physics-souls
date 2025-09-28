shader_type spatial;
render_mode unshaded;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;
uniform sampler2D depth_texture : hint_depth_texture, repeat_disable, filter_nearest;
#if CURRENT_RENDERER == RENDERER_FORWARD_PLUS
uniform sampler2D normal_roughness_texture : hint_normal_roughness_texture, repeat_disable, filter_linear;
#endif

void vertex() {

	POSITION = vec4(VERTEX.xy, 1.0, 1.0);

}

struct ScreenPixel {
	float depth;
	vec3 view;
	vec3 world;
};

ScreenPixel get_pixel(vec2 screen_uv, mat4 inv_projection_matrix, mat4 inv_view_matrix) {
	float depth = texture(depth_texture, screen_uv).r;
	#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	vec3 ndc = vec3(screen_uv, depth) * 2.0 - 1.0;
	#else
	vec3 ndc = vec3(screen_uv * 2.0 - 1.0, depth);
	#endif
	vec4 view = inv_projection_matrix * vec4(ndc, 1.0);
	vec3 view_position = view.xyz /= view.w;
	// flaot linear_depth = -view_position.z;
	vec4 world = inv_view_matrix * view;
	vec3 world_position = world.xyz / world.w;
	return ScreenPixel(depth, view_position, world_position);
}

float directions_to_outline(vec3 a, vec3 b) {
    //return 1.0 - (dot(a, b) + 1.0) * 0.5;
	return 1.0 - clamp(dot(a, b), 0, 1);
}

float positions_to_outline(vec3 pos_l, vec3 pos_c, vec3 pos_r) {
	vec3 dir_l_c = normalize(pos_c - pos_l);
	vec3 dir_c_r = normalize(pos_r - pos_c);
	return directions_to_outline(dir_l_c, dir_c_r);
}

void fragment() {
	
	vec2 pixel_size = 1.0 / vec2(textureSize(screen_texture, 0));
	
	vec4 color = texture(screen_texture, SCREEN_UV);
	
	ScreenPixel pix_c = get_pixel(SCREEN_UV, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX);
	
	ScreenPixel pix_l = get_pixel(SCREEN_UV + vec2(-1.0, 0.0) * pixel_size, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX);
	ScreenPixel pix_r = get_pixel(SCREEN_UV + vec2( 1.0, 0.0) * pixel_size, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX);
	ScreenPixel pix_t = get_pixel(SCREEN_UV + vec2( 0.0,-1.0) * pixel_size, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX);
	ScreenPixel pix_b = get_pixel(SCREEN_UV + vec2( 0.0, 1.0) * pixel_size, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX);
	
	ScreenPixel pix_tl = get_pixel(SCREEN_UV + vec2(-1.0, 1.0) * pixel_size, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX);
	ScreenPixel pix_tr = get_pixel(SCREEN_UV + vec2( 1.0, 1.0) * pixel_size, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX);
	ScreenPixel pix_bl = get_pixel(SCREEN_UV + vec2(-1.0,-1.0) * pixel_size, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX);
	ScreenPixel pix_br = get_pixel(SCREEN_UV + vec2( 1.0, -1.0) * pixel_size, INV_PROJECTION_MATRIX, INV_VIEW_MATRIX);
	
	float outline_l_r = positions_to_outline(pix_l.view, pix_c.view, pix_r.view);
	float outline_t_b = positions_to_outline(pix_t.view, pix_c.view, pix_b.view);
	
	float outline_tl_br = positions_to_outline(pix_tl.view, pix_c.view, pix_br.view);
	float outline_bl_tr = positions_to_outline(pix_bl.view, pix_c.view, pix_tr.view);
	
	//if (false) {}
	//else if (-pix_c.view.z < -pix_r.view.z) {
		//ALBEDO = color.rgb * outline_l_r;
	//}
	//else if (-pix_c.view.z < -pix_l.view.z) {
		//ALBEDO = color.rgb * outline_l_r;
	//}
	//else {
		//ALBEDO = vec3(0.0);
	//}
	
	//ALBEDO = color.rgb;
	//ALBEDO = vec3(pix_c.depth);
	//ALBEDO = vec3(pow(pix_c.depth, 2.0));
	//ALBEDO = vec3(1.0 - -pix_c.view.z / 10.0);
	//ALBEDO = vec3(outline_l_r);
	//ALBEDO = vec3(outline_t_b);
	//ALBEDO = vec3(max(outline_l_r, outline_t_b));
	//ALBEDO = vec3(outline_l_r, outline_t_b, max(outline_l_r, outline_t_b));
	//ALBEDO = vec3(outline_l_r, outline_t_b, length(vec2(outline_l_r, outline_t_b)));
	//ALBEDO = color.rgb * vec3(length(vec2(outline_l_r, outline_t_b)));
	//ALBEDO = color.rgb * vec3(max(outline_l_r, outline_t_b));
	//ALBEDO = color.rgb * vec3(length(vec2(outline_l_r, outline_t_b)) * (1.0 / -pix_c.view.z));
	//ALBEDO = mix(color.rgb, vec3(0.0), outline_l_r);
	//ALBEDO = color.rgb * vec3(max(outline_l_r, outline_t_b) * pix_c.depth);
	//ALBEDO = color.rgb * vec3(max(outline_l_r, outline_t_b) * (-pix_c.view.z / 10.0));
	ALBEDO = mix(color.rgb, color.rgb * 0.2, max(outline_l_r, outline_t_b));
	ALBEDO = mix(color.rgb, color.rgb * 0.2, max(max(outline_l_r, outline_t_b), max(outline_tl_br, outline_bl_tr)));

}



