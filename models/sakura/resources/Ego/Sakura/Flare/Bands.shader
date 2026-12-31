shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never;
uniform float flow = 0.0;
uniform float reach = 0.93;
uniform float phase = 0.0;
uniform float shock = 1.0;
varying float fade;
varying float heat;

void vertex() {
    // Each band has a short cylinder and an annulus for axial views.
    float kind = UV.y;
    float u = UV.x * 2.0 - 1.0;
    float t = fract((TIME + phase)*1.55 + kind/3.0);
    float x = (0.09 + 0.64*t)*reach;
    float r = mix(0.096,0.044,t);
    float width = 0.018;
    float thickness = 0.012;
    fade = 0.78 * smoothstep(0.0,0.12,t) * (1.0-smoothstep(0.75,1.0,t));
    heat = 0.83-0.70*t;
    if (kind > 3.5) {
        x = 0.057;
        float pulse = 0.5+0.5*sin(TIME*29.0+phase);
        r = 0.074+0.008*pulse;
        thickness = 0.061;
        width = 0.066;
        fade = 0.46 + 0.30*pulse;
        heat = 0.86;
    } else if (kind > 2.5) {
        x = 0.028 + shock*reach*0.82;
        r = 0.075 + 0.18*shock;
        width = 0.025;
        thickness = 0.019;
        fade = 0.9*(1.0-smoothstep(0.24,1.0,shock));
        heat = 0.54;
    }
    bool axial = VERTEX.x > 0.0;
    vec2 radial = VERTEX.yz;
    VERTEX.x = -x + (axial ? 0.0 : width*u);
    VERTEX.yz = radial*(r + (axial ? thickness*u : 0.0));
    VERTEX.y += 0.046*x;
}

void fragment() {
    float w = abs(UV.x*2.0 - 1.0);
    vec3 col = mix(vec3(0.01,0.19,0.95),vec3(0.43,1.0,1.0),heat*(1.0-w));
    ALBEDO = OUTPUT_IS_SRGB ? col : col*col;
    ALPHA = flow * fade * (1.0-smoothstep(0.0,1.0,w));
}
