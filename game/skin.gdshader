shader_type spatial;
render_mode unshaded, cull_disabled;

uniform vec3 haze = vec3(0.62, 0.83, 0.88);
uniform float haze_start = 20.;
uniform float haze_end = 57.;
uniform vec3 shade_tint = vec3(0.99, 1., 1.);
varying vec3 local;
varying vec3 normal_local;
varying vec3 sun;

void vertex() {
    local = VERTEX;
    normal_local = NORMAL;
    sun = mat3(VIEW_MATRIX) * normalize(vec3(-0.68,0.78,0.42));
}
float rand2(vec2 x) {
    vec3 q = fract(x.xyx * vec3(0.124,0.116,0.167));
    q += dot(q,q.yzx+21.71);
    return fract((q.x+q.y)*q.z);
}
float cells(vec2 p) {
    p.y *= 1.16;
    p.x += step(1.,mod(floor(p.y),2.))*0.5;
    vec2 d = fract(p)-0.5;
    float dotcol = rand2(floor(p));
    float grain = (dotcol-.4)*.11;
    return grain + .047*(1.-smoothstep(.14,.53,length(d))) - .042*smoothstep(.43,.53,length(d));
}
void fragment() {
    vec3 n = normalize(NORMAL);
    vec3 weights = abs(normalize(normal_local));
    weights *= weights;
    vec3 p = local * 16.5;
    vec3 f = vec3(cells(p.yz),cells(p.xz),cells(p.xy));
    float skin = dot(f,weights) * (1.0 - smoothstep(13.,25.,-VERTEX.z));
    float light = smoothstep(-.52, .98, dot(n,sun));
    vec3 tone = mix(vec3(.49,.56,.59),vec3(1.19,1.11,.98),light);
    float rim = pow(1.0-clamp(dot(n,VIEW),0.,1.),3.4);
    float sparkle = pow(max(0.,dot(n,normalize(sun+VIEW))),25.);
    vec3 col = COLOR.rgb*(tone + skin + .05*sin(1.57*p.z+.48*p.y)) * shade_tint;
    col += vec3(1.,.91,.69)*(.15*rim+.117*sparkle);
    ALBEDO = mix(col,haze,smoothstep(haze_start,haze_end,-VERTEX.z));
}
