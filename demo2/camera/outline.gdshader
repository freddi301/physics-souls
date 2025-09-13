shader_type spatial;
render_mode unshaded, fog_disabled;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;
uniform sampler2D normal_roughness_texture : hint_normal_roughness_texture, repeat_disable, filter_nearest;
uniform sampler2D depth_texture : hint_depth_texture, repeat_disable, filter_nearest;

uniform vec2 screen_size;

void vertex() {

  POSITION = vec4(VERTEX.xy, 1.0, 1.0);

}

float normal_diff(vec3 n1, vec3 n2) {
    n1 = normalize(n1);
    n2 = normalize(n2);
    return length(n1 - n2);
}

// TODO make this nicer
// TODO refactor to bigger kernel
// TODO refactor for smooth lines
// TODO depth -> bigger lines
// TODO normal -> bigger line
// TODO color -> bigger line
// TODO optionally add object id buffer (ask chatgpt)

void fragment() {

	vec3 color = textureLod(screen_texture, SCREEN_UV, 0.0).rgb;

    vec3 normal = texture(normal_roughness_texture, SCREEN_UV).xyz * 2.0 - 1.0;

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

	//ALBEDO.rgb = vec3(1.0 + view_position.z * 0.05); for debugging
	//ALBEDO.rgb = vec3((depth - depth_right) * 100.0); for debugging

	float depth_right = textureLod(depth_texture, SCREEN_UV + vec2(+1.0 / screen_size.x, 0.0), 0.0).r;
	float depth_left = textureLod(depth_texture, SCREEN_UV + vec2(-1.0 / screen_size.x, 0.0), 0.0).r;
	float depth_top = textureLod(depth_texture, SCREEN_UV + vec2(0.0, -1.0 / screen_size.y), 0.0).r;
	float depth_bottom = textureLod(depth_texture, SCREEN_UV + vec2(0.0, +1.0 / screen_size.y), 0.0).r;

	float by_depth = max(abs(depth - depth_right), max(abs(depth - depth_left), max(abs(depth - depth_top), abs(depth - depth_bottom))));

	vec3 normal_right = textureLod(normal_roughness_texture, SCREEN_UV + vec2(+1.0 / screen_size.x, 0.0), 0.0).xyz * 2.0 - 1.0;
	vec3 normal_left = textureLod(normal_roughness_texture, SCREEN_UV + vec2(-1.0 / screen_size.x, 0.0), 0.0).xyz * 2.0 - 1.0;
	vec3 normal_top = textureLod(normal_roughness_texture, SCREEN_UV + vec2(0.0, -1.0 / screen_size.y), 0.0).xyz * 2.0 - 1.0;
	vec3 normal_bottom = textureLod(normal_roughness_texture, SCREEN_UV + vec2(0.0, +1.0 / screen_size.y), 0.0).xyz * 2.0 - 1.0;

	float by_normals = max(normal_diff(normal, normal_right), max(normal_diff(normal, normal_left), max(normal_diff(normal, normal_top), normal_diff(normal, normal_bottom))));

	vec3 out_color = color;
	if (by_normals > 0.9) {
		out_color = vec3(0.0);
	}
	if (by_depth > 0.0005) {
		out_color = vec3(0.0);
	}

	ALBEDO.rgb = out_color;
}