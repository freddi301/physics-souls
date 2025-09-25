// Simple hash → pseudo-random [0,1)
float hash(vec4 p) {
    return fract(sin(dot(p, vec4(127.1, 311.7, 74.7, 269.5))) * 43758.5453123);
}

// Generate pseudo-random gradient in 4D
vec4 random_gradient(vec4 p) {
    float theta = 6.2831853 * hash(p);
    float phi   = acos(2.0 * hash(p.yzwx) - 1.0);
    float psi   = 6.2831853 * hash(p.zwxy);
    float s = sin(phi);
    return vec4(
        cos(theta)*s,
        sin(theta)*s,
        cos(psi)*s,
        sin(psi)*s
    );
}

// 4D Perlin noise [-1.0,+1.0]
float perlin(vec4 p) {
    vec4 i = floor(p);
    vec4 f = fract(p);

    // Fade curve
    vec4 u = f*f*f*(f*(f*6.0 - 15.0) + 10.0);

    // Compute dot products for 16 corners manually
    float v0000 = dot(random_gradient(i + vec4(0,0,0,0)), f - vec4(0,0,0,0));
    float v1000 = dot(random_gradient(i + vec4(1,0,0,0)), f - vec4(1,0,0,0));
    float v0100 = dot(random_gradient(i + vec4(0,1,0,0)), f - vec4(0,1,0,0));
    float v1100 = dot(random_gradient(i + vec4(1,1,0,0)), f - vec4(1,1,0,0));
    float v0010 = dot(random_gradient(i + vec4(0,0,1,0)), f - vec4(0,0,1,0));
    float v1010 = dot(random_gradient(i + vec4(1,0,1,0)), f - vec4(1,0,1,0));
    float v0110 = dot(random_gradient(i + vec4(0,1,1,0)), f - vec4(0,1,1,0));
    float v1110 = dot(random_gradient(i + vec4(1,1,1,0)), f - vec4(1,1,1,0));
    float v0001 = dot(random_gradient(i + vec4(0,0,0,1)), f - vec4(0,0,0,1));
    float v1001 = dot(random_gradient(i + vec4(1,0,0,1)), f - vec4(1,0,0,1));
    float v0101 = dot(random_gradient(i + vec4(0,1,0,1)), f - vec4(0,1,0,1));
    float v1101 = dot(random_gradient(i + vec4(1,1,0,1)), f - vec4(1,1,0,1));
    float v0011 = dot(random_gradient(i + vec4(0,0,1,1)), f - vec4(0,0,1,1));
    float v1011 = dot(random_gradient(i + vec4(1,0,1,1)), f - vec4(1,0,1,1));
    float v0111 = dot(random_gradient(i + vec4(0,1,1,1)), f - vec4(0,1,1,1));
    float v1111 = dot(random_gradient(i + vec4(1,1,1,1)), f - vec4(1,1,1,1));

    // 4D linear interpolation
    float lerp_x0 = mix(v0000, v1000, u.x);
    float lerp_x1 = mix(v0100, v1100, u.x);
    float lerp_x2 = mix(v0010, v1010, u.x);
    float lerp_x3 = mix(v0110, v1110, u.x);
    float lerp_x4 = mix(v0001, v1001, u.x);
    float lerp_x5 = mix(v0101, v1101, u.x);
    float lerp_x6 = mix(v0011, v1011, u.x);
    float lerp_x7 = mix(v0111, v1111, u.x);

    float lerp_y0 = mix(lerp_x0, lerp_x1, u.y);
    float lerp_y1 = mix(lerp_x2, lerp_x3, u.y);
    float lerp_y2 = mix(lerp_x4, lerp_x5, u.y);
    float lerp_y3 = mix(lerp_x6, lerp_x7, u.y);

    float lerp_z0 = mix(lerp_y0, lerp_y1, u.z);
    float lerp_z1 = mix(lerp_y2, lerp_y3, u.z);

    return mix(lerp_z0, lerp_z1, u.w);
}


// - octaves: number of layers (int)
// - lacunarity: frequency multiplier per octave (usually 2.0)
// - gain: amplitude multiplier per octave (usually 0.5)
float perlin_fbm(vec4 p, int octaves, float lacunarity, float gain) {
    float sum = 0.0;
    float amp = 1.0;
    float freq = 1.0;
    float totalAmp = 0.0;

    for (int i = 0; i < octaves; ++i) {
        sum += amp * perlin(p * freq);
        totalAmp += amp;
        freq *= lacunarity;
        amp *= gain;
    }

    return sum / totalAmp;
}