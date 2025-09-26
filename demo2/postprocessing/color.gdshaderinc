// sRGB -> Linear RGB
vec3 rgb_to_linear(vec3 c) {
    return pow(clamp(c, 0.0, 1.0), vec3(2.2));
}

// Linear RGB -> sRGB
vec3 linear_to_rgb(vec3 c) {
    return pow(clamp(c, 0.0, 1.0), vec3(1.0/2.2));
}

// RGB -> HSV
vec3 rgb_to_hsv(vec3 c) {
    c = clamp(c, 0.0, 1.0);
    float maxc = max(c.r, max(c.g, c.b));
    float minc = min(c.r, min(c.g, c.b));
    float delta = maxc - minc;

    float h = 0.0;
    if(delta > 0.00001) {
        if(maxc == c.r) h = mod((c.g - c.b) / delta, 6.0);
        else if(maxc == c.g) h = (c.b - c.r) / delta + 2.0;
        else h = (c.r - c.g) / delta + 4.0;
        h /= 6.0; // normalize 0..1
        if(h < 0.0) h += 1.0;
    }

    float s = (maxc <= 0.0) ? 0.0 : delta / maxc;
    float v = maxc;

    return vec3(clamp(h,0.0,1.0), clamp(s,0.0,1.0), clamp(v,0.0,1.0));
}

// HSV -> RGB
vec3 hsv_to_rgb(vec3 c) {
    float h = clamp(c.x, 0.0, 1.0) * 6.0;
    float s = clamp(c.y, 0.0, 1.0);
    float v = clamp(c.z, 0.0, 1.0);

    int i = int(floor(h));
    float f = h - float(i);
    float p = v * (1.0 - s);
    float q = v * (1.0 - s * f);
    float t = v * (1.0 - s * (1.0 - f));

    if(i == 0) return vec3(v, t, p);
    else if(i == 1) return vec3(q, v, p);
    else if(i == 2) return vec3(p, v, t);
    else if(i == 3) return vec3(p, q, v);
    else if(i == 4) return vec3(t, p, v);
    else return vec3(v, p, q);
}

// RGB -> HSL
vec3 rgb_to_hsl(vec3 c) {
    c = clamp(c, 0.0, 1.0);
    float maxc = max(c.r, max(c.g, c.b));
    float minc = min(c.r, min(c.g, c.b));
    float l = (maxc + minc) * 0.5;
    float h = 0.0;
    float s = 0.0;
    float delta = maxc - minc;

    if(delta > 0.00001) {
        s = (l < 0.5) ? delta / (maxc + minc) : delta / (2.0 - maxc - minc);
        if(maxc == c.r) h = (c.g - c.b) / delta + (c.g < c.b ? 6.0 : 0.0);
        else if(maxc == c.g) h = (c.b - c.r) / delta + 2.0;
        else h = (c.r - c.g) / delta + 4.0;
        h /= 6.0; // normalize 0..1
    }

    return vec3(clamp(h,0.0,1.0), clamp(s,0.0,1.0), clamp(l,0.0,1.0));
}

// HSL -> RGB
vec3 hsl_to_rgb(vec3 c) {
    float h = clamp(c.x, 0.0, 1.0);
    float s = clamp(c.y, 0.0, 1.0);
    float l = clamp(c.z, 0.0, 1.0);

    float r, g, b;

    if(s < 0.00001) {
        r = g = b = l; // achromatic
    } else {
        float q = (l < 0.5) ? l * (1.0 + s) : l + s - l * s;
        float p = 2.0 * l - q;

        float hk = h;
        float t[3];
        t[0] = hk + 1.0/3.0; // r
        t[1] = hk;           // g
        t[2] = hk - 1.0/3.0; // b

        for(int i=0; i<3; i++) {
            if(t[i] < 0.0) t[i] += 1.0;
            if(t[i] > 1.0) t[i] -= 1.0;

            if(t[i] < 1.0/6.0) t[i] = p + (q - p) * 6.0 * t[i];
            else if(t[i] < 1.0/2.0) t[i] = q;
            else if(t[i] < 2.0/3.0) t[i] = p + (q - p) * (2.0/3.0 - t[i]) * 6.0;
            else t[i] = p;
        }
        r = t[0]; g = t[1]; b = t[2];
    }

    return vec3(r, g, b);
}
