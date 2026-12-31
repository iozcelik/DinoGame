shader_type sky;

uniform sampler2D bank : source_color, filter_linear_mipmap, repeat_disable;
uniform vec3 horizon;
uniform vec3 daylight = vec3(1.);
uniform vec3 zenith;
uniform float flow = 1.0;
uniform bool submerged = false;
uniform float night = 0.;
uniform float veil = 0.;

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
        gradient *= mix(vec3(1.),vec3(.49,.67,.92),night*smoothstep(.0,.25,h));
    } else {
        float lon = atan(v.x,-v.z)/6.283185 + .527 + .00081*time;
        float u = abs(fract(lon*2.)*2.-1.);
        float d = clamp(1. - h*1.43,0.,1.);
        vec3 clouds = texture(bank,vec2(u,d)).rgb * daylight;
        gradient = mix(gradient, clouds,smoothstep(-.01,.053,v.y)*(1.-smoothstep(.51,.765,h)));
        float disk = max(0.,dot(v,normalize(vec3(-.69,.61,.44))));
        gradient += daylight * vec3(1.,.81,.49)*(.31*pow(disk,15.) + .77*pow(disk,680.));
        if (night > .001) {
            vec2 map = vec2(atan(v.x,-v.z), v.y)*145.;
            float seed = hash(floor(map));
            float star = smoothstep(.966,1.,seed)*(1.-smoothstep(.039,.21,length(fract(map)-.5)));
            float moon = distance(v,normalize(vec3(.435,.385,-1.)));
            float glow = (1.-smoothstep(.032,.216,moon))*.19;
            vec3 dark = mix(vec3(.018,.057,.141),horizon,1.-smoothstep(0.,.64,h));
            dark += vec3(.88,.979,1.)*(glow + .86*(1.-smoothstep(.045,.048,moon)) + star*smoothstep(.036,.177,h));
            gradient = mix(gradient, dark, night*.89);
        }
    }
    COLOR = mix(gradient,horizon,veil*.64);
}
