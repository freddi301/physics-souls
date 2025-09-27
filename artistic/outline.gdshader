shader_type spatial;
render_mode unshaded, fog_disabled;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;
uniform sampler2D depth_texture : hint_depth_texture, repeat_disable, filter_nearest;
#if CURRENT_RENDERER == RENDERER_FORWARD_PLUS
uniform sampler2D normal_roughness_texture : hint_normal_roughness_texture, repeat_disable, filter_linear;
#endif

void vertex() {

	POSITION = vec4(VERTEX.xy, 1.0, 1.0);

}

int pos_index_3(ivec2 p) {
	return p.x * 3 + p.y;
}

float dir_difference(vec3 a, vec3 b) {
    return 1.0 - clamp(dot(normalize(a), normalize(b)), 0.0, 1.0);
}

void fragment() {
	
	vec2 pixel_size = 1.0 / vec2(textureSize(depth_texture, 0));
	
	float depths[3*3];
	vec3 view_positions[3*3];
	vec3 world_positions[3*3];
	
	for (int x = 0; x < 3; x++) {
		for (int y = 0; y < 3; y++) {
			vec2 offset_uv = SCREEN_UV + vec2(float(x - 1), float(y - 1)) * pixel_size;
			float depth = texture(depth_texture, offset_uv).r;
			#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
			vec3 ndc = vec3(SCREEN_UV, depth) * 2.0 - 1.0;
			#else
			vec3 ndc = vec3(SCREEN_UV * 2.0 - 1.0, depth);
			#endif
			vec4 view = INV_PROJECTION_MATRIX * vec4(ndc, 1.0);
			vec3 view_position = view.xyz /= view.w;
			vec4 world = INV_VIEW_MATRIX * INV_PROJECTION_MATRIX * vec4(ndc, 1.0);
  			vec3 world_position = world.xyz / world.w;
		  	//float linear_depth = -view.z;
			depths[pos_index_3(ivec2(x, y))] = depth;
			view_positions[pos_index_3(ivec2(x, y))] = view_position;
			world_positions[pos_index_3(ivec2(x, y))] = world_position;
		}
	}
	
	ivec2 directions[4*2] = ivec2[](
		ivec2(0,1), ivec2(2,1),
		ivec2(1,0), ivec2(1,2),
		ivec2(0,0), ivec2(2,2),
		ivec2(0,2), ivec2(2,0)
	);
	
	float sum_diff = 0.0;
	
	for (int i = 0; i < 4*2; i+=2) {

		vec3 pos_l_w = world_positions[pos_index_3(directions[i+0])];
		vec3 pos_c_w = world_positions[pos_index_3(ivec2(1, 1))];
		vec3 pos_r_w = world_positions[pos_index_3(directions[i+1])];
		
		vec3 pos_l_v = view_positions[pos_index_3(directions[i+0])];
		vec3 pos_c_v = view_positions[pos_index_3(ivec2(1, 1))];
		vec3 pos_r_v = view_positions[pos_index_3(directions[i+1])];
		
		float depth_l = depths[pos_index_3(directions[i+0])];
		float depth_c = depths[pos_index_3(ivec2(1, 1))];
		float depth_r = depths[pos_index_3(directions[i+1])];
		
		float dir_diff_d = (depth_c - depth_l) - (depth_r - depth_c);
		
		float dir_diff_w = dir_difference(pos_c_w - pos_l_w, pos_r_w - pos_c_w);
		
		float dir_diff_v = dir_difference(pos_c_v - pos_l_v, pos_r_v - pos_c_v);
		
		//if (depth_c < depth_l || depth_c < depth_r) {
	        sum_diff += dir_diff_w;
		//}
	
	}
	
	float outline = clamp(sum_diff, 0.0, 1.0);
	
	vec4 color = texture(screen_texture, SCREEN_UV);
	
	ALBEDO = color.rgb;
	ALPHA = color.a;
	
	
}



