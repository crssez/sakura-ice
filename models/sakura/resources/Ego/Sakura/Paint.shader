shader_type spatial;
render_mode unshaded, cull_disabled;

uniform sampler2D livery : hint_albedo;
uniform float white_limit : hint_range(0.72, 0.96, 0.01) = 0.93;
varying vec3 car_normal;
varying vec3 closed_position;

void vertex() {
    car_normal = NORMAL;
    // Mesh vertices share the closed car basis before the hinge transforms.
    closed_position = VERTEX;
}

void fragment() {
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
