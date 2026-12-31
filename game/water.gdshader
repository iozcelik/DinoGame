shader_type spatial;
render_mode cull_disabled, ambient_light_disabled, specular_disabled;
uniform vec3 water;
uniform vec3 fog;
uniform float flow = 1.;
uniform float clarity = 1.;
varying vec2 p;
varying vec3 vertical;
void vertex(){
    p = VERTEX.xz;
    vertical = mat3(VIEW_MATRIX)*vec3(0.,1.,0.);
}
float hash(vec2 v){
    vec3 q = fract(v.xyx*vec3(.141,.273,.115));
    q += dot(q, q.yzx+25.2);
    return fract((q.x+q.y)*q.z);
}
float ripple(vec2 v){
    vec2 pt = floor(v);
    vec2 f = smoothstep(vec2(0.),vec2(1.),fract(v));
    return mix(mix(hash(pt),hash(pt+vec2(1,0)),f.x),mix(hash(pt+vec2(0,1)),hash(pt+1.),f.x),f.y);
}
void fragment(){
    float t = TIME*flow;
    float a = ripple(p*vec2(.91,4.7)+vec2(t*.41,t*.8));
    float b = ripple(p*vec2(2.69,9.1)+vec2(-t*.53,t*1.13));
    float wave = sin(p.y*12.+p.x*3.+6.*a-2.45*t);
    float reflection = 1.-max(0.,dot(VIEW,vertical));
    float distance_m = max(0.,-VERTEX.z);
    float deep = smoothstep(.96,1.13,length(p/vec2(115.,90.)));
    float shine = pow(max(0.,(a*.51+b*.49)+wave*.142),8.);
    vec3 col = mix(water*.73, fog*vec3(.751,.91,1.),clamp(reflection*.65+b*.21+.105*wave-.189*deep,0.,1.));
    col += vec3(1.,.937,.817)*shine*(1.-smoothstep(12.,42.,distance_m));
    float fade = smoothstep(23.*clarity,129.*clarity,distance_m);
    EMISSION = mix(col*.672,fog,fade);
    ALBEDO = col*(1.-fade);
}
void light(){
    DIFFUSE_LIGHT += vec3(.423,.414,.389) * ATTENUATION;
}
