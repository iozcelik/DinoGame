shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;

uniform bool submerged = false;
uniform float flow = 1.0;
uniform vec3 light_tint = vec3(1.);
varying float phase;

float grain(vec2 p) {
    vec3 q = fract(p.xyx * vec3(0.143,0.238,0.127));
    q += dot(q, q.yzx+21.42);
    return fract((q.x+q.y)*q.z);
}

float vapor(vec2 p) {
    vec2 f = floor(p);
    vec2 uv = smoothstep(vec2(0.), vec2(1.), fract(p));
    return mix(mix(grain(f),grain(f+vec2(1.,0.)),uv.x),
               mix(grain(f+vec2(0.,1.)),grain(f+1.),uv.x),uv.y);
}

void vertex() {
    phase = MODEL_MATRIX[3].x * 0.51 - MODEL_MATRIX[3].z * 0.76;
    if (submerged) {
        // Shafts widen towards the bottom of the reef.
        VERTEX.x *= 0.76 + UV.y * 0.61;
        VERTEX.x += 3.7 * UV.y;
    } else {
        VERTEX.x += 1.47 * sin(0.19 * TIME * flow + phase);
    }
}

void fragment() {
    float t = TIME * flow;
    float depth_fade = smoothstep(3.0, 11.0, -VERTEX.z);
    vec2 q = UV * 2.0 - 1.0;
    float soft = 1.0 - smoothstep(.43,1.,dot(q,q));
    if (submerged) {
        float u = UV.x * 3.25 + phase + t * 0.042;
        float flicker = vapor(vec2(u * 2.3, t * 0.136)) + vapor(vec2(u * 5.4, t * 0.057)) * 0.43;
        float shafts = smoothstep(0.41,1.16,flicker);
        ALBEDO = vec3(.58,1.0,.946);
        ALPHA = 0.237 * soft * shafts * depth_fade * (1.0-UV.y);
    } else {
        vec2 p = vec2(UV.x * 6.8, UV.y * 3.1) + phase;
        float mist = vapor(p) + 0.44 * vapor(p * 2.3 + t * .059) + .18 * vapor(p * 5.77);
        ALBEDO = mix(vec3(.684,.831,.889),vec3(1.,.996,.97),mist*0.816);
        ALPHA = soft * smoothstep(.21,1.06, mist - .27 * abs(q.y)) * depth_fade * .829;
    }
    ALBEDO *= light_tint;
}
