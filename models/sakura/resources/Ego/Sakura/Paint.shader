shader_type spatial;
render_mode unshaded, cull_disabled;

// Sample the packaged albedo once, in the renderer's working colour space.
uniform sampler2D livery : hint_albedo;
varying vec3 car_normal;
varying float height;

void vertex() {
    car_normal = NORMAL;
    height = VERTEX.y;
}

void fragment() {
    vec3 n = normalize(car_normal);
    vec3 paint = texture(livery, UV).rgb;
    float luma = dot(paint, vec3(0.2126, 0.7152, 0.0722));
    paint = clamp(mix(vec3(luma), paint, 1.10), 0.0, 1.0);
    // Fixed softbox in model space. Both flanks use the same exposure.
    float top = smoothstep(-0.4, 0.95, n.y);
    float shoulder = 1.0 - smoothstep(0.0, 0.22, abs(n.y - 0.43));
    float shade = 0.69 + 0.235 * top + 0.065 * shoulder;
    shade += 0.042 * n.x + 0.043 * smoothstep(0.13, 0.68, height);
    shade = clamp(shade, 0.59, 0.975);
    ALBEDO = paint * (OUTPUT_IS_SRGB ? shade : shade * shade);
}
