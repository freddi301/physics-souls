// Sobel edge detection function
// tex: the texture to sample
// uv: UV coordinates
// tex_size: size of the texture in pixels (vec2)
// returns: float, edge intensity [0..1]
float sobel3(sampler2D tex, vec2 uv) {

	vec2 tex_size = vec2(textureSize(tex, 0));

    // Compute pixel offset
    vec2 offset = 1.0 / tex_size;

    // Sample neighboring pixels
    float tl = textureLod(tex, uv + vec2(-offset.x, -offset.y), 0.0).r;
    float  t = textureLod(tex, uv + vec2(0.0, -offset.y), 0.0).r;
    float tr = textureLod(tex, uv + vec2(offset.x, -offset.y), 0.0).r;
    float l  = textureLod(tex, uv + vec2(-offset.x, 0.0), 0.0).r;
    float c  = textureLod(tex, uv, 0.0).r;
    float r  = textureLod(tex, uv + vec2(offset.x, 0.0), 0.0).r;
    float bl = textureLod(tex, uv + vec2(-offset.x, offset.y), 0.0).r;
    float b  = textureLod(tex, uv + vec2(0.0, offset.y), 0.0).r;
    float br = textureLod(tex, uv + vec2(offset.x, offset.y), 0.0).r;

    // Sobel kernels
    float gx = -tl - 2.0 * l - bl + tr + 2.0 * r + br;
    float gy = -tl - 2.0 * t - tr + bl + 2.0 * b + br;

    // Gradient magnitude
    return sqrt(gx * gx + gy * gy);
}

float sobel3_color(sampler2D tex, vec2 uv) {

	vec2 tex_size = vec2(textureSize(tex, 0));

    // Compute pixel offset
    vec2 offset = 1.0 / tex_size;

    // Sample neighboring pixels
    float tl = textureLod(tex, uv + vec2(-offset.x, -offset.y), 0.0).r;
    float  t = textureLod(tex, uv + vec2(0.0, -offset.y), 0.0).r;
    float tr = textureLod(tex, uv + vec2(offset.x, -offset.y), 0.0).r;
    float l  = textureLod(tex, uv + vec2(-offset.x, 0.0), 0.0).r;
    float c  = textureLod(tex, uv, 0.0).r;
    float r  = textureLod(tex, uv + vec2(offset.x, 0.0), 0.0).r;
    float bl = textureLod(tex, uv + vec2(-offset.x, offset.y), 0.0).r;
    float b  = textureLod(tex, uv + vec2(0.0, offset.y), 0.0).r;
    float br = textureLod(tex, uv + vec2(offset.x, offset.y), 0.0).r;

    // Sobel kernels
    float gx = -tl - 2.0 * l - bl + tr + 2.0 * r + br;
    float gy = -tl - 2.0 * t - tr + bl + 2.0 * b + br;

    // Gradient magnitude
    return sqrt(gx * gx + gy * gy);
}

float sobel3_normal(sampler2D tex, vec2 uv) {

	vec2 tex_size = vec2(textureSize(tex, 0));

    // Compute pixel offset
    vec2 offset = 1.0 / tex_size;

    // Sample neighboring pixels
    float tl = textureLod(tex, uv + vec2(-offset.x, -offset.y), 0.0).r;
    float  t = textureLod(tex, uv + vec2(0.0, -offset.y), 0.0).r;
    float tr = textureLod(tex, uv + vec2(offset.x, -offset.y), 0.0).r;
    float l  = textureLod(tex, uv + vec2(-offset.x, 0.0), 0.0).r;
    float c  = textureLod(tex, uv, 0.0).r;
    float r  = textureLod(tex, uv + vec2(offset.x, 0.0), 0.0).r;
    float bl = textureLod(tex, uv + vec2(-offset.x, offset.y), 0.0).r;
    float b  = textureLod(tex, uv + vec2(0.0, offset.y), 0.0).r;
    float br = textureLod(tex, uv + vec2(offset.x, offset.y), 0.0).r;

    // Sobel kernels
    float gx = -tl - 2.0 * l - bl + tr + 2.0 * r + br;
    float gy = -tl - 2.0 * t - tr + bl + 2.0 * b + br;

    // Gradient magnitude
    return sqrt(gx * gx + gy * gy);
}

float sobel3_depth(sampler2D tex, vec2 uv) {

	vec2 tex_size = vec2(textureSize(tex, 0));

    // Compute pixel offset
    vec2 offset = 1.0 / tex_size;

    // Sample neighboring pixels
    float tl = textureLod(tex, uv + vec2(-offset.x, -offset.y), 0.0).r;
    float  t = textureLod(tex, uv + vec2(0.0, -offset.y), 0.0).r;
    float tr = textureLod(tex, uv + vec2(offset.x, -offset.y), 0.0).r;
    float l  = textureLod(tex, uv + vec2(-offset.x, 0.0), 0.0).r;
    float c  = textureLod(tex, uv, 0.0).r;
    float r  = textureLod(tex, uv + vec2(offset.x, 0.0), 0.0).r;
    float bl = textureLod(tex, uv + vec2(-offset.x, offset.y), 0.0).r;
    float b  = textureLod(tex, uv + vec2(0.0, offset.y), 0.0).r;
    float br = textureLod(tex, uv + vec2(offset.x, offset.y), 0.0).r;

    // Sobel kernels
    float gx = -tl - 2.0 * l - bl + tr + 2.0 * r + br;
    float gy = -tl - 2.0 * t - tr + bl + 2.0 * b + br;

    // Gradient magnitude
    return sqrt(gx * gx + gy * gy);
}

float sobel5(sampler2D tex, vec2 uv) {

    vec2 tex_size = vec2(textureSize(tex, 0));

    vec2 o = 1.0 / tex_size; // pixel offset

    float gx = 0.0;
    float gy = 0.0;

    // Loop through neighbors manually
    for (int j = -2; j <= 2; j++) {
        for (int i = -2; i <= 2; i++) {
            vec2 sampleUV = uv + vec2(float(i)*o.x, float(j)*o.y);
            float sample = texture(tex, sampleUV).r;

            // 5x5 Sobel kernel weights
            float kx = 0.0;
            float ky = 0.0;

            // X kernel
            if (j == -2) kx = float(i) * 1.0;
            if (j == -1) kx = float(i) * 2.0;
            if (j ==  0) kx = float(i) * 3.0; // center row
            if (j ==  1) kx = float(i) * 2.0;
            if (j ==  2) kx = float(i) * 1.0;

            // Y kernel
            if (i == -2) ky = float(j) * 1.0;
            if (i == -1) ky = float(j) * 2.0;
            if (i ==  0) ky = float(j) * 3.0; // center column
            if (i ==  1) ky = float(j) * 2.0;
            if (i ==  2) ky = float(j) * 1.0;

            gx += sample * kx;
            gy += sample * ky;
        }
    }

    return sqrt(gx*gx + gy*gy);
}

float sobel5_color(sampler2D tex, vec2 uv) {

    vec2 tex_size = vec2(textureSize(tex, 0));

    vec2 o = 1.0 / tex_size; // pixel offset

    float gx = 0.0;
    float gy = 0.0;

    // Loop through neighbors manually
    for (int j = -2; j <= 2; j++) {
        for (int i = -2; i <= 2; i++) {
            vec2 sampleUV = uv + vec2(float(i)*o.x, float(j)*o.y);
            float sample = texture(tex, sampleUV).r;

            // 5x5 Sobel kernel weights
            float kx = 0.0;
            float ky = 0.0;

            // X kernel
            if (j == -2) kx = float(i) * 1.0;
            if (j == -1) kx = float(i) * 2.0;
            if (j ==  0) kx = float(i) * 3.0; // center row
            if (j ==  1) kx = float(i) * 2.0;
            if (j ==  2) kx = float(i) * 1.0;

            // Y kernel
            if (i == -2) ky = float(j) * 1.0;
            if (i == -1) ky = float(j) * 2.0;
            if (i ==  0) ky = float(j) * 3.0; // center column
            if (i ==  1) ky = float(j) * 2.0;
            if (i ==  2) ky = float(j) * 1.0;

            gx += sample * kx;
            gy += sample * ky;
        }
    }

    return sqrt(gx*gx + gy*gy);
}
