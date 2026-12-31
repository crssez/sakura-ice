shader_type spatial;
render_mode unshaded, cull_disabled;

uniform float travel = 0.0;

void vertex() {
    // UV.x identifies the lower skin. Let it nest flush as the blade seats.
    VERTEX.y -= UV.x * 0.018 * smoothstep(0.0, 0.60, travel);
}

void fragment() {
    if (travel < 0.04) { discard; }
    vec3 c = mix(vec3(0.105, 0.165, 0.235), vec3(0.35, 0.54, 0.65), 1.0 - UV.x);
    if (UV.y > 0.5 && UV.x < 0.32) {
        c = vec3(0.16, 0.81, 1.0);
    }
    ALBEDO = OUTPUT_IS_SRGB ? c : c * c;
}
