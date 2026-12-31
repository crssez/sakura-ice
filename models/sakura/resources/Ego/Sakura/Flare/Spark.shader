shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never;
uniform float flow = 0.0;
varying float life;

void vertex() {
    life = INSTANCE_CUSTOM.y;
}

void fragment() {
    // The crossed strips follow the velocity, UV.y runs from tail to head.
    float u = UV.y;
    float w = abs(2.0 * UV.x - 1.0);
    float edge = 1.0 - smoothstep(0.02, 0.18 + 0.82 * u, w);
    float body = smoothstep(0.0, 0.72, u) * (1.0 - smoothstep(0.88, 1.0, u));
    float heat = smoothstep(0.0, 0.92, life + 0.24 * (1.0-u));
    vec3 col = mix(vec3(0.71,1.0,1.0),vec3(0.01,0.21,0.89),heat);
    ALBEDO = OUTPUT_IS_SRGB ? col : col*col;
    ALPHA = flow * edge * body * (1.0 - smoothstep(0.64,0.98,life));
}
