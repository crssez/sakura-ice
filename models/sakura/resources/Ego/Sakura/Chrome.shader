shader_type spatial;
render_mode unshaded, cull_disabled;

// View-space studio reflection for GLES2 displays without an environment map.
void fragment() {
    vec3 n = normalize(NORMAL);
    vec3 r = reflect(-normalize(VIEW), n);
    float h = r.y + 0.18*r.x;
    float sky = smoothstep(-0.14, 0.08, h);
    float silver = mix(0.30 + 0.33*abs(h), 0.85 - 0.33*h, sky);
    silver -= 0.18*(1.0 - smoothstep(0.025, 0.12, abs(h + 0.12)));
    silver += 0.32*(1.0 - smoothstep(0.02, 0.075, abs(h - 0.39)));
    silver += 0.36*(1.0 - smoothstep(0.022, 0.089, abs(r.x + 0.31*r.y - 0.48)));
    silver += 0.20*(1.0 - smoothstep(0.015, 0.07, abs(h + 0.63)));
    vec3 rgb = clamp(vec3(0.94,0.97,1.0)*silver, 0.0, 1.0);
    ALBEDO = OUTPUT_IS_SRGB ? rgb : pow(rgb,vec3(2.2));
}
