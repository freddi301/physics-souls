
float noise(sampler2D noise_texture, vec2 pos) {
	return texture(noise_texture, pos).r;
}

float fbm(sampler2D noise_texture, vec2 pos, int octaves, float lacunarity, float gain) {
    float sum = 0.0;
    float amp = 1.0;
    float freq = 1.0;
    float totalAmp = 0.0;

    for (int i = 0; i < octaves; ++i) {
        sum += amp * noise(noise_texture, pos * freq);
        totalAmp += amp;
        freq *= lacunarity;
        amp *= gain;
    }

    return sum / totalAmp;
}



vec3 watercolor(sampler2D screen_texture, vec2 screen_uv, sampler2D noise_texture) {
	
	vec2 screen_size = vec2(textureSize(screen_texture,0));
	vec2 pixel_size = 1.0 / screen_size;

	vec3 color = texture(screen_texture, screen_uv).rgb;
	
	vec2 uv = (screen_uv * screen_size) / max(screen_size.x, screen_size.y);
	
	float paper_fiber = fbm(noise_texture, uv * vec2(1.0, 8.0) * 0.4, 1, 2.0, 0.5);

	float paper_grain = fbm(noise_texture, uv * 1.0, 3, 4.0, 0.6);
	
	float paper = mix(paper_grain, paper_fiber, paper_fiber);
	
	float drying = fbm(noise_texture, uv * 0.1, 3, 2.0, 0.2);
	
	float horizontal_displacement = noise(noise_texture, uv + vec2(1.0, 0.0) * pixel_size) - noise(noise_texture, uv - vec2(1.0, 0.0) * pixel_size);
	float vertical_displacement = noise(noise_texture, uv + vec2(0.0, 1.0) * pixel_size) - noise(noise_texture, uv - vec2(0.0, 1.0) * pixel_size);
	vec3 displaced_color = texture(screen_texture, screen_uv + pixel_size * vec2(horizontal_displacement, vertical_displacement) * min(screen_size.x, screen_size.y) * 0.015).rgb;

	//return vec3(vignette);
	//return vec3(noise(noise_texture, uv * 0.05));
	//return displaced_color;
	//return vec3(paper_grain);
	//return vec3(paper);
	//return vec3(paper_fiber);
	//return mix(color, vec3(1.0), paper_fiber);
	//return vec3(drying);
	//return mix(color, vec3(1.0), drying * drying * 0.1);
	//return mix(color, vec3(1.0), max(paper_fiber * (0.4 - drying), drying * drying * 0.1));	
	return mix(displaced_color, vec3(1.0), drying * drying * 0.05 + paper * 0.02);
	
	return color;
	
}