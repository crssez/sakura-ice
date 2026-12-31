shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled;
uniform float flow = 0.0;
uniform float phase = 0.0;
uniform bool core = false;
varying float flicker;

void vertex() {
    float t = UV.x;
    float clock = TIME * 13.0 + phase;
    float wave = sin(18.0 * t - clock + 0.65 * sin(clock * 1.7 + UV.y * 3.0));
    flicker = wave;
    VERTEX.x *= 1.0 + 0.046 * sin(clock) + 0.026 * sin(2.37 * clock);
    VERTEX.yz *= 1.0 + 0.20 * wave + 0.10 * sin(UV.y * 5.0 - clock);
    VERTEX.y += t * (0.049 + 0.016 * sin(13.0*t-clock));
    VERTEX.z += t * 0.013 * sin(19.0*t - clock*1.43);
}

void fragment() {
    float t = UV.x;
    float ripple = 0.5 + 0.5 * flicker;
    vec3 cyan = mix(vec3(0.005,0.92,1.0),vec3(0.24,1.0,1.0),ripple);
    vec3 blue = mix(vec3(0.012,0.085,0.76),vec3(0.025,0.35,1.0),ripple);
    vec3 hue = core ? cyan : blue;
    float strength = core ? 0.98 : mix(0.09,0.78,smoothstep(0.26,0.74,t));
    ALBEDO = OUTPUT_IS_SRGB ? hue : hue*hue;
    ALPHA = flow * strength * (1.0 - smoothstep(0.64,1.0,t));
}
