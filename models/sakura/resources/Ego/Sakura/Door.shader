shader_type spatial;
render_mode unshaded, cull_disabled;

uniform sampler2D livery : hint_albedo;
uniform float white_limit : hint_range(0.72, 0.96, 0.01) = 0.93;
uniform bool liner = false;
varying float outer_view;
varying vec3 car_normal;
varying vec3 closed_position;

void vertex() {
    // Local +Z points out on the right door and in on the left.
    vec3 outward = MODELVIEW_MATRIX[2].xyz * sign(VERTEX.z);
    // Use the hinge plane for the entire door, including the curved returns.
    vec3 to_eye = -(MODELVIEW_MATRIX * vec4(0.844, 0.633, 0.80 * sign(VERTEX.z), 1.0)).xyz;
    outer_view = mix(dot(outward, to_eye), outward.z, PROJECTION_MATRIX[3][3]);
    car_normal = NORMAL;
    // Mesh vertices share the closed car basis before the hinge transforms.
    closed_position = VERTEX;
}

// Closed-space distances in metres keep the welt attached to both hinged panels.
vec3 trim(vec2 p, vec3 n) {
    float top = 0.774 - 0.062*p.x - p.y;
    float bottom = p.y - 0.201 + 0.052*p.x;
    float back = min(p.x + 0.433, 0.90*p.x + 0.43*p.y + 0.115);
    back = min(back, 0.41*p.x + 0.91*p.y - 0.124);
    float front = min(0.863 - p.x, 1.066 - 0.62*p.x - 0.8*p.y);
    float border = min(min(top, bottom), min(back, front));
    float welt = 1.0 - smoothstep(0.002, 0.005, abs(border - 0.026));
    float inset = smoothstep(0.031, 0.044, border);
    float shade = 0.85 + 0.18*n.y + 0.12*smoothstep(0.22,0.72,p.y);
    vec3 panel = mix(vec3(0.085,0.096,0.116),vec3(0.155,0.17,0.195),inset);
    panel *= 1.0 - 0.22*smoothstep(0.12,0.135,top);
    panel += vec3(0.062,0.069,0.080)*(1.0-smoothstep(0.001,0.007,abs(top-0.12)))*inset;
    return panel*shade + vec3(0.25,0.27,0.29)*welt;
}

void fragment() {
    // The turned edges have front-facing triangles even from the cabin.
    if (liner || outer_view < -0.0001) {
        vec3 lining = trim(closed_position.xy, normalize(car_normal));
        ALBEDO = OUTPUT_IS_SRGB ? lining : pow(lining, vec3(2.2));
    } else {
        vec3 n = normalize(car_normal);
        vec3 paint = texture(livery, UV).rgb;
        float lum = dot(paint, vec3(0.2126, 0.7152, 0.0722));
        float hi = max(max(paint.r, paint.g), paint.b);
        float lo = min(min(paint.r, paint.g), paint.b);
        float neutral = 1.0 - smoothstep(0.018, 0.090, hi - lo);
        float base = neutral * smoothstep(0.74, 0.92, lo);
        paint = clamp(mix(vec3(lum), paint, 1.10), 0.0, 1.0);

        float top = smoothstep(-0.18, 1.0, n.y);
        float shoulder = 1.0 - smoothstep(0.0, 0.21, abs(n.y - 0.43));
        float height = smoothstep(0.13, 0.68, closed_position.y);
        float relief = clamp(0.903 + 0.068 * top + 0.025 * shoulder + 0.008 * n.x + 0.029 * height, 0.88, 1.0);
        float ink = clamp(0.69 + 0.235 * smoothstep(-0.4, 0.95, n.y)
            + 0.065 * shoulder + 0.042 * n.x + 0.043 * height, 0.59, 0.975);
        float white = white_limit * relief;
        float shade = mix(ink, white, base);
        // Cool only the low-chroma base. Keep the printed ink curve intact.
        float shadow = base * (1.0 - smoothstep(0.88, 1.0, relief));
        vec3 light = shade * mix(vec3(1.0), vec3(0.988, 1.0, 1.012), shadow);
        vec3 rgb = paint * (OUTPUT_IS_SRGB ? light : light * light);
        float ceiling = OUTPUT_IS_SRGB ? 0.91764 : 0.823;
        ALBEDO = min(rgb, vec3(mix(1.0, ceiling, smoothstep(0.0, 0.9, base))));
    }
}
