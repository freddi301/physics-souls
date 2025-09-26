shader_type spatial;
render_mode blend_mix;

uniform float strength;
uniform sampler2D noise_texture;

void fragment() {
    float noise = texture(noise_texture, UV).r;
    ALBEDO = vec3(1.0, 0.0, 0.0);
    ALPHA = step(1.0 - strength, noise);
}