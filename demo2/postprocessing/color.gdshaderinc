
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
