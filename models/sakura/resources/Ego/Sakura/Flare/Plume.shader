shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never;

uniform float flow : hint_range(0.0,1.0) = 0.0;
uniform float phase = 0.0;

void fragment() {
    float t = UV.x;
    float y = 2.0*UV.y-1.0;
    float moving = t*(15.0-2.0*flow) - 7.0*TIME + phase;
    float wave = sin(moving + 0.6*sin(3.0*moving+y*6.0));
    float arc = 0.095*t*wave + 0.125*t*t*sin(1.76*moving+0.8);
    float radius = 0.23 + t*(0.49 + 0.12*wave);
    float d = abs(y-arc)/radius;
    float vapor = exp(-2.5*d*d);
    float filament = exp(-8.0*abs(d - 0.45 - 0.18*sin(1.8*moving+y*6.0)));
    float x = t + 0.042*wave;
    vec3 tone = mix(vec3(0.71,0.90,1.0),vec3(0.1,0.79,1.0),smoothstep(0.0,0.23,x));
    tone = mix(tone,vec3(0.07,0.28,0.94),smoothstep(0.19,0.54,x));
    tone = mix(tone,vec3(0.94,0.98,1.0),smoothstep(0.49,0.84,x));
    tone = mix(tone,vec3(1.0),0.4*filament);
    float fade = (1.0-smoothstep(0.59,1.0,t))*(1.0-smoothstep(0.73,1.0,abs(y)));
    ALBEDO = OUTPUT_IS_SRGB ? tone : pow(tone,vec3(2.2));
    ALPHA = flow*fade*(0.74*vapor + 0.24*filament)*(0.89+0.11*wave);
}
