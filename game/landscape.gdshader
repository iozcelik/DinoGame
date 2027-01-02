shader_type spatial;
render_mode ambient_light_disabled, cull_disabled, specular_disabled;

uniform sampler2D atlas : source_color, filter_linear_mipmap, repeat_disable;
uniform sampler2D foliage : source_color, filter_linear_mipmap, repeat_disable;
uniform vec2 ground_offset = vec2(0.);
const float RAD = 6.28318530718 / 4096.;
uniform vec3 fog;
uniform vec3 daylight;
uniform vec3 leaf_tint;
uniform bool leafy = false;
uniform bool reef = false;
uniform bool stone = false;
uniform float flow = 1.;
uniform float focus_distance = 8.;
uniform float haze_end = 117.;
uniform float far_clip = 95.;
varying vec3 p;
varying vec3 sky;
varying vec3 weight;
varying float value;
varying float plant;

void vertex(){
    COLOR = clamp(CUSTOM0, 0., 1.);
    vec3 origin = MODEL_MATRIX[3].xyz;
    p = (MODEL_MATRIX * vec4(VERTEX,1.)).xyz;
    p.xz += ground_offset;
    origin.xz += ground_offset;
    sky = mat3(VIEW_MATRIX) * vec3(0.,1.,0.);
    value = fract(sin(dot(mod(floor(origin.xz*4.),16384.)*.25,vec2(5.253,1.259))) * 1942.);
    vec3 n = normalize(MODEL_NORMAL_MATRIX * NORMAL);
    weight = n*n;
    plant = float(leafy && UV.x >= 0.);
    if(!stone){
        float phase = sin(TIME * 1.644*flow + dot(p.xz, vec2(339.,205.)*RAD));
        float bend = leafy ? (1.-UV.y)*plant*.065 : .119*smoothstep(.0,1.2,VERTEX.y);
        VERTEX.x += phase*flow*bend;
        VERTEX.z += flow*bend*.49*sin(TIME*1.13*flow+p.z*(652.*RAD));
    }
}
vec3 rock(vec2 coord){
    vec2 pos = abs(fract(coord*.5)*2.-1.);
    return texture(atlas, vec2(.012,.512)+.475*pos).rgb;
}
void fragment(){
    float d = max(0.,-VERTEX.z);
    if (PROJECTION_MATRIX[3][3] == 0.) {
        // Clear just the part of the camera ray that would hide the player.
        float fade = smoothstep(far_clip*.815,far_clip,d);
        if(d < focus_distance*.975){
            vec2 mask = (SCREEN_UV - vec2(.5,.544))*vec2(1.27,1.);
            float middle = 1.-smoothstep(.32,.66,length(mask));
            float close = 1. - smoothstep(.33,.68,d/focus_distance);
            fade = max(fade,max(close,(1.-smoothstep(.69,.977,d/focus_distance))*middle));
        }
        if(fade > .0 && fade > fract(52.982*fract(dot(floor(FRAGCOORD.xy),vec2(.06711,.005837))))) discard;
    }
    float h = dot(NORMAL,sky);
    vec3 col = COLOR.rgb;
    if (leafy) {
        if(plant > .5) {
            vec4 tex = texture(foliage,UV);
            if(tex.a < .447) discard;
            if (reef) {
                col *= tex.rgb * vec3(1.11,1.04,1.30);
            } else {
                float lightness = dot(tex.rgb,vec3(.32,.573,.107));
                col *= mix(tex.rgb,vec3(lightness),.228) * leaf_tint * (1.026+.183*value);
            }
            if(h < -.1) NORMAL = -NORMAL;
            h = max(.07,abs(h));
        } else {
            vec3 bark = rock(vec2((p.z+p.x)*(1350./2048.),p.y*.138));
            col *= mix(vec3(.239),vec3(1.681),bark.rrr);
        }
    }
    if(stone){
        vec3 pos = p*vec3(354./2048.,.227,354./2048.);
        vec3 stone_tex = rock(pos.zy)*weight.x + rock(pos.xz)*weight.y + rock(pos.xy)*weight.z;
        col *= (.186+2.03*stone_tex) * (.862+.256*value);
        if (h > .443) col = mix(col,col*leaf_tint,.41);
    }
    vec3 ambient = mix(vec3(.285,.283,.306),vec3(.589,.651,.718),clamp(.43+.52*h,.0,1.));
    float haze = smoothstep(haze_end*.087, haze_end, d);
    float backlight = plant*.116*pow(clamp(-dot(VIEW,mat3(VIEW_MATRIX)*vec3(-.51,.71,.51)),0.,1.),4.);
    col *= daylight;
    EMISSION = mix(col*(ambient+backlight),fog,haze);
    ALBEDO = col*(1.-haze);
}
void light(){
    float key = max(0.,dot(NORMAL,LIGHT));
    DIFFUSE_LIGHT += vec3(.798,.675,.507)*ATTENUATION * (.858*key+.142);
}
