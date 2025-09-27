shader_type spatial;
render_mode cull_front, unshaded; // only backfaces, no lighting

uniform float outline_thickness = 0.05;

void vertex() {
    VERTEX += NORMAL * outline_thickness;
}

void fragment() {
    ALBEDO = vec3(0.0); // black outline
}
