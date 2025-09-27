vec3 srgb_to_linear(vec3 c) {
    return pow(c, vec3(2.2));
}

vec3 linear_to_srgb(vec3 c) {
    return pow(c, vec3(1.0/2.2));
}


// Conversion matrices from Björn Ottosson’s Oklab spec
vec3 linear_to_oklab(vec3 c) {
    float l = 0.4122214708*c.r + 0.5363325363*c.g + 0.0514459929*c.b;
    float m = 0.2119034982*c.r + 0.6806995451*c.g + 0.1073969566*c.b;
    float s = 0.0883024619*c.r + 0.2817188376*c.g + 0.6299787005*c.b;

    l = pow(l, 1.0/3.0);
    m = pow(m, 1.0/3.0);
    s = pow(s, 1.0/3.0);

    return vec3(
        0.2104542553*l + 0.7936177850*m - 0.0040720468*s,
        1.9779984951*l - 2.4285922050*m + 0.4505937099*s,
        0.0259040371*l + 0.7827717662*m - 0.8086757660*s
    );
}

vec3 oklab_to_linear(vec3 lab) {
    float l_ = lab.x + 0.3963377774*lab.y + 0.2158037573*lab.z;
    float m_ = lab.x - 0.1055613458*lab.y - 0.0638541728*lab.z;
    float s_ = lab.x - 0.0894841775*lab.y - 1.2914855480*lab.z;

    float l = l_*l_*l_;
    float m = m_*m_*m_;
    float s = s_*s_*s_;

    return vec3(
        +4.0767416621*l - 3.3077115913*m + 0.2309699292*s,
        -1.2684380046*l + 2.6097574011*m - 0.3413193965*s,
        -0.0041960863*l - 0.7034186147*m + 1.7076147010*s
    );
}

// Convert Oklab → OKHSL (simplified polar form)
vec3 oklab_to_okhsl(vec3 lab) {
    float h = atan(lab.z, lab.y) / (2.0*3.14159265); // hue in [−0.5,0.5]
    h = fract(h); // wrap to [0,1]
    float c = length(lab.yz);
    float l = lab.x; // perceptual lightness
    return vec3(h, c, l);
}

// Convert OKHSL → Oklab
vec3 okhsl_to_oklab(vec3 hsl) {
    float angle = hsl.x * 2.0 * 3.14159265;
    float a = cos(angle) * hsl.y;
    float b = sin(angle) * hsl.y;
    return vec3(hsl.z, a, b);
}

vec3 rotate_hue_okhsl(vec3 srgb, float hue_shift) {
    // 1. sRGB → linear
    vec3 linear = srgb_to_linear(srgb);

    // 2. linear → Oklab
    vec3 lab = linear_to_oklab(linear);

    // 3. Oklab → OKHSL
    vec3 hsl = oklab_to_okhsl(lab);

    // 4. rotate hue
    hsl.x = fract(hsl.x + hue_shift); // shift hue, wrap around [0,1]

    // 5. OKHSL → Oklab
    vec3 new_lab = okhsl_to_oklab(hsl);

    // 6. Oklab → linear RGB
    vec3 new_linear = oklab_to_linear(new_lab);

    // 7. linear → sRGB
    return linear_to_srgb(new_linear);
}
