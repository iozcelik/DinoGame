shader_type spatial;
render_mode ambient_light_disabled, specular_disabled, cull_disabled;
uniform vec3 grass;
uniform vec3 grass_light;
uniform vec3 sand;
uniform vec3 water;
uniform vec3 fog;
uniform int island;
uniform bool undersea = false;
uniform bool aloft = false;
uniform float flow = 1.0;
varying vec2 p;

void vertex(){
    // Keep sub-metre resolution in the play area and spread the outer rows
    // over the flat ocean. The visual extent is still 128 metres.
    VERTEX.xz *= .482 + .518 * smoothstep(vec2(51.),vec2(64.),abs(VERTEX.xz));
    p = (MODEL_MATRIX * vec4(VERTEX,1.0)).xz;
    float fade = 1.0 - smoothstep(0.67, 0.99, length(p / vec2(23.,18.)));
    if(island==1) {
        float dx = aloft ? abs(p.x) : p.x;
        float bx = aloft ? 8.0 : -8.0;
        fade *= smoothstep(1.03, 1.37, length((vec2(dx,p.y)-vec2(bx,1.5))/vec2(4.4,7.5)));
    }
    if(island==0){
        fade *= smoothstep(1.0,1.42,length((p-vec2(3.2,-18.9))/vec2(6.4,3.48)));
    }
    float ridge = 0.49+0.29*sin(p.x*0.33+p.y*0.146)+0.2*cos(p.y*0.42-p.x*0.08)+0.115*sin(p.x*0.78+p.y*0.63);
    VERTEX.y += fade*ridge*(island==1 ? 1.53 : 1.02);
}

float hash(vec2 pt) {
    vec3 p3 = fract(pt.xyx * vec3(0.1136,0.1927,0.1267));
    p3 += dot(p3, p3.yzx + 32.2);
    return fract((p3.x+p3.y)*p3.z);
}

float hill(vec2 pt) {
    vec2 g = floor(pt);
    vec2 t = smoothstep(vec2(0.),vec2(1.),fract(pt));
    return mix(mix(hash(g),hash(g+vec2(1,0)),t.x),
        mix(hash(g+vec2(0,1)),hash(g+vec2(1,1)),t.x),t.y);
}

void fragment(){
    float time = TIME*flow;
    float d = length(p/vec2(23.,18.));
    float wobble = hill(p*0.35) - 0.5;
    float zone = d+0.074*wobble;
    float patch = 0.58*hill(p*0.23)+0.3*hill(p*0.53)+0.12*hill(p*1.7);
    float far = -VERTEX.z;
    vec3 base = mix(grass,grass_light,smoothstep(0.13,0.88,patch));
    // A winding footpath, a second loop by the shoreline, and worn patches.
    float track = abs(p.x-5.0*sin(p.y*0.24+0.7)+wobble*1.46);
    float loop = abs(zone-0.67)*18.;
    float path = min(track,loop)+patch*1.55;
    float grit = 0.35*hill(p*3.9) + 0.36*hill(p*11.0) + 0.29*hash(floor(p*32.));
    path += 0.21*(grit-0.5);
    float worn = 1.-smoothstep(1.36,2.44,path + (grit-0.5)*0.65);
    float dust = smoothstep(0.57,0.78,patch);
    float shore = smoothstep(0.91,1.01,zone);
    base = mix(base,sand*(0.92+patch*0.1)+0.033*dust,max(worn*0.88,shore));
    base = mix(base, grass * vec3(0.6,0.88,0.92), 0.32*(1.0-worn)*smoothstep(0.68,0.97,d));
    // A pool at the waterfall, and a stream under the bridge route.
    if (island == 0) {
        float pool = length((p - vec2(3.2,-18.9))/vec2(6.4,3.48));
        zone = max(zone, 2.04-pool+0.131*wobble);
    } else if (island == 1 && abs(p.x) < 16.0) {
        float pool = length((p - vec2(aloft ? 8. : -8.,1.5))/vec2(4.04,7.07));
        zone = max(zone, 2.04-pool+0.144*wobble);
    }
    base *= (1.+(grit-0.5)*0.28*(1.-smoothstep(12.,32.,far)));
    if (undersea) {
        // Intersect two moving networks of ridges. Patches of sand catch more light.
        vec2 w = p*.73 + vec2(.048,.034)*time + wobble*.52;
        float a = hill(w*1.62+vec2(0.,time*.06));
        float b = hill(w*vec2(2.17,2.02)-vec2(time*.131,time*.09)+.53*a);
        float net = min(abs(.5-a+.16*(b-.5)), abs(.46-b+.21*(a-.5)));
        float light = pow(1.-smoothstep(0.,.107,net),2.);
        float sand_waves = sin(12.6*p.x + 6.4*p.y + patch*34.0 + 1.3*a);
        base = mix(grass,grass_light,smoothstep(.196,.84,patch));
        base = mix(base, vec3(.616,.781,.693)+.029*sand_waves, worn*.64);
        base += vec3(.035,.078,.089)*light*(.29+patch);
        base *= 0.93 + grit*.14 + .09*sin(.86*p.x + .469*p.y+patch*6.7+time*.17);
        base = mix(base,water,0.75*smoothstep(0.68,1.4,zone));
    } else if (zone>1.045) {
        float ripples = hill(vec2(p.x*0.92,p.y*4.7-time*0.54));
        float wave = sin(p.y*13.-time*2.6+patch*7.+ripples*2.5);
        float shore_depth = smoothstep(1.05,1.44,zone);
        base = mix(water,vec3(0.35,0.88,0.77),clamp(0.33*patch+0.058*wave+0.44*(1.-shore_depth),0.,1.));
        float foam = 1.-smoothstep(1.056,1.075,zone+0.016*wave);
        base = mix(base,vec3(0.88,1.,1.),max(foam,smoothstep(0.82,1.0,ripples+wave*0.085)*0.76));
    }
    // Sun and passing cloud shade unify the ground with the foliage.
    float shade = smoothstep(0.18,0.67,hill(p*0.085+time*0.009));
    vec3 n = normalize(cross(dFdx(VERTEX), dFdy(VERTEX)));
    float sun = dot(n, mat3(VIEW_MATRIX) * normalize(vec3(-0.65,0.79,0.35)));
    base *= mix(vec3(0.82,0.895,0.94), vec3(1.065,1.034,0.997),shade);
    base *= clamp(0.74+0.35*sun,0.7,1.15);
    ALBEDO = mix(base,fog,smoothstep(undersea ? 14. : 22.,undersea ? 38. : 61.,far));
}

void light(){
    DIFFUSE_LIGHT += mix(vec3(.52,.636,.689), vec3(1.07,1.04,.99),ATTENUATION);
}
