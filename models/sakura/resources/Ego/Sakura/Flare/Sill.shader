shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never;

// UV is continuous across the closed door and the fixed rocker panel.
void fragment() {
    float u = UV.x;
    float v = UV.y;
    float base = 0.14 + 0.13*u*u;
    float distance = abs(v-base);
    float flame = 0.0;
    for (int i=0; i<5; i++) {
        float j = float(i);
        float t = (u-0.035-0.15*j)/(0.175+0.026*j);
        float q = clamp(t,0.0,1.0);
        float curve = base + q*q*(0.57+0.028*j) + 0.10*sin(6.28*q);
        float width = (0.18 + 0.13*sin(q*3.14))*(1.0-q)+0.004;
        float d = abs(v-curve)/width;
        flame = max(flame,(1.0-smoothstep(0.35,1.3,d))*smoothstep(0.0,0.14,t)*(1.0-smoothstep(0.94,1.0,t)));
    }
    float band = 1.0-smoothstep(0.025,0.105,distance);
    float energy = max(flame,band);
    vec3 hue = mix(vec3(0.01,0.13,0.76),vec3(0.00,0.85,1.0),energy);
    hue = mix(hue,vec3(0.52,0.99,1.0),band*band);
    ALBEDO = OUTPUT_IS_SRGB ? hue : hue*hue;
    ALPHA = min(1.0,2.6*energy+0.53*exp(-9.0*distance))*smoothstep(0.0,0.07,u)*(1.0-smoothstep(0.92,1.0,u));
}
