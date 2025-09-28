shader_type spatial;
render_mode unshaded, depth_draw_never, depth_test_disabled;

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
			vec2 offset_uv = SCREEN_UV + vec2(float(x - 1), float(y - 1)) * pixel_size * 1.0;
			float depth = texture(depth_texture, offset_uv).r;
			#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
			vec3 ndc = vec3(offset_uv, depth) * 2.0 - 1.0;
			#else
			vec3 ndc = vec3(offset_uv * 2.0 - 1.0, depth);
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
	
	float sum_diff_d = 0.0;
	float sum_diff_v = 0.0;
	float sum_diff_w = 0.0;
	
	float max_diff_d = 0.0;
	float max_diff_v = 0.0;
	float max_diff_w = 0.0;
	
	float diffs_d[4];
	float diffs_v[4];
	float diffs_w[4];
	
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
		
		float dir_diff_d = (-pos_c_v.z - -pos_l_v.z) - (-pos_r_v.z - -pos_c_v.z);
		
		float dir_diff_v = dir_difference(pos_c_v - pos_l_v, pos_r_v - pos_c_v);
		
		float dir_diff_w = dir_difference(pos_c_w - pos_l_w, pos_r_w - pos_c_w);
		
		//if (depth_c < depth_l || depth_c < depth_r) {
	        sum_diff_d += dir_diff_d;
			sum_diff_v += dir_diff_v;
			sum_diff_w += dir_diff_w;
			
			max_diff_d = max(max_diff_d, dir_diff_d);
			max_diff_v = max(max_diff_v, dir_diff_v);
			max_diff_w = max(max_diff_w, dir_diff_w);
			
			diffs_d[i / 2] = dir_diff_d;
			diffs_v[i / 2] = dir_diff_v;
			diffs_w[i / 2] = dir_diff_w;
		//}
	
	}
	
	float outline_sum_d = clamp(sum_diff_d, 0.0, 1.0);
	float outline_sum_v = clamp(sum_diff_v, 0.0, 1.0);
	float outline_sum_w = clamp(sum_diff_w, 0.0, 1.0);
	
	//float max_outline = max(outline_d, max(outline_v, outline_w));
	
	float outline_d = length(vec4(diffs_d[0], diffs_d[1], diffs_d[2], diffs_d[3]));
	float outline_v = length(vec4(diffs_v[0], diffs_v[1], diffs_v[2], diffs_v[3]));
	float outline_w = length(vec4(diffs_w[0], diffs_w[1], diffs_w[2], diffs_w[3]));
	
	vec4 color = texture(screen_texture, SCREEN_UV);
	
	ALBEDO = color.rgb;
	ALPHA = color.a;
	
	ALBEDO = mix(ALBEDO, vec3(0.0), outline_sum_w);
	//ALBEDO = mix(ALBEDO, vec3(0.0), clamp(outline_w * 5.0, 0.0, 1.0));
	//ALBEDO = vec3(outline);
	//ALBEDO = vec3(outline_d, outline_v, outline_w);
	
	
}



