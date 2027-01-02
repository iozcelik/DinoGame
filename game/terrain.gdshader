shader_type spatial;
render_mode ambient_light_disabled, specular_disabled, cull_disabled;

uniform sampler2D atlas : source_color, filter_linear_mipmap, repeat_disable;
uniform vec3 grass;
uniform vec3 sand;
uniform vec3 fog;
uniform vec3 light_tint;
uniform bool wild = false;
// Mirrored atlas lookups repeat every 2 UV units. The wrapped camera
// origin repeats every 4096 metres, including below the waterline.
const float RAD = 6.28318530718 / 4096.;
const float UV_UNIT = 1. / 2048.;
uniform vec2 origin = vec2(0.);
uniform bool undersea = false;
uniform float flow = 1.;
uniform float clarity = 1.;
uniform float wet = 0.;
varying vec2 p;
varying float incline;

void vertex(){
    COLOR = clamp(CUSTOM0, 0., 1.);
    p = (MODEL_MATRIX * vec4(VERTEX, 1.)).xz + origin;
    incline = NORMAL.y;
}

vec3 material(vec2 v, vec2 quadrant) {
    vec2 u = abs(fract(v*.5)*2.-1.);
    return texture(atlas, quadrant + u*.478 + .011).rgb;
}

void fragment(){
    float time = TIME*flow;
    float distance_m = max(0., -VERTEX.z);
    vec2 uv = p + vec2(.19,.13)*sin(p.yx*(wild ? 535.*RAD : .82));
    vec3 moss = material(uv*(wild ? 402.*UV_UNIT : .196),vec2(0.));
    vec3 soil = material(uv*(wild ? 506.*UV_UNIT : .247),vec2(.5,0.));
    vec3 strata = material(uv.yx*(wild ? 258.*UV_UNIT : .126),vec2(0.,.5));
    float color = material(uv*(wild ? 51.*UV_UNIT : .025),vec2(0.)).g;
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
        vec2 current = vec2(.048,.034)*time;
        vec2 bend = p.yx*(wild ? 477.*RAD : .731);
        vec2 curve = sin(bend + current.yx*1.7 + time*.472);
        vec2 a_uv = p*(wild ? 387.*UV_UNIT : .1892) + current*.44 + curve*.113;
        vec2 b_uv = p.yx*(wild ? 643.*UV_UNIT : .3139) + current.yx*.73 + time*.026;
        float a = material(a_uv,vec2(0.,.5)).r;
        float b = material(b_uv,vec2(0.,.5)).g;
        float caustic = pow(1.-smoothstep(.0,.121,abs(a+.78*b-.789)),3.);
        float ripple = sin(dot(p, wild ? vec2(5867.,2608.)*RAD : vec2(9.,4.))+color*21.+a);
        vec3 bed = mix(vec3(.158,.38,.333),vec3(.58,.697,.584),clamp(.5*trail+COLOR.b+color-.44,0.,1.));
        base = bed*(.799+.51*soil.g+.038*ripple) + vec3(.091,.161,.149)*caustic;
    }
    if (wild) {
        float zone = floor(UV.x + .5);
        vec3 tint = vec3(1.);
        if (zone == 1.) tint = vec3(1.43,.897,.725);
        if (zone == 2.) tint = vec3(.891,1.136,1.055);
        if (zone == 3.) tint = vec3(.72,.98,.97);
        if (zone == 4.) tint = vec3(.94,.918,1.09);
        if (zone == 5.) tint = vec3(1.267,1.059,.807);
        base *= mix(vec3(1.), tint, UV.y);
        float bank = smoothstep(.3,.62,COLOR.g) * (1.-smoothstep(.84,.94,COLOR.g));
        if(!undersea) base *= 1.-.19*bank;
    }
    float shadow = smoothstep(.16,.83,COLOR.a+.21*sin(dot(p,wild ? vec2(51.,85.)*RAD : vec2(.078,.13))+time*.117));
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
