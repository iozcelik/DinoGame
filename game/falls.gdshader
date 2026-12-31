shader_type spatial;
render_mode unshaded,cull_disabled;
uniform float flow = 1.0;
uniform vec3 light_tint = vec3(1.);
varying vec3 pos;
float hash(vec2 p) {
    vec3 q = fract(p.xyx*vec3(.1933,.1191,.1731));
    q += dot(q,q.yzx+29.16);
    return fract((q.x+q.y)*q.z);
}
float noise(vec2 v){
    vec2 i=floor(v);
    vec2 u=smoothstep(vec2(0.),vec2(1.),fract(v));
    return mix(mix(hash(i),hash(i+vec2(1,0)),u.x),mix(hash(i+vec2(0,1)),hash(i+1.),u.x),u.y);
}
void vertex(){
    pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
    VERTEX.z -= 1.05*smoothstep(0.,.23,1.-UV.y) - .86*sin(UV.y*3.141593);
}
void fragment() {
    vec2 p=vec2(pos.x,UV.y*7. - TIME*3.4*flow);
    float stream=noise(p*vec2(6.,.41));
    float spray=noise(p*vec2(21.,1.2)+stream*.73);
    vec3 col=mix(vec3(.239,.568,.641),vec3(.939,1.,1.),clamp((.56*stream+.44*spray)*1.41,0.,1.));
    col+=smoothstep(.73,.99,UV.y+.09*spray)*.133;
    ALBEDO=col*light_tint;
    ALPHA=(.61+.38*spray)*smoothstep(0.,.096,min(UV.x,1.-UV.x)+.046*stream);
}
