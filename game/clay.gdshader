shader_type spatial;
render_mode unshaded, cull_disabled;

// A soft, warm key and a cool sky fill, shared by the models and the scenery.
// The palette is authored in sRGB for the Compatibility renderer.
uniform vec3 haze = vec3(0.64, 0.92, 1.0);
uniform float haze_start = 25.0;
uniform float haze_end = 65.0;
uniform float luminosity = 1.0;
uniform float focus_distance = 0.0;
varying vec3 sun;

void vertex() {
    sun = mat3(VIEW_MATRIX) * normalize(vec3(-0.55, 0.85, 0.4));
}

void fragment() {
    vec3 n = normalize(NORMAL);
    float key = dot(n, sun);
    float wrap = smoothstep(-0.68, 0.94, key);
    vec3 shade = mix(vec3(0.62, 0.65, 0.76), vec3(1.09, 1.075, 1.01), wrap);
    float edge = pow(1.0 - clamp(dot(VIEW, n), 0.0, 1.0), 3.0);
    vec3 rgb = COLOR.rgb * shade * luminosity;
    rgb += vec3(0.95, 0.99, 1.0) * edge * (0.07 + 0.12 * wrap) * COLOR.a;
    rgb += vec3(1.0, 1.0, 0.93) * pow(max(dot(normalize(sun + VIEW), n), 0.0), 26.0) * 0.075 * COLOR.a;
    ALBEDO = mix(rgb, haze, smoothstep(haze_start, haze_end, -VERTEX.z));
}
