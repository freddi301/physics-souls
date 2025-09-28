// Constants for sRGB to linear RGB conversion
const float SRGB_THRESHOLD = 0.04045;
const float GAMMA = 2.4;
const float INVERSE_GAMMA = 1.0 / GAMMA;
const float GAMMA_SLOPE = 12.92;
const float GAMMA_OFFSET = 0.055;

vec3 linear_to_srgb(vec3 c) {
    return mix(GAMMA_SLOPE * c, (1.0 + GAMMA_OFFSET) * pow(c, vec3(INVERSE_GAMMA)) - GAMMA_OFFSET, step(SRGB_THRESHOLD, c));
}

vec3 srgb_to_linear(vec3 c) {
    return mix(c / GAMMA_SLOPE, pow((c + GAMMA_OFFSET) / (1.0 + GAMMA_OFFSET), vec3(GAMMA)), step(SRGB_THRESHOLD, c));
}

vec3 linear_to_oklab(vec3 linear)
{
    const mat3 im1 = mat3(vec3(0.4121656120, 0.2118591070, 0.0883097947),
                          vec3(0.5362752080, 0.6807189584, 0.2818474174),
                          vec3(0.0514575653, 0.1074065790, 0.6302613616));
                       
    const mat3 im2 = mat3(vec3(+0.2104542553, +1.9779984951, +0.0259040371),
                          vec3(+0.7936177850, -2.4285922050, +0.7827717662),
                          vec3(-0.0040720468, +0.4505937099, -0.8086757660));
                       
    vec3 lms = im1 * linear;
            
    return im2 * (sign(lms) * pow(abs(lms), vec3(1.0/3.0)));
}

vec3 oklab_to_linear(vec3 oklab)
{
    const mat3 m1 = mat3(vec3(+1.000000000, +1.000000000, +1.000000000),
                         vec3(+0.396337777, -0.105561346, -0.089484178),
                         vec3(+0.215803757, -0.063854173, -1.291485548));
                       
    const mat3 m2 = mat3(vec3(+4.076724529, -1.268143773, -0.004111989),
                         vec3(-3.307216883, +2.609332323, -0.703476310),
                         vec3(+0.230759054, -0.341134429, +1.706862569));
    vec3 lms = m1 * oklab;
    
    return m2 * (lms * lms * lms);
}

vec3 oklab_rotate_hue(vec3 c, float angle) {
    mat2 rotation = mat2(vec2(cos(angle), -sin(angle)), vec2(sin(angle), cos(angle)));
    c.yz = rotation * c.yz;
    return c;
}

vec3 alter_oklab(
    vec3 c, 
    float hue_shift,          // radians, hue rotation
    float saturation_factor,  // multiplier for chroma
    float saturation_shift,   // additive shift for chroma
    float lightness_factor,   // multiplier for L
    float lightness_shift     // additive shift for L
) {
    float L = c.x;
    float a = c.y;
    float b = c.z;

    // Convert to polar form
    float C = length(c.yz);     
    float h = atan(b, a);       

    // Apply modifications
    L = L * lightness_factor + lightness_shift;
    C = C * saturation_factor + saturation_shift;
    h += hue_shift;

    // No clamping: HDR/extended gamut allowed
    return vec3(L, C * cos(h), C * sin(h));
}

vec3 alter_oklab_clamped(
    vec3 c, 
    float hue_shift,          // radians, hue rotation
    float saturation_factor,  // multiplier for chroma
    float saturation_shift,   // additive shift for chroma
    float lightness_factor,   // multiplier for L
    float lightness_shift     // additive shift for L
) {
    float L = c.x;
    float a = c.y;
    float b = c.z;

    // Convert to polar chroma/hue
    float C = length(c.yz);
    float h = atan(b, a);

    // Apply adjustments
    L = L * lightness_factor + lightness_shift;
    C = C * saturation_factor + saturation_shift;
    h += hue_shift;

    // Clamp to perceptual range
    L = clamp(L, 0.0, 1.0);    // Lightness always [0..1]
    C = max(C, 0.0);           // No negative chroma

    // Reconstruct a/b
    return vec3(L, C * cos(h), C * sin(h));
}


