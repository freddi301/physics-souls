shader_type spatial;
render_mode unshaded;

uniform sampler2D screen_texture: hint_screen_texture;
uniform sampler2D depth_texture: hint_depth_texture;

uniform float primary_grid_size = 1.0;
uniform vec4 primary_line_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float secondary_grid_size = 0.1;
uniform vec4 secondary_line_color : source_color = vec4(1.0, 1.0, 1.0, 0.5);

varying vec3 world_position;
varying vec3 local_position;

void vertex() {
	local_position = VERTEX;
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	
	vec4 color = texture(screen_texture, SCREEN_UV);
	
	float depth = texture(depth_texture, SCREEN_UV).r;
	
	#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	vec3 ndc = vec3(SCREEN_UV, depth) * 2.0 - 1.0;
	#else
	vec3 ndc = vec3(SCREEN_UV * 2.0 - 1.0, depth);
	#endif
	
	vec4 view = INV_PROJECTION_MATRIX * vec4(ndc, 1.0);
	vec3 view_position = view.xyz / view.w;
	
	float strength_by_distance = 1.0 / -view_position.z;

    vec3 primary_position = local_position / primary_grid_size;
	vec3 primary_f = abs(fract(primary_position - 0.5) - 0.5) / fwidth(primary_position);
    float primary_line = clamp(1.0 - min(min(primary_f.x, primary_f.y), primary_f.z), 0.0, 1.0);

	vec3 secondary_position = local_position / secondary_grid_size;
    vec3 secondary_f = abs(fract(secondary_position - 0.5) - 0.5) / fwidth(secondary_position);
    float secondary_line = clamp(1.0 - min(min(secondary_f.x, secondary_f.y), secondary_f.z), 0.0, 1.0);

    vec3 out_color = color.rgb;

    out_color = mix(out_color, secondary_line_color.rgb, secondary_line * secondary_line_color.a * strength_by_distance);
    out_color = mix(out_color, primary_line_color.rgb, primary_line * primary_line_color.a * strength_by_distance);

    ALBEDO = out_color;
	ALPHA = color.a;
	
}
