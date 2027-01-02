shader_type spatial;
render_mode cull_disabled,ambient_light_disabled,specular_disabled;
uniform vec3 glaze : source_color = vec3(.844,.733,.523);
varying vec3 point;
varying vec3 normal;

void vertex() {
    point = VERTEX;
    normal = NORMAL;
}
float noise(vec3 p) {
    vec3 t = fract(p * vec3(.119,.181,.123));
    t += dot(t,t.yzx+33.638);
    return fract((t.x+t.y)*t.z);
}
float spots(vec3 p){
    vec3 k = floor(p);
    vec3 a = smoothstep(vec3(.0),vec3(1.),fract(p));
    return mix(mix(mix(noise(k),noise(k+vec3(1,0,0)),a.x),
                   mix(noise(k+vec3(0,1,0)),noise(k+vec3(1,1,0)),a.x),a.y),
               mix(mix(noise(k+vec3(0,0,1)),noise(k+vec3(1,0,1)),a.x),
                   mix(noise(k+vec3(0,1,1)),noise(k+vec3(1)),a.x),a.y),a.z);
}
void fragment() {
    float grain = spots(point * 86.);
    float spots1 = spots(point * 9.8) + .2 * grain;
    float marks = smoothstep(.82,.87,spots1)+smoothstep(.84,.89,spots(point*38.));
    vec3 pigment = mix(glaze,glaze*vec3(.47,.317,.191), min(1., marks));
    pigment *= .78+.18*grain+.21*spots(point*4.7);
    float rim = 1.-abs(dot(NORMAL, VIEW));
    ALBEDO = pigment;
    EMISSION = pigment * (.27+.28*normal.y) + .28*pow(rim, 3.)*vec3(.94,.83,.62);
}
void light() {
    DIFFUSE_LIGHT += LIGHT_COLOR * max(0.,dot(LIGHT,NORMAL)+.07)*.28;
}
