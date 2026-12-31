shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never;

// UV runs from the front wheel to the rear wheel, then away from the sill.
void fragment() {
    float u = UV.x;
    float x = u*6.0 - 0.36;
    float root = 0.245 + 0.025*sin(5.0*u);
    // Warp distance around the original moving crest, preserving the tips.
    float z = 0.45 + 1.03 * UV.y;
    float dz = z - (0.74 + 0.74 * root);
    float v = root + dz / 1.48;
    v = mix(v, (z - 0.74) / 0.74, smoothstep(0.07, 0.48, dz));
    float envelope = smoothstep(0.0, 0.14, u)*(1.0-smoothstep(0.76, 1.0, u));
    float glow = envelope * exp(-6.8*abs(v-root));
    float ridge = envelope * exp(-43.0*abs(v-root));
    float ice = 0.0;
    for (int i=0; i<5; i++) {
        float j = float(i);
        float t = (x-0.86*j)/(1.56+0.21*sin(3.1*j+1.0));
        float q = clamp(t,0.0,1.0);
        float curve = root+(0.35+0.12*sin(2.45*j)+0.18*u)*q*q + 0.068*sin(q*6.28);
        float span = (0.074+0.052*sin(3.14*q))*(1.0-q)+0.002;
        float d = abs(v-curve)/span;
        float fade = smoothstep(0.0,0.17,t)*(1.0-smoothstep(0.85,1.0,t));
        ice = max(ice, fade*(0.64*exp(-d*d)+0.36*exp(-5.0*abs(d-0.8))));
    }
    float light = min(1.0,ridge+ice);
    vec3 color = mix(vec3(0.025,0.31,0.89),vec3(0.14,0.78,1.0),smoothstep(0.08,0.6,light));
    color = mix(color,vec3(0.8,0.985,1.0),smoothstep(0.52,1.0,light));
    ALBEDO = OUTPUT_IS_SRGB ? color : pow(color,vec3(2.2));
    ALPHA = min(0.94,0.58*glow+1.04*light)*(1.0-smoothstep(0.9,1.0,u))*smoothstep(0.0,0.095,v)*(1.0-smoothstep(0.88,1.0,v));
}
