vec3 get_view_position(
    sampler2D depth_texture,
    vec2 screen_uv,
    mat4 inv_projection_matrix,
    mat4 inv_view_matrix
) {
	float depth = texture(depth_texture, screen_uv).x;
	#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	vec3 ndc = vec3(screen_uv, depth) * 2.0 - 1.0;
	#else
	vec3 ndc = vec3(screen_uv * 2.0 - 1.0, depth);
	#endif
	vec4 view = inv_projection_matrix * vec4(ndc, 1.0);
	vec3 view_position = view.xyz /= view.w;
  	float linear_depth = -view.z;
	return view_position;
}

vec3 get_world_position(
    sampler2D depth_texture,
    vec2 screen_uv,
    mat4 inv_projection_matrix,
    mat4 inv_view_matrix
) {
	float depth = texture(depth_texture, screen_uv).x;
	#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	vec3 ndc = vec3(screen_uv, depth) * 2.0 - 1.0;
	#else
	vec3 ndc = vec3(screen_uv * 2.0 - 1.0, depth);
	#endif
	vec4 world = inv_view_matrix * inv_projection_matrix * vec4(ndc, 1.0);
  	vec3 world_position = world.xyz / world.w;
	return world_position;
}

float dir_difference(vec3 a, vec3 b) {
    return 1.0 - clamp(dot(normalize(a), normalize(b)), 0.0, 1.0);
}

int pos_index_3(ivec2 p) {
	return p.x * 3 + p.y;
}

float world_outline_3(
    sampler2D depth_texture,
    vec2 screen_uv,
	mat4 projection_matrix,
    mat4 inv_projection_matrix,
	mat4 view_matrix,
    mat4 inv_view_matrix,
	vec3 camera_position_world
) {
	
	vec2 pixel_size = 1.0 / vec2(textureSize(depth_texture, 0));
	
	vec3 world_positions[9];
	vec3 view_positions[9];
	float depths[9];
	for (int x = 0; x < 3; x++) {
		for (int y = 0; y < 3; y++) {
			vec2 offset_uv = screen_uv + vec2(float(x - 1), float(y - 1)) * pixel_size * 2.0;
			world_positions[pos_index_3(ivec2(x, y))] = get_world_position(depth_texture, offset_uv, inv_projection_matrix, inv_view_matrix);
			view_positions[pos_index_3(ivec2(x, y))] = get_view_position(depth_texture, offset_uv, inv_projection_matrix, inv_view_matrix);
			depths[pos_index_3(ivec2(x, y))] = texture(depth_texture, offset_uv).x;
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
		float dir_diff = dir_difference(pos_c_w - pos_l_w, pos_r_w - pos_c_w);
		
		//float tresh = 0.02 * -pos_c_v.z;
	    //if (pos_c_v.z > pos_r_v.z + tresh || pos_c_v.z > pos_l_v.z + tresh) {
	    //}
		//if (depth_c < depth_l || depth_c < depth_r) {
	        sum_diff += dir_diff;
		//}
	}
	
	return clamp(sum_diff, 0.0, 1.0);
	
  }



