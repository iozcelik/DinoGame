shader_type spatial;
render_mode blend_mix, unshaded, cull_disabled, depth_draw_never, shadows_disabled, skip_vertex_transform;

uniform float clock;
uniform float strength;
uniform bool underwater;
uniform bool fireflies;
varying vec3 ink;
varying float alpha;

// Each instance occupies a different depth in the frustum. Only the small
// visible rain streaks or suspended particles are shaded on the tablet.
void vertex() {
    vec4 rnd = INSTANCE_CUSTOM;
    vec3 p = vec3(rnd.x, rnd.y, -rnd.z);
    float depth = 1.7 + rnd.z * 21.;
    float speed = .59 + rnd.w * .5;
    float t = clock * speed;
    vec2 plane;
    vec2 scale;
    float phase = 0.;
    if (fireflies) {
        p.x += .03*sin(t+ rnd.y*12.);
        p.y += .054*sin(t*.84+rnd.x*6.28);
        phase = .67 + .33*cos(2.34*t + rnd.z * 59.);
        scale = vec2(.121 + .156*rnd.w + depth*.013);
        ink = underwater ? vec3(.32,1.,.93) : vec3(1.,.95,.47);
    } else if (underwater) {
        p.x = fract(rnd.x + t*.176);
        p.y += .026*sin(t*2.3 + rnd.x*15.);
        phase = .72;
        scale = vec2(.14,.036) * speed;
        ink = vec3(.66,.98,1.);
    } else {
        p.y = fract(rnd.y - t*.993);
        p.x = fract(rnd.x - p.y*.086);
        phase = .59;
        scale = vec2(.022,.345) * speed;
        ink = vec3(.84,.94,1.);
    }
    plane = (p.xy - vec2(.5)) * vec2(2.76,1.27) * depth;
    p = vec3(plane, -depth);
    vec2 quad = VERTEX.xy * scale;
    if (!fireflies && !underwater) quad.x -= quad.y*.186;
    VERTEX = p + vec3(quad,0.);
    alpha = strength * phase * smoothstep(1.55, 3.92, depth);
}
void fragment(){
    float d = length(UV - vec2(.5))*2.;
    float edge = 1.-smoothstep(.1,1.,d);
    if (fireflies) edge = .39*edge*edge + .72*(1.-smoothstep(.058,.242,d));
    ALBEDO = fireflies ? mix(ink,vec3(1.),.66*(1.-smoothstep(.04,.19,d))) : ink;
    ALPHA = edge * alpha;
}
