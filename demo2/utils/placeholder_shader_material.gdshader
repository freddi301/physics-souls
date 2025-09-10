shader_type spatial;

uniform vec4 fill_color : source_color = vec4(0.0, 0.0, 0.0, 0.0);
uniform float primary_grid_size = 1.0;
uniform vec4 primary_line_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float secondary_grid_size = 0.1;
uniform vec4 secondary_line_color : source_color = vec4(1.0, 1.0, 1.0, 0.5);

varying vec3 world_position;

void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	
    vec3 primary_position = world_position / primary_grid_size;
    vec3 primary_f = abs(fract(primary_position - 0.5) - 0.5) / fwidth(primary_position);
    float primary_line = clamp(1.0 - min(min(primary_f.x, primary_f.y), primary_f.z), 0.0, 1.0);
    
	vec3 secondary_position = world_position / secondary_grid_size;
    vec3 secondary_f = abs(fract(secondary_position - 0.5) - 0.5) / fwidth(secondary_position);
    float secondary_line = clamp(1.0 - min(min(secondary_f.x, secondary_f.y), secondary_f.z), 0.0, 1.0);

    vec3 color = fill_color.rgb;
    float alpha = fill_color.a;

    color = mix(color, secondary_line_color.rgb, secondary_line * secondary_line_color.a);
    alpha = max(alpha, secondary_line * secondary_line_color.a);

    color = mix(color, primary_line_color.rgb, primary_line * primary_line_color.a);
    alpha = max(alpha, primary_line * primary_line_color.a);

    ALBEDO = color;
    ALPHA = alpha;
}
