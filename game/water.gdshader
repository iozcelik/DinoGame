shader_type spatial;
render_mode cull_disabled, ambient_light_disabled, specular_disabled;
uniform vec2 origin = vec2(0.);
uniform bool wild = false;
const float RAD = 6.28318530718 / 4096.;
uniform vec3 water;
uniform vec3 fog;
uniform float flow = 1.;
uniform float clarity = 1.;
varying vec2 p;
varying vec3 vertical;
void vertex(){
    p = VERTEX.xz + origin;
    vertical = mat3(VIEW_MATRIX)*vec3(0.,1.,0.);
}
float hash(vec2 v){
    vec3 q = fract(v.xyx*vec3(.141,.273,.115));
    q += dot(q, q.yzx+25.2);
    return fract((q.x+q.y)*q.z);
}
float ripple(vec2 v, vec2 period){
    vec2 pt = floor(v);
    vec2 f = smoothstep(vec2(0.),vec2(1.),fract(v));
    vec2 lo = wild ? mod(pt, period) : pt;
    vec2 hi = wild ? mod(pt+1., period) : pt+1.;
    return mix(mix(hash(lo),hash(vec2(hi.x,lo.y)),f.x),mix(hash(vec2(lo.x,hi.y)),hash(hi),f.x),f.y);
}
void fragment(){
    float t = TIME*flow;
    vec2 a_steps = vec2(3727.,19251.);
    vec2 b_steps = vec2(11018.,37274.);
    float a = ripple(p*(wild ? a_steps/4096. : vec2(.91,4.7))+vec2(t*.41,t*.8), a_steps);
    float b = ripple(p*(wild ? b_steps/4096. : vec2(2.69,9.1))+vec2(-t*.53,t*1.13), b_steps);
    float wave = sin(dot(p, wild ? vec2(1956.,7823.)*RAD : vec2(3.,12.))+6.*a-2.45*t);
    float reflection = 1.-max(0.,dot(VIEW,vertical));
    float distance_m = max(0.,-VERTEX.z);
    float deep = smoothstep(.96,1.13,length(p/vec2(115.,90.)));
    float shine = pow(max(0.,(a*.51+b*.49)+wave*.142),8.);
    vec3 col = mix(water*.73, fog*vec3(.751,.91,1.),clamp(reflection*.65+b*.21+.105*wave-.189*deep,0.,1.));
    if (wild) {
        col *= vec3(.83,.93,.92);
        shine = min(.41,shine*.49);
    }
    col += vec3(1.,.937,.817)*shine*(1.-smoothstep(12.,42.,distance_m));
    float fade = smoothstep(23.*clarity,129.*clarity,distance_m);
    EMISSION = mix(col*.672,fog,fade);
    ALBEDO = col*(1.-fade);
}
void light(){
    DIFFUSE_LIGHT += vec3(.423,.414,.389) * ATTENUATION;
}
