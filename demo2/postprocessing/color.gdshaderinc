
vec3 rgb2hsv(vec3 c) {
    float cmax = max(c.r, max(c.g, c.b));
    float cmin = min(c.r, min(c.g, c.b));
    float delta = cmax - cmin;

    float h = 0.0;
    if (delta > 0.00001) {
        if (cmax == c.r) {
            h = mod((c.g - c.b) / delta, 6.0);
        } else if (cmax == c.g) {
            h = ((c.b - c.r) / delta) + 2.0;
        } else {
            h = ((c.r - c.g) / delta) + 4.0;
        }
        h /= 6.0; // normalize to [0,1]
        if (h < 0.0) h += 1.0;
    }

    float s = (cmax <= 0.0) ? 0.0 : delta / cmax;
    float v = cmax;

    return vec3(h, s, v);
}

vec3 hsv2rgb(vec3 c) {
    float h = c.x * 6.0; // sector 0..6
    float s = c.y;
    float v = c.z;

    int i = int(floor(h));
    float f = h - float(i);

    float p = v * (1.0 - s);
    float q = v * (1.0 - s * f);
    float t = v * (1.0 - s * (1.0 - f));

    vec3 rgb;

    if (i == 0) rgb = vec3(v, t, p);
    else if (i == 1) rgb = vec3(q, v, p);
    else if (i == 2) rgb = vec3(p, v, t);
    else if (i == 3) rgb = vec3(p, q, v);
    else if (i == 4) rgb = vec3(t, p, v);
    else rgb = vec3(v, p, q);

    return rgb;
}

vec3 rgb2hsl(vec3 c) {
    float maxc = max(c.r, max(c.g, c.b));
    float minc = min(c.r, min(c.g, c.b));
    float delta = maxc - minc;

    float h = 0.0;
    float s = 0.0;
    float l = (maxc + minc) * 0.5; // lightness

    if (delta > 0.00001) {
        if (l < 0.5)
            s = delta / (maxc + minc);
        else
            s = delta / (2.0 - maxc - minc);

        if (maxc == c.r) {
            h = (c.g - c.b) / delta;
            if (c.g < c.b) h += 6.0;
        } else if (maxc == c.g) {
            h = (c.b - c.r) / delta + 2.0;
        } else {
            h = (c.r - c.g) / delta + 4.0;
        }
        h /= 6.0; // normalize to [0,1]
    }

    return vec3(h, s, l);
}

float hue2rgb(float p, float q, float t) {
    if (t < 0.0) t += 1.0;
    if (t > 1.0) t -= 1.0;
    if (t < 1.0/6.0) return p + (q - p) * 6.0 * t;
    if (t < 1.0/2.0) return q;
    if (t < 2.0/3.0) return p + (q - p) * (2.0/3.0 - t) * 6.0;
    return p;
}

vec3 hsl2rgb(vec3 c) {
    float h = c.x;
    float s = c.y;
    float l = c.z;

    float r, g, b;

    if (s < 0.00001) {
        // achromatic (gray)
        r = g = b = l;
    } else {
        float q = (l < 0.5) ? (l * (1.0 + s)) : (l + s - l * s);
        float p = 2.0 * l - q;
        r = hue2rgb(p, q, h + 1.0/3.0);
        g = hue2rgb(p, q, h);
        b = hue2rgb(p, q, h - 1.0/3.0);
    }

    return vec3(r, g, b);
}

// --- Convert linear RGB to OKLab ---
vec3 rgb2oklab(vec3 c) {
    const mat3 M1 = mat3(
        vec3(0.4122214708, 0.5363325363, 0.0514459929),
        vec3(0.2119034982, 0.6806995451, 0.1073969566),
        vec3(0.0883024619, 0.2817188376, 0.6299787005)
    );
    vec3 lms = M1 * c;
    lms = pow(lms, vec3(1.0/3.0));
    const mat3 M2 = mat3(
        vec3(0.2104542553, 0.7936177850, -0.0040720468),
        vec3(1.9779984951, -2.4285922050, 0.4505937099),
        vec3(0.0259040371, 0.7827717662, -0.8086757660)
    );
    return M2 * lms;
}

// --- Convert OKLab to linear RGB ---
vec3 oklab2rgb(vec3 c) {
    const mat3 M1 = mat3(
        vec3(1.0000000,  0.3963377774,  0.2158037573),
        vec3(1.0000000, -0.1055613458, -0.0638541728),
        vec3(1.0000000, -0.0894841775, -1.2914855480)
    );
    vec3 lms = M1 * c;
    lms = lms * lms * lms;
    const mat3 M2 = mat3(
        vec3(4.0767416621, -3.3077115913, 0.2309699292),
        vec3(-1.2684380046,  2.6097574011, -0.3413193965),
        vec3(-0.0041960863, -0.7034186147, 1.7076147010)
    );
    return M2 * lms;
}


