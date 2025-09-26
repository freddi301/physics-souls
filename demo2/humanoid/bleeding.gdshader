shader_type spatial;
render_mode blend_mix;

uniform vec4 blood_color : source_color;
uniform float strength;
uniform sampler2D noise_texture;

void fragment() {
    float noise = texture(noise_texture, UV).r;
    ALBEDO = blood_color.rgb;
    ALPHA = step(1.0 - strength, noise) * blood_color.a;
}