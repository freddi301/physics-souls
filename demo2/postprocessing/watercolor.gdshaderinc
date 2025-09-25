
#include "noise/perlin.gdshaderinc"
#include "noise/simplex.gdshaderinc"

vec3 watercolor(sampler2D screen_texture, vec2 screen_uv) {
	
	vec2 screen_size = vec2(textureSize(screen_texture,0));
	vec2 pixel_size = 1.0 / screen_size;
	
	vec3 color = texture(screen_texture, screen_uv).rgb;
	vec3 uv = vec3(screen_uv, 0.0);
	
	float paper_fiber = perlin_fbm(vec4(uv * vec3(1.0, 4.0, 1.0) * 20.0, 0.0), 3, 4.0, 0.7);;
	paper_fiber = paper_fiber * 0.5 + 0.5;
	paper_fiber = paper_fiber * 0.2;
	
	float paper_grain = perlin_fbm(vec4(uv * 120.0, 0.0), 3, 4.0, 0.6);
	paper_grain = paper_grain * 0.5 + 0.5;
	paper_grain = smoothstep(0.5, 1.0, paper_grain);
	
	float paper = max(paper_fiber, paper_grain);
	paper *= 0.6;
	
	float drying = perlin_fbm(vec4(uv * 6.0, 0.0), 3, 2.0, 0.2);
	drying = drying * 0.5 + 0.5;
	drying = drying * drying * drying * drying * drying * 0.5;
	
	float granulation = perlin_fbm(vec4(uv * 150.0, 0.0), 2, 3.0, 0.8);
	granulation = granulation * 0.5 + 0.5;
	granulation = smoothstep(0.45, 0.9, granulation);
	granulation = granulation * granulation * granulation;
	
    vec3 blur_small = textureLod(screen_texture, screen_uv, 0.0).rgb;
    vec3 blur_large = textureLod(screen_texture, screen_uv, 6.0).rgb;
    float edge = length(blur_small - blur_large);
	edge = edge * edge * 0.6;
	
	vec3 out_color = mix(color, vec3(1.0), clamp(paper + drying - granulation - edge, -0.5, 1.0));
	
	return out_color;
	
}