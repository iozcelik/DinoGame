shader_type sky;

uniform vec3 horizon;
uniform vec3 zenith;
uniform float flow = 1.0;
uniform bool submerged = false;

float hash(vec2 p) {
    vec3 q = fract(p.xyx * vec3(.127,.193,.171));
    q += dot(q, q.yzx + 15.09);
    return fract((q.x + q.y)*q.z);
}
float mist(vec2 v) {
    vec2 i = floor(v);
    vec2 u = smoothstep(vec2(0.),vec2(1.), fract(v));
    return mix(mix(hash(i),hash(i+vec2(1.,0.)),u.x),mix(hash(i+vec2(0.,1.)),hash(i+1.),u.x),u.y);
}
void sky(){
    vec3 v = EYEDIR;
    float h = max(0., v.y);
    float time = TIME * flow;
    vec3 gradient = mix(horizon, zenith, smoothstep(.0,.68,sqrt(h)));
    vec2 uv = v.xz/(h+.088);
    if (submerged) {
        float ripple = mist(vec2(uv.x*2.,uv.y*6.)+time*.26);
        vec3 surface = mix(zenith,vec3(.66,1.,.99),smoothstep(.45,.89,ripple));
        gradient = mix(gradient, surface, smoothstep(.03,.36,h)*.48);
        gradient += vec3(.06,.136,.164)*pow(max(0.,sin(9.*v.x+h*2.5+0.13*time)),5.);
    } else {
        float a = mist(uv*1.12+vec2(time*.018,0.));
        a += .38*mist(uv*2.94+time*.024) + .14*mist(uv*9.8);
        float cloud = smoothstep(.73,1.05,a)*smoothstep(.02,.24,h);
        float disk = max(0.,dot(v,normalize(vec3(-.52,.379,-.883))));
        gradient = mix(gradient,vec3(1.,.981,.925),cloud*.8);
        gradient += vec3(1.,.81,.49)*(.21*pow(disk,12.) + .61*pow(disk,680.));
    }
    COLOR = gradient;
}
