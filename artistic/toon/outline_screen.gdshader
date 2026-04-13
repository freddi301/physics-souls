shader_type spatial;
render_mode unshaded;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;
uniform sampler2D depth_texture : hint_depth_texture, repeat_disable, filter_nearest;
#if CURRENT_RENDERER == RENDERER_FORWARD_PLUS
uniform sampler2D normal_roughness_texture : hint_normal_roughness_texture, repeat_disable, filter_nearest;
#endif

void vertex() {

	POSITION = vec4(VERTEX.xy, 1.0, 1.0);

}

struct ScreenPixel {
	float depth;
	vec3 view;
	vec3 world;
	vec3 normal;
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
	vec3 normal;
	#if CURRENT_RENDERER == RENDERER_FORWARD_PLUS
	normal = texture(normal_roughness_texture, screen_uv).xyz;
	#endif
	return ScreenPixel(depth, view_position, world_position, normal);
}

float get_outline(ScreenPixel l, ScreenPixel c, ScreenPixel r) {
	
	float by_depth = 1.0 - clamp(dot(normalize(c.world - l.world), normalize(r.world - c.world)), 0, 1);
	by_depth = smoothstep(0.15, 1.0, by_depth);
	
	#if CURRENT_RENDERER == RENDERER_FORWARD_PLUS
	float nl = 1.0 - clamp(dot(normalize(l.normal), normalize(c.normal)), 0.0, 1.0);
	float nr = 1.0 - clamp(dot(normalize(c.normal), normalize(r.normal)), 0.0, 1.0);
	float by_normal = max(nl, nr);
	by_normal = smoothstep(0.07, 0.2, by_normal);
	
	return max(by_depth, by_normal);
	#else
	return by_depth;
	#endif
	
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
	
	float outline_l_r = get_outline(pix_l, pix_c, pix_r);
	float outline_t_b = get_outline(pix_t, pix_c, pix_b);
	
	float outline_tl_br = get_outline(pix_tl, pix_c, pix_br);
	float outline_bl_tr = get_outline(pix_bl, pix_c, pix_tr);

	float outline = max(max(outline_l_r, outline_t_b), max(outline_tl_br, outline_bl_tr));	

	ALBEDO = mix(color.rgb,vec3(0.0), outline);

}



