shader_type spatial;
render_mode unshaded, cull_disabled;

// A soft, warm key and a cool sky fill, shared by the models and the scenery.
// The palette is authored in sRGB for the Compatibility renderer.
uniform vec3 haze = vec3(0.64, 0.92, 1.0);
uniform float haze_start = 25.0;
uniform float haze_end = 65.0;
uniform float luminosity = 1.0;
uniform float focus_distance = 0.0;
uniform float wind = 0.0;
uniform float flutter = 0.0;
varying vec3 sun;

void vertex() {
    COLOR = clamp(CUSTOM0, 0., 1.);
    sun = mat3(VIEW_MATRIX) * normalize(vec3(-0.55, 0.85, 0.4));
    if (wind > 0.) {
        vec3 pos = (MODEL_MATRIX * vec4(VERTEX,1.)).xyz;
        float sway = sin(TIME * 1.72 + pos.x * .573 + pos.z * .341);
        sway += .25 * sin(TIME * 3.52 - pos.z * 1.38);
        VERTEX.x += sway * wind * smoothstep(0.,1.43,VERTEX.y);
        VERTEX.z += (sway - .4) * wind * .41 * max(0.,VERTEX.y);
    }
    if (flutter > 0.) {
        VERTEX.z += sin(TIME * 10.3 + VERTEX.x * 4.27 + MODEL_MATRIX[3].x)
            * flutter * smoothstep(.09,.7,-VERTEX.x);
    }
}

void fragment() {
    // Thin out foliage caught between the camera and the player's face.
    // Keep the overhead sun's orthographic shadow map intact.
    if (PROJECTION_MATRIX[3][3] == 0.0 && -VERTEX.z < focus_distance * .79) {
        float central = 1. - smoothstep(.22,.49,length(SCREEN_UV-vec2(.5,.55)));
        float near_fade = (1. - smoothstep(.58,.79,-VERTEX.z/focus_distance)) * central;
        float threshold = fract(52.982 * fract(dot(floor(FRAGCOORD.xy),vec2(.06711,.005837))));
        if (threshold < near_fade) discard;
    }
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
