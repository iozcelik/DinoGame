shader_type spatial;
render_mode ambient_light_disabled, specular_disabled, cull_disabled;

uniform sampler2D atlas : source_color, filter_linear_mipmap, repeat_disable;
uniform vec3 grass;
uniform vec3 sand;
uniform vec3 fog;
uniform vec3 light_tint;
uniform bool undersea = false;
uniform float flow = 1.;
uniform float clarity = 1.;
uniform float wet = 0.;
varying vec2 p;
varying float incline;

void vertex(){
    COLOR = clamp(CUSTOM0, 0., 1.);
    p = VERTEX.xz;
    incline = NORMAL.y;
}

vec3 material(vec2 v, vec2 quadrant) {
    vec2 u = abs(fract(v*.5)*2.-1.);
    return texture(atlas, quadrant + u*.478 + .011).rgb;
}

void fragment(){
    float time = TIME*flow;
    float distance_m = max(0., -VERTEX.z);
    vec2 uv = p + vec2(.19,.13)*sin(p.yx*.82);
    vec3 moss = material(uv*.196,vec2(0.));
    vec3 soil = material(uv*.247,vec2(.5,0.));
    vec3 strata = material(uv.yx*.126,vec2(0.,.5));
    float color = material(uv*.025,vec2(0.)).g;
    float grain = soil.g-.389;
    float trail = smoothstep(.17,.84,COLOR.r + .77*grain+.53*(color-.35));
    float coast = smoothstep(.15,.83,COLOR.g + grain*.4);
    float grit = mix(.91,1.11,COLOR.b)+.75*(color-.36);
    vec3 ground = moss*grass*grit;
    vec3 path = soil * sand;
    vec3 dry = mix(path, path*vec3(1.29,1.36,1.49),coast);
    vec3 base = mix(ground,dry,max(trail,coast));
    float rock = 1. - smoothstep(.727,.959,incline+.24*grain);
    base = mix(base, strata*.95, rock);
    if(undersea){
        vec2 w = p*.43 + vec2(.048,.034)*time;
        vec2 curve = sin(w.yx*1.7 + time*.472);
        float a = material(w*.44+curve*.113,vec2(0.,.5)).r;
        float b = material(w.yx*.73+time*.026,vec2(0.,.5)).g;
        float caustic = pow(1.-smoothstep(.0,.121,abs(a+.78*b-.789)),3.);
        float ripple = sin(9.*p.x+4.*p.y+color*21.+a);
        vec3 bed = mix(vec3(.158,.38,.333),vec3(.58,.697,.584),clamp(.5*trail+COLOR.b+color-.44,0.,1.));
        base = bed*(.799+.51*soil.g+.038*ripple) + vec3(.091,.161,.149)*caustic;
    }
    float shadow = smoothstep(.16,.83,COLOR.a+.21*sin(dot(p,vec2(.078,.13))+time*.117));
    base *= light_tint * mix(vec3(.772,.84,.861),vec3(1.18,1.14,1.07),shadow);
    float haze = smoothstep((undersea ? 8. : 15.)*clarity,(undersea ? 48. : 129.)*clarity, distance_m);
    if(!undersea && wet > .0){
        float pool = smoothstep(.23,.43,.68-color+.26*grain)*smoothstep(.82,.96,incline)*wet;
        base *= 1.-wet*.11;
        base = mix(base,fog*vec3(.58,.69,.8),pool*.55);
    }
    EMISSION = mix(base*vec3(.417,.488,.568), fog, haze);
    ALBEDO = base * (1.-haze);
}

void light(){
    DIFFUSE_LIGHT += vec3(.764,.645,.482) * ATTENUATION * clamp(dot(NORMAL,LIGHT)+.133,0.,1.);
}
