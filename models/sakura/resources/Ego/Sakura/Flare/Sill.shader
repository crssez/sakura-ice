shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never;

// Interpolate between fixed noise samples. Only the emitted color varies in time.
float sample_noise(vec2 p) {
    p.y = mod(p.y, 256.0);
    vec3 h = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973));
    h += dot(h, h.yzx + 19.19);
    return fract((h.x + h.y) * h.z);
}

float flicker(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(sample_noise(i), sample_noise(i + vec2(1.0, 0.0)), f.x),
               mix(sample_noise(i + vec2(0.0, 1.0)), sample_noise(i + vec2(1.0)), f.x), f.y);
}

void fragment() {
    float u = UV.x;
    float z = 0.45 + 1.03 * UV.y;
    float d = abs(z - 0.92);
    float ends = smoothstep(0.0, 0.065, u) * (1.0 - smoothstep(0.935, 1.0, u));
    float halo = exp(-4.6 * d) * (1.0 - smoothstep(0.33, 0.47, d));
    float ridge = exp(-29.0 * d);
    float pulse = flicker(vec2(9.0 * u, mod(TIME, 32.0) * 8.0));
    float brightness = mix(0.65, 1.0, smoothstep(0.10, 0.90, pulse));
    vec3 tint = mix(vec3(0.055, 0.52, 1.0), vec3(1.0, 0.22, 0.60), u);
    vec3 color = mix(tint, vec3(1.0), 0.30 * ridge) * brightness;
    ALBEDO = OUTPUT_IS_SRGB ? color : pow(color, vec3(2.2));
    ALPHA = ends * min(0.96, 0.58 * halo + 1.04 * ridge);
}
